# Veyon-ScreenshotLogger.ps1
# Runs on the ADMIN PC (normally by the "Veyon Screenshot Logger" scheduled task).
# For every PC in hosts.txt it saves one timestamped JPEG through the local
# Veyon WebAPI and writes one line to activity-log.csv:
#   OK       = PC on and screenshot saved
#   Offline  = PC off, asleep, or not reachable on TCP 11100
#   Error    = PC reachable but the capture failed (message included)
#
# Screenshots:  <OutputRoot>\<HOST>\<yyyy-MM-dd>\<yyyy-MM-dd_HH-mm-ss>.jpg

param(
    [string]$HostsFile  = "C:\VeyonMaster\VeyonLogger\hosts.txt",   # lines: Name;HOSTNAME-or-IP
    [string]$OutputRoot = "C:\VeyonMaster\Screenshots",
    [string]$KeyName    = "admin",
    [string]$KeyFile    = "C:\ProgramData\Veyon\keys\private\admin\key",
    [string]$ApiHost    = "localhost",
    [int]$ApiPort       = 11080,
    [int]$VeyonPort     = 11100,
    [int]$Width         = 1280,    # resize width (keeps aspect ratio); 0 = full size
    [int]$Quality       = 60,      # JPEG quality 1-100
    [int]$KeepDays      = 30       # delete day-folders older than this
)

$ErrorActionPreference = 'Stop'
$KeyFileAuthMethod = '0c69b301-81b4-42d6-8fae-128cdd113314'   # Veyon "AuthKeys" method
$ApiBase = "http://${ApiHost}:${ApiPort}/api/v1"

function Test-TcpPort([string]$Target, [int]$Port, [int]$TimeoutMs = 2000) {
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $async = $client.BeginConnect($Target, $Port, $null, $null)
        if ($async.AsyncWaitHandle.WaitOne($TimeoutMs) -and $client.Connected) {
            $client.EndConnect($async)
            return $true
        }
        return $false
    } catch {
        return $false
    } finally {
        $client.Close()
    }
}

$now   = Get-Date
$day   = $now.ToString('yyyy-MM-dd')
$stamp = $now.ToString('yyyy-MM-dd_HH-mm-ss')

if (-not (Test-Path $OutputRoot)) { New-Item -ItemType Directory -Path $OutputRoot | Out-Null }
$logFile = Join-Path $OutputRoot 'activity-log.csv'
if (-not (Test-Path $logFile)) { 'Timestamp,Name,Host,Status,File' | Set-Content -Path $logFile -Encoding UTF8 }

function Write-Log([string]$Name, [string]$HostName, [string]$Status, [string]$File) {
    $clean = $Status -replace '[\r\n,]', ' '
    "$stamp,$Name,$HostName,$clean,$File" | Add-Content -Path $logFile -Encoding UTF8
}

if (-not (Test-Path $HostsFile)) {
    Write-Log '-' '-' "Error: hosts file not found ($HostsFile)" ''
    exit 1
}
$entries = @(Get-Content -Path $HostsFile | Where-Object { $_ -match '\S' -and $_ -notmatch '^\s*#' })
if ($entries.Count -eq 0) { exit 0 }

# The WebAPI must be running on this PC (Veyon Configurator > Web API, or Setup-AdminPC.bat)
if (-not (Test-TcpPort $ApiHost $ApiPort 2000)) {
    Write-Log '-' '-' "Error: Veyon WebAPI not running on this PC (port $ApiPort). Enable it and restart the Veyon Service." ''
    exit 1
}

$keyData  = Get-Content -Raw -Path $KeyFile
$authBody = @{
    method      = $KeyFileAuthMethod
    credentials = @{ keyname = $KeyName; keydata = $keyData }
} | ConvertTo-Json

$query = "format=jpeg&quality=$Quality"
if ($Width -gt 0) { $query += "&width=$Width" }

foreach ($line in $entries) {
    $parts    = $line -split ';'
    $name     = $parts[0].Trim()
    $hostName = if ($parts.Count -gt 1 -and $parts[1].Trim()) { $parts[1].Trim() } else { $name }

    # Quick check first, so PCs that are off don't hold up the whole run
    if (-not (Test-TcpPort $hostName $VeyonPort 2000)) {
        Write-Log $name $hostName 'Offline' ''
        continue
    }

    $status = 'OK'
    $file   = ''
    $uid    = $null
    try {
        $auth = Invoke-RestMethod -Method Post -Uri "$ApiBase/authentication/$hostName" `
                    -Body $authBody -ContentType 'application/json' -TimeoutSec 25
        $uid  = $auth.'connection-uid'
        if (-not $uid) { throw 'No connection-uid returned by WebAPI' }

        $dir = Join-Path (Join-Path $OutputRoot $hostName) $day
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        $file = Join-Path $dir "$stamp.jpg"

        # The first frame can take a moment to arrive after connecting - retry a few times
        $saved = $false
        for ($attempt = 1; $attempt -le 4 -and -not $saved; $attempt++) {
            Start-Sleep -Seconds 2
            try {
                Invoke-WebRequest -Uri "$ApiBase/framebuffer?$query" -Headers @{ 'Connection-Uid' = $uid } `
                    -OutFile $file -TimeoutSec 30 -UseBasicParsing
                if ((Test-Path $file) -and (Get-Item $file).Length -gt 2048) { $saved = $true }
            } catch {
                if ($attempt -eq 4) { throw }
            }
        }
        if (-not $saved) { throw 'Empty image received' }
    }
    catch {
        $status = 'Error: ' + $_.Exception.Message
        if ($file -and (Test-Path $file)) { Remove-Item $file -Force -ErrorAction SilentlyContinue }
        $file = ''
    }
    finally {
        if ($uid) {
            try {
                Invoke-RestMethod -Method Delete -Uri "$ApiBase/authentication/$hostName" `
                    -Headers @{ 'Connection-Uid' = $uid } -TimeoutSec 10 | Out-Null
            } catch { }
        }
    }
    Write-Log $name $hostName $status $file
}

# Retention: remove day folders older than $KeepDays
$cutoff = $now.AddDays(-$KeepDays)
Get-ChildItem -Path $OutputRoot -Directory | ForEach-Object {
    Get-ChildItem -Path $_.FullName -Directory |
        Where-Object { $_.LastWriteTime -lt $cutoff } |
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
}
