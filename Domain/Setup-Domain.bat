@echo off
title Veyon - domain deployment setup
:: Run on the DOMAIN CONTROLLER, from the copied VeyonDeploy folder (e.g. C:\VeyonDeploy).
net session >nul 2>&1 || (powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs" & exit /b)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup-Domain.ps1"
echo.
pause
