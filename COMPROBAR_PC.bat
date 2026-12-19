@echo off
cd /d "%~dp0"
title IA OFFLINE - Comprobar PC
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0herramientas\comprobar_pc.ps1"
echo.
pause
