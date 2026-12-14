@echo off
title Veyon - export computer list
:: Run on the DOMAIN CONTROLLER. Writes computers.txt (Name;DNS name) for every
:: computer in the "Company PCs" OU. Copy it to the admin PC as
:: C:\VeyonMaster\computers.txt and run Add-Computers.bat > option 2.
powershell -NoProfile -ExecutionPolicy Bypass -Command "Import-Module ActiveDirectory; $ou = 'OU=Company PCs,' + (Get-ADDomain).DistinguishedName; $pcs = Get-ADComputer -SearchBase $ou -Filter * | Sort-Object Name; $pcs | ForEach-Object { if ($_.DNSHostName) { $_.Name + ';' + $_.DNSHostName } else { $_.Name + ';' + $_.Name } } | Set-Content -Path '%~dp0computers.txt' -Encoding ASCII; Write-Host ('Exported ' + @($pcs).Count + ' computers to %~dp0computers.txt')"
echo.
echo Tip: open computers.txt and replace the first part of each line with the employee's name,
echo e.g.  Sara;CCDESK003.company.local
echo.
pause
