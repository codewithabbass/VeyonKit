# Setup-Domain.ps1  -  run on the DOMAIN CONTROLLER (via Setup-Domain.bat)
# Uses the folder this script is in as the deployment share. That folder must contain:
#   veyon-setup.exe, MyConfig.json, admin_public_key.pem, veyon-gpo-install.bat
#
# What it does (safe to run again - it reuses what already exists):
#   1. Shares this folder as \\<DC>\Veyon$  (read access for Domain Computers)
#   2. Creates the OU "Company PCs"
#   3. Creates the GPO "Veyon Deploy" with:
#        - computer startup script  \\<DC>\Veyon$\veyon-gpo-install.bat
#        - "Always wait for the network at computer startup and logon" = Enabled
#   4. Links the GPO to the OU
#   5. Optionally moves a test PC (or all workstations) into the OU

param(
    [string]$OUName    = 'Company PCs',
    [string]$GPOName   = 'Veyon Deploy',
    [string]$ShareName = 'Veyon$'
)

$ErrorActionPreference = 'Stop'
function Step($text) { Write-Host "`n>> $text" -ForegroundColor Cyan }
function Ok($text)   { Write-Host "   $text" -ForegroundColor Green }
function Warn($text) { Write-Host "   $text" -ForegroundColor Yellow }

Import-Module ActiveDirectory
Import-Module GroupPolicy

$src = $PSScriptRoot
Step "Checking files in $src"
$missing = @('veyon-setup.exe','MyConfig.json','admin_public_key.pem','veyon-gpo-install.bat') |
    Where-Object { -not (Test-Path (Join-Path $src $_)) }
if ($missing) { throw "Missing in ${src}: $($missing -join ', ')" }
if ($src -match '\\Users\\') { Warn "This folder is inside a user profile. Better: copy it to C:\VeyonDeploy and run from there." }
Ok 'All 4 files present'

$domain   = Get-ADDomain
$domainDN = $domain.DistinguishedName
$fqdn     = $domain.DNSRoot
$server   = $env:COMPUTERNAME
# "Domain Computers" by SID, so it also works on non-English servers
$dcSid    = New-Object System.Security.Principal.SecurityIdentifier("$($domain.DomainSID)-515")
$dcGroup  = $dcSid.Translate([System.Security.Principal.NTAccount]).Value
$unc      = "\\$server\$ShareName"

# ---- 1. Share -----------------------------------------------------------------
Step "Sharing folder as $unc"
$share = Get-SmbShare -Name $ShareName -ErrorAction SilentlyContinue
if ($share -and $share.Path.TrimEnd('\') -ne $src.TrimEnd('\')) {
    throw "Share $ShareName already exists but points to $($share.Path). Remove it or run this script from that folder."
}
if (-not $share) {
    New-SmbShare -Name $ShareName -Path $src -ReadAccess $dcGroup -FullAccess 'BUILTIN\Administrators' | Out-Null
} else {
    Grant-SmbShareAccess -Name $ShareName -AccountName $dcGroup -AccessRight Read -Force | Out-Null
}
& icacls $src /grant "$($dcGroup):(OI)(CI)RX" | Out-Null
Ok "Shared, $dcGroup can read"

# ---- 2. OU --------------------------------------------------------------------
$ouDN = "OU=$OUName,$domainDN"
Step "Organizational Unit '$OUName'"
if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$ouDN'" -ErrorAction SilentlyContinue)) {
    New-ADOrganizationalUnit -Name $OUName -Path $domainDN -ProtectedFromAccidentalDeletion $true
    Ok 'Created'
} else { Ok 'Already exists' }

# ---- 3. GPO -------------------------------------------------------------------
Step "Group Policy '$GPOName'"
$gpo = Get-GPO -Name $GPOName -ErrorAction SilentlyContinue
if (-not $gpo) {
    $gpo = New-GPO -Name $GPOName -Comment 'Installs and configures Veyon Service on company PCs'
    Ok 'Created'
} else { Ok 'Already exists - updating' }

# "Always wait for the network at computer startup and logon"
Set-GPRegistryValue -Guid $gpo.Id -Key 'HKLM\Software\Policies\Microsoft\Windows NT\CurrentVersion\Winlogon' `
    -ValueName 'SyncForegroundPolicy' -Type DWord -Value 1 | Out-Null
Ok 'Always wait for the network: Enabled'

# Computer startup script (written straight into the GPO in SYSVOL)
$guid       = $gpo.Id.ToString('B').ToUpper()
$gpoPath    = "\\$fqdn\SYSVOL\$fqdn\Policies\$guid"
$scriptsDir = Join-Path $gpoPath 'Machine\Scripts'
New-Item -ItemType Directory -Force -Path (Join-Path $scriptsDir 'Startup'), (Join-Path $scriptsDir 'Shutdown') | Out-Null
$ini = "`r`n[Startup]`r`n0CmdLine=$unc\veyon-gpo-install.bat`r`n0Parameters=`r`n"
[System.IO.File]::WriteAllText((Join-Path $scriptsDir 'scripts.ini'), $ini, [System.Text.Encoding]::Unicode)

# Register the Scripts extension on the GPO and bump its version so PCs pick it up
$adPath  = "CN=$guid,CN=Policies,CN=System,$domainDN"
$gpoAd   = Get-ADObject -Identity $adPath -Properties gPCMachineExtensionNames, versionNumber
$scriptsExt = '[{42B5FAAE-6536-11D2-AE5A-0000F87571E3}{40B6664F-4972-11D1-A7CA-0000F87571E3}]'
$current = [string]$gpoAd.gPCMachineExtensionNames
$parts   = @([regex]::Matches($current, '\[[^\]]+\]') | ForEach-Object { $_.Value })
if ($parts -notcontains $scriptsExt) { $parts += $scriptsExt }
$newExt  = ($parts | Sort-Object -Unique) -join ''
$newVer  = [int]$gpoAd.versionNumber + 1
Set-ADObject -Identity $adPath -Replace @{ gPCMachineExtensionNames = $newExt; versionNumber = $newVer }
$gptIni  = Join-Path $gpoPath 'GPT.INI'
$gptText = Get-Content -Path $gptIni -Raw
if ($gptText -match '(?m)^Version=\d+') {
    $gptText = [regex]::Replace($gptText, '(?m)^Version=\d+', "Version=$newVer")
} else {
    $gptText = $gptText.TrimEnd() + "`r`nVersion=$newVer`r`n"
}
Set-Content -Path $gptIni -Value $gptText -Encoding ASCII -NoNewline

$report = Get-GPOReport -Guid $gpo.Id -ReportType Xml
if ($report -match 'veyon-gpo-install\.bat') {
    Ok "Startup script: $unc\veyon-gpo-install.bat"
} else {
    Warn 'Could not confirm the startup script in the GPO report. Add it by hand:'
    Warn "  GPMC > $GPOName > Edit > Computer Configuration > Policies > Windows Settings >"
    Warn "  Scripts (Startup/Shutdown) > Startup > Add > $unc\veyon-gpo-install.bat"
}

# ---- 4. Link ------------------------------------------------------------------
Step "Linking GPO to '$OUName'"
$linked = (Get-GPInheritance -Target $ouDN).GpoLinks | Where-Object { $_.DisplayName -eq $GPOName }
if (-not $linked) { New-GPLink -Guid $gpo.Id -Target $ouDN -LinkEnabled Yes | Out-Null; Ok 'Linked' } else { Ok 'Already linked' }

# ---- 5. Move computers --------------------------------------------------------
Step "Computers in '$OUName'"
Write-Host "   Type ONE computer name to move it here for a test (recommended first),"
Write-Host "   type ALL to move every workstation from '$($domain.ComputersContainer)',"
$answer = Read-Host "   or just press Enter to skip"
if ($answer -eq 'ALL') {
    $pcs = Get-ADComputer -SearchBase $domain.ComputersContainer -SearchScope OneLevel -Filter * -Properties OperatingSystem |
        Where-Object { $_.OperatingSystem -notlike '*Server*' }
    foreach ($pc in $pcs) { Move-ADObject -Identity $pc.DistinguishedName -TargetPath $ouDN; Ok "Moved $($pc.Name)" }
    if (-not $pcs) { Warn "No workstations found in $($domain.ComputersContainer)" }
} elseif ($answer) {
    $pc = Get-ADComputer -Identity $answer
    Move-ADObject -Identity $pc.DistinguishedName -TargetPath $ouDN
    Ok "Moved $($pc.Name)"
}

$inOu = @(Get-ADComputer -SearchBase $ouDN -Filter *)
Write-Host "`n==============================================" -ForegroundColor Green
Write-Host " DONE. $($inOu.Count) computer(s) in '$OUName'." -ForegroundColor Green
Write-Host "==============================================" -ForegroundColor Green
Write-Host " Next: restart those PCs TWICE. Veyon installs during startup."
Write-Host " Check on a PC:  type C:\Windows\Temp\veyon-deploy.log"
Write-Host " New PCs later:  just move them into '$OUName'."
Write-Host " Then run Export-ComputerList.bat here and import the list on the admin PC."
