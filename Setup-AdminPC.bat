@echo off
setlocal
title Veyon - Admin PC setup
:: ---------------------------------------------------------------------------
:: Run ONCE on the admin PC (the PC that will watch all screens).
:: Before running: install Veyon normally (full install, WITH Veyon Master),
:: and put the Veyon installer (veyon-x.y.z-win64-setup.exe) in this folder.
:: Safe to run again later - it keeps your existing key and computer list.
:: ---------------------------------------------------------------------------

net session >nul 2>&1 || (powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs" & exit /b)

set "KIT=%~dp0"
set "VDIR=C:\Program Files\Veyon"
set "VCLI=%VDIR%\veyon-cli.exe"
set "ROOT=C:\VeyonMaster"
set "DEPLOY=%ROOT%\VeyonDeploy"
set "LOGGER=%ROOT%\VeyonLogger"
set "SHOTS=%ROOT%\Screenshots"
set "PRIVKEY=C:\ProgramData\Veyon\keys\private\admin\key"
set "LOCATION=Office"
set "BUILTIN_DIR=14bacaaa-ebe5-449c-b881-5b382f952571"

echo.
echo  ==============================================
echo   Veyon admin PC setup
echo  ==============================================
echo.

echo [1/9] Checking Veyon installation...
if not exist "%VCLI%" (
  echo   ERROR: Veyon is not installed. Install it first - full install, with Veyon Master.
  goto :fail
)
if not exist "%VDIR%\veyon-master.exe" (
  echo   ERROR: Veyon Master is missing. Reinstall Veyon with all components.
  goto :fail
)
tasklist /FI "IMAGENAME eq veyon-configurator.exe" 2>nul | find /I "veyon-configurator.exe" >nul && (
  echo   ERROR: Close Veyon Configurator first, then run this again.
  goto :fail
)
set "INSTALLER="
for %%F in ("%KIT%veyon-*setup.exe") do set "INSTALLER=%%~fF"
if defined INSTALLER (echo   Found installer: %INSTALLER%) else (echo   WARNING: No veyon-*-setup.exe found next to this script. Copy it into %DEPLOY% later as veyon-setup.exe)

echo [2/9] Creating folders in %ROOT% ...
for %%D in ("%ROOT%" "%DEPLOY%" "%LOGGER%" "%SHOTS%") do if not exist "%%~D" mkdir "%%~D"

echo [3/9] Authentication keys...
if exist "%PRIVKEY%" (
  echo   Key pair "admin" already exists - keeping it.
) else (
  "%VCLI%" authkeys create admin || goto :fail
)
if exist "%DEPLOY%\admin_public_key.pem" del /q "%DEPLOY%\admin_public_key.pem"
"%VCLI%" authkeys export admin/public "%DEPLOY%\admin_public_key.pem" >nul || goto :fail
echo   Public key saved to %DEPLOY%\admin_public_key.pem

echo [4/9] Allowing your account to use the private key...
net localgroup VeyonAdmins >nul 2>&1 || net localgroup VeyonAdmins /add /comment:"Users allowed to use Veyon Master" >nul
net localgroup VeyonAdmins "%USERDOMAIN%\%USERNAME%" /add >nul 2>&1
echo   Added %USERDOMAIN%\%USERNAME% to local group VeyonAdmins
"%VCLI%" authkeys setaccessgroup admin/private VeyonAdmins >nul || goto :fail
:: SYSTEM needs to read the key too (the scheduled screenshot logger runs as SYSTEM)
icacls "%PRIVKEY%" /grant *S-1-5-18:R >nul

echo [5/9] Applying Veyon settings...
"%VCLI%" config set Authentication/Method 1 >nul
"%VCLI%" config set NetworkObjectDirectory/Plugin %BUILTIN_DIR% >nul
"%VCLI%" config set Service/RemoteConnectionNotifications true >nul
echo   Key file authentication, built-in computer list, connection notifications: ON

echo [6/9] Location "%LOCATION%"...
"%VCLI%" networkobjects list 2>nul | findstr /I /R /C:"Location .%LOCATION%." >nul || "%VCLI%" networkobjects add location "%LOCATION%" >nul
echo   OK

echo [7/9] Exporting settings for employee PCs...
"%VCLI%" config set WebAPI/HttpServerEnabled false >nul
"%VCLI%" config export "%DEPLOY%\MyConfig.json" >nul || goto :fail
"%VCLI%" config set WebAPI/HttpServerEnabled true >nul
echo   Saved %DEPLOY%\MyConfig.json  (WebAPI stays OFF on employee PCs, ON here)

echo [8/9] Copying tools...
if defined INSTALLER copy /y "%INSTALLER%" "%DEPLOY%\veyon-setup.exe" >nul
if exist "%KIT%Client\*" copy /y "%KIT%Client\*" "%DEPLOY%\" >nul
if exist "%KIT%Domain\*" copy /y "%KIT%Domain\*" "%DEPLOY%\" >nul
copy /y "%KIT%AdminTools\Veyon-ScreenshotLogger.ps1" "%LOGGER%\" >nul
copy /y "%KIT%AdminTools\Add-Computers.bat" "%ROOT%\" >nul
copy /y "%KIT%AdminTools\Screenshot-Logger.bat" "%ROOT%\" >nul
if not exist "%LOGGER%\hosts.txt" type nul > "%LOGGER%\hosts.txt"
echo   OK

echo [9/9] Firewall + restarting Veyon Service...
netsh advfirewall firewall show rule name="Block Veyon WebAPI from network" >nul 2>&1 || netsh advfirewall firewall add rule name="Block Veyon WebAPI from network" dir=in action=block protocol=TCP localport=11080 >nul
"%VCLI%" service restart >nul
echo   OK

echo.
echo  ==============================================
echo   DONE
echo  ==============================================
echo   Your folder:  %ROOT%
echo     VeyonDeploy\       copy this folder to employee PCs, or to the domain server
echo     Add-Computers.bat  add employee PCs to Veyon Master + screenshot logger
echo     Screenshot-Logger.bat  turn automatic screenshots on/off
echo.
echo   IMPORTANT: sign out of Windows and sign back in once,
echo   otherwise Veyon Master says "Authentication impossible".
echo.
pause
exit /b 0

:fail
echo.
echo   Setup stopped. Fix the error above and run this file again.
pause
exit /b 1
