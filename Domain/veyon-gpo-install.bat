@echo off
setlocal
:: ---------------------------------------------------------------------------
:: GPO computer STARTUP script - runs as SYSTEM at every boot, no user needed.
:: Lives in the shared folder (\\SERVER\Veyon$) next to:
::   veyon-setup.exe, MyConfig.json, admin_public_key.pem
:: - Not installed yet       -> installs Veyon Service + applies settings/key
:: - Settings/key changed    -> re-applies them (so updates spread on reboot)
:: - Nothing changed         -> exits immediately
:: Log on each PC: C:\Windows\Temp\veyon-deploy.log
:: ---------------------------------------------------------------------------

set "SRC=%~dp0"
set "VDIR=C:\Program Files\Veyon"
set "VCLI=%VDIR%\veyon-cli.exe"
set "CACHE=C:\ProgramData\VeyonDeployCache"
set "LOG=C:\Windows\Temp\veyon-deploy.log"

:: Never touch the admin PC
if exist "%VDIR%\veyon-master.exe" goto :eof

if not exist "%SRC%MyConfig.json" (
  >>"%LOG%" echo %date% %time% [%COMPUTERNAME%] Share not reachable: %SRC%
  goto :eof
)

:: Installed and nothing changed? Done.
if exist "%VCLI%" (
  fc /b "%SRC%MyConfig.json" "%CACHE%\MyConfig.json" >nul 2>&1 && fc /b "%SRC%admin_public_key.pem" "%CACHE%\admin_public_key.pem" >nul 2>&1 && goto :eof
)

>>"%LOG%" echo %date% %time% [%COMPUTERNAME%] Deploying from %SRC%

if exist "%VCLI%" goto :configure
start "" /wait "%SRC%veyon-setup.exe" /S /NoMaster /NoStartMenuFolder
>>"%LOG%" echo Installer exit code: %errorlevel%
if not exist "%VCLI%" (
  >>"%LOG%" echo Install failed - veyon-cli.exe not found
  goto :eof
)

:configure
"%VCLI%" config import "%SRC%MyConfig.json" >>"%LOG%" 2>&1
"%VCLI%" authkeys delete admin/public >>"%LOG%" 2>&1
"%VCLI%" authkeys import admin/public "%SRC%admin_public_key.pem" >>"%LOG%" 2>&1
"%VCLI%" service restart >>"%LOG%" 2>&1

if not exist "%CACHE%" mkdir "%CACHE%"
copy /y "%SRC%MyConfig.json" "%CACHE%\" >nul
copy /y "%SRC%admin_public_key.pem" "%CACHE%\" >nul
>>"%LOG%" echo %date% %time% [%COMPUTERNAME%] Done
