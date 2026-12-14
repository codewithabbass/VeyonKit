@echo off
setlocal
title Veyon - screenshot logger
:: ---------------------------------------------------------------------------
:: Run on the ADMIN PC. Menu to test, turn on, and turn off automatic
:: timestamped screenshots of every PC listed in VeyonLogger\hosts.txt.
:: ---------------------------------------------------------------------------

net session >nul 2>&1 || (powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs" & exit /b)

set "ROOT=C:\VeyonMaster"
set "PS1=%ROOT%\VeyonLogger\Veyon-ScreenshotLogger.ps1"
set "CSV=%ROOT%\Screenshots\activity-log.csv"
set "TASK=Veyon Screenshot Logger"

if not exist "%PS1%" (echo %PS1% not found - run Setup-AdminPC.bat first. & pause & exit /b 1)

:menu
cls
echo.
echo  ==== Veyon screenshot logger ====
schtasks /Query /TN "%TASK%" >nul 2>&1 && (echo   Status: automatic screenshots are ON) || (echo   Status: automatic screenshots are OFF)
echo.
echo   [1] Take screenshots of all PCs now (test)
echo   [2] Turn ON automatic screenshots
echo   [3] Turn OFF automatic screenshots
echo   [4] Show the last 15 log lines
echo   [5] Open the screenshots folder
echo   [Q] Quit
echo.
choice /C 12345Q /N /M "Choose: "
if errorlevel 6 exit /b 0
if errorlevel 5 goto :openfolder
if errorlevel 4 goto :showlog
if errorlevel 3 goto :off
if errorlevel 2 goto :on

:test
echo.
echo Capturing... this takes a few seconds per PC.
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%"
goto :showlog

:on
echo.
set "MIN=5"
set /p "MIN=Minutes between screenshots [5]: "
schtasks /Create /F /TN "%TASK%" /SC MINUTE /MO %MIN% /RU SYSTEM /RL HIGHEST /TR "powershell.exe -NoProfile -ExecutionPolicy Bypass -File %PS1%"
echo Keep this PC switched on during working hours - it takes the screenshots.
pause
goto :menu

:off
echo.
schtasks /Delete /F /TN "%TASK%"
pause
goto :menu

:showlog
echo.
if exist "%CSV%" (powershell -NoProfile -Command "Get-Content -Path '%CSV%' -Tail 15") else (echo No log yet - choose [1] first.)
echo.
pause
goto :menu

:openfolder
start "" "%ROOT%\Screenshots"
goto :menu
