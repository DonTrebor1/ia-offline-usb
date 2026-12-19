@echo off
setlocal
cd /d "%~dp0"
title IA OFFLINE

:menu
cls
echo ==================================================
echo                 IA OFFLINE - MENU
echo ==================================================
echo.
echo   1. Gemma 4 26B A4B   (NVIDIA 16 GB o mas)
echo   2. GPT OSS 20B       (programar, NVIDIA 16 GB)
echo   3. Qwen3.5 9B        (NVIDIA 8-12 GB)
echo   4. Nemotron Bolt     (NVIDIA 4-8 GB)
echo   5. Qwen3.5 4B CPU    (PC sin grafica)
echo   6. Elegir a mano     (abre el lanzador)
echo   7. Salir
echo.
echo   No sabes cual? Ejecuta COMPROBAR_PC.bat
echo.
choice /c 1234567 /n /m "Elige una opcion (1-7): "
set "op=%errorlevel%"

if "%op%"=="7" exit /b
if "%op%"=="6" (
    start "" "%~dp0koboldcpp.exe"
    exit /b
)
if "%op%"=="1" set "cfg=gemma"
if "%op%"=="2" set "cfg=gptoss"
if "%op%"=="3" set "cfg=qwen9b"
if "%op%"=="4" set "cfg=nemotron"
if "%op%"=="5" set "cfg=qwen4b-cpu"

if not exist "koboldcpp.exe" (
    echo.
    echo  [ERROR] No encuentro koboldcpp.exe en la raiz del pendrive.
    echo  Mira el paso 3 del README.md
    echo.
    pause
    goto menu
)

if not exist "configs\%cfg%.kcpps" (
    echo.
    echo  [ERROR] No encuentro configs\%cfg%.kcpps
    echo  Abre koboldcpp.exe, configura el modelo y guardalo con Save
    echo  en la carpeta configs con ese nombre. Mira el paso 5 del README.md
    echo.
    pause
    goto menu
)

echo.
echo  Cargando %cfg%... la primera vez puede tardar unos minutos.
echo  Cuando termine se abrira el navegador en http://localhost:5001
echo  Para cerrar la IA, cierra la ventana de KoboldCpp.
echo.
koboldcpp.exe --config "configs\%cfg%.kcpps"
endlocal
