@echo off
cd /d "%~dp0"
title IA OFFLINE - Descargar
echo Descarga KoboldCpp y los modelos (unos 44 GB en total) y verifica los hashes.
echo Para bajar solo uno: DESCARGAR_TODO.bat qwen4b   (nombres: kobold gemma gptoss qwen9b nemotron qwen4b)
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0herramientas\descargar.ps1" %*
echo.
pause
