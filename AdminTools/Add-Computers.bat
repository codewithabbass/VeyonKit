@echo off
setlocal
title Veyon - add computers
:: ---------------------------------------------------------------------------
:: Run on the ADMIN PC. Adds employee PCs to:
::   - Veyon Master (location "Office")
::   - the screenshot logger list (C:\VeyonMaster\VeyonLogger\hosts.txt)
:: Already-listed computers are skipped, so running it twice is safe.
:: ---------------------------------------------------------------------------

net session >nul 2>&1 || (powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs" & exit /b)

set "VCLI=C:\Program Files\Veyon\veyon-cli.exe"
set "ROOT=C:\VeyonMaster"
set "HOSTS=%ROOT%\VeyonLogger\hosts.txt"
set "LOCATION=Office"

if not exist "%VCLI%" (echo Veyon is not installed on this PC. & pause & exit /b 1)
tasklist /FI "IMAGENAME eq veyon-configurator.exe" 2>nul | find /I "veyon-configurator.exe" >nul && (
  echo Close Veyon Configurator first, then run this again.
  pause & exit /b 1
)
if not exist "%ROOT%\VeyonLogger" mkdir "%ROOT%\VeyonLogger"

:: make sure the location exists
"%VCLI%" networkobjects list 2>nul | findstr /I /R /C:"Location .%LOCATION%." >nul || "%VCLI%" networkobjects add location "%LOCATION%" >nul

:: make sure hosts.txt exists and ends with a line break
if not exist "%HOSTS%" (type nul > "%HOSTS%") else (
  (for /f "usebackq delims=" %%L in ("%HOSTS%") do @echo %%L) > "%HOSTS%.tmp"
  move /y "%HOSTS%.tmp" "%HOSTS%" >nul
)

echo.
echo  ==== Add computers to Veyon ====
echo   [1] Type them in one by one
echo   [2] Import a list file  (one line per PC:  Name;ComputerName-or-IP)
echo.
choice /C 12 /N /M "Choose 1 or 2: "
if errorlevel 2 goto :import

:manual
echo.
set "N="
set "H="
set /p "N=Employee or PC name (just press Enter to finish): "
if not defined N goto :done
set /p "H=Computer name or IP address: "
if not defined H goto :manual
ping -n 1 -w 1500 %H% >nul 2>&1 && (echo   Reachable.) || (echo   WARNING: no reply - PC may be off, or the name is wrong. Adding anyway.)
call :addone "%N%" "%H%"
goto :manual

:import
set "FILE=%ROOT%\computers.txt"
echo.
set /p "FILE=List file [%ROOT%\computers.txt]: "
if not exist "%FILE%" (echo File not found: %FILE% & pause & exit /b 1)
for /f "usebackq eol=# tokens=1,2 delims=;" %%a in ("%FILE%") do call :addone "%%a" "%%b"
goto :done

:addone
setlocal
set "N=%~1"
set "H=%~2"
if not defined H set "H=%N%"
"%VCLI%" networkobjects list 2>nul | findstr /I /R /C:"host address: .%H%. " >nul
if errorlevel 1 (
  "%VCLI%" networkobjects add computer "%N%" "%H%" "" "%LOCATION%" >nul && echo   + Veyon Master : %N% = %H%
) else (
  echo   = Veyon Master : %H% already listed
)
findstr /I /C:";%H%" "%HOSTS%" >nul 2>&1
if errorlevel 1 (
  >>"%HOSTS%" echo %N%;%H%
  echo   + Logger list  : %N% = %H%
) else (
  echo   = Logger list  : %H% already listed
)
endlocal
exit /b

:done
echo.
echo Done. Close and reopen Veyon Master to see the new computers.
pause
exit /b 0
