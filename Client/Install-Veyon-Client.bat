@echo off
setlocal
title Veyon - install on this PC
:: ---------------------------------------------------------------------------
:: Run on each EMPLOYEE PC (double-click; it asks for admin rights).
:: Keep these files together in one folder:
::   Install-Veyon-Client.bat, veyon-setup.exe, MyConfig.json, admin_public_key.pem
:: Run it again any time to refresh settings/key (e.g. after the admin changes them).
:: ---------------------------------------------------------------------------

net session >nul 2>&1 || (powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs" & exit /b)

set "SRC=%~dp0"
set "VDIR=C:\Program Files\Veyon"
set "VCLI=%VDIR%\veyon-cli.exe"
set "LOG=C:\Windows\Temp\veyon-deploy.log"

echo.
echo  ==== Installing Veyon on %COMPUTERNAME% ====
echo.

for %%F in (veyon-setup.exe MyConfig.json admin_public_key.pem) do if not exist "%SRC%%%F" (
  echo   Missing file: %%F
  echo   Keep all 4 files in the same folder and run again.
  goto :fail
)

if exist "%VDIR%\veyon-master.exe" (
  echo   This PC has Veyon Master installed - it looks like the ADMIN PC.
  echo   Run this file only on employee PCs.
  goto :fail
)

>>"%LOG%" echo %date% %time% [%COMPUTERNAME%] Manual install from %SRC%

if exist "%VCLI%" (
  echo [1/4] Veyon already installed - refreshing settings.
  goto :configure
)
echo [1/4] Installing Veyon Service - please wait...
start "" /wait "%SRC%veyon-setup.exe" /S /NoMaster /NoStartMenuFolder
>>"%LOG%" echo Installer exit code: %errorlevel%
if not exist "%VCLI%" (
  echo   Installation failed. See %LOG%
  goto :fail
)

:configure
echo [2/4] Applying settings and admin key...
"%VCLI%" config import "%SRC%MyConfig.json" >>"%LOG%" 2>&1
"%VCLI%" authkeys delete admin/public >>"%LOG%" 2>&1
"%VCLI%" authkeys import admin/public "%SRC%admin_public_key.pem" >>"%LOG%" 2>&1 || (
  echo   Could not import the admin key. See %LOG%
  goto :fail
)

echo [3/4] Firewall rule for Veyon - TCP 11100...
netsh advfirewall firewall show rule name="Veyon Service TCP 11100" >nul 2>&1 || netsh advfirewall firewall add rule name="Veyon Service TCP 11100" dir=in action=allow protocol=TCP localport=11100 profile=any >nul

echo [4/4] Restarting Veyon Service...
"%VCLI%" service restart >>"%LOG%" 2>&1

powershell -NoProfile -Command "(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.IPAddress -notlike '169.254.*' -and $_.IPAddress -ne '127.0.0.1' } | Select-Object -First 1).IPAddress" > "%TEMP%\veyon_ip.txt" 2>nul
set "IP="
set /p IP=<"%TEMP%\veyon_ip.txt"
del /q "%TEMP%\veyon_ip.txt" 2>nul
>>"%LOG%" echo %date% %time% [%COMPUTERNAME%] Done

echo.
echo  ==============================================
echo   DONE - Veyon now starts automatically with Windows.
echo  ==============================================
echo   Send these details to your admin:
echo     Computer name : %COMPUTERNAME%
echo     IP address    : %IP%
echo.
pause
exit /b 0

:fail
echo.
pause
exit /b 1
