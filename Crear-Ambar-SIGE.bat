@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "RELEASE_ROOT=%~dp0.."
set "AMBAR_SOURCE="
for /d %%D in ("%RELEASE_ROOT%\*digo Fuente") do if exist "%%~fD\Ambar\build-windows.ps1" set "AMBAR_SOURCE=%%~fD\Ambar"
for /d %%D in ("%RELEASE_ROOT%\*digo Fuente") do if not defined AMBAR_SOURCE if exist "%%~fD\build-windows.ps1" set "AMBAR_SOURCE=%%~fD"
if not defined AMBAR_SOURCE (
    echo No se encontro el proyecto junto a la carpeta Instalador.
    goto :failure
)
for %%F in (frontend\src\main.py ambar_common\pyproject.toml logo-sige.jpg) do if not exist "%AMBAR_SOURCE%\%%F" (
    echo Falta %%F en Codigo Fuente.
    goto :failure
)
if /i "%~1"=="--verificar" (
    echo Estructura de compilacion correcta.
    exit /b 0
)

rem Compilar en una carpeta temporal del equipo, incluso si el codigo esta en USB.
set "AMBAR_WORK=%TEMP%\Ambar-SIGE-build-%RANDOM%-%RANDOM%"
mkdir "%AMBAR_WORK%" || goto :failure
set "AMBAR_CREATED_WORK=1"
copy /y "%AMBAR_SOURCE%\build-windows.ps1" "%AMBAR_WORK%\" >nul || goto :failure
copy /y "%AMBAR_SOURCE%\logo-sige.jpg" "%AMBAR_WORK%\" >nul || goto :failure
robocopy "%AMBAR_SOURCE%\frontend\src" "%AMBAR_WORK%\frontend\src" /s /xd __pycache__ /xf api_config.py /njh /njs /ndl /nfl
if errorlevel 8 goto :failure
robocopy "%AMBAR_SOURCE%\ambar_common" "%AMBAR_WORK%\ambar_common" /s /xd __pycache__ tests *.egg-info /njh /njs /ndl /nfl
if errorlevel 8 goto :failure

echo [1/3] Preparando el entorno y las dependencias...
py -3 -c "import sys; sys.exit(sys.version_info < (3, 10))" >nul 2>&1
if errorlevel 1 (
    python -m venv "%AMBAR_WORK%\backend\venv"
) else (
    py -3 -m venv "%AMBAR_WORK%\backend\venv"
)
if errorlevel 1 (
    echo Para compilar se requiere Python 3 para Windows x64.
    goto :failure
)
set "AMBAR_PY=%AMBAR_WORK%\backend\venv\Scripts\python.exe"
"%AMBAR_PY%" -c "import platform, sys; sys.exit(sys.version_info < (3, 10) or platform.machine().upper() != 'AMD64')"
if errorlevel 1 (
    echo Use Python 3.10 o posterior para Windows x64.
    goto :failure
)
"%AMBAR_PY%" -m pip install "flet==1.0.4" "flet-cli==1.0.4" "flet-desktop==1.0.4" "pyinstaller==6.22.3" "httpx>=0.28,<1" Pillow "%AMBAR_WORK%\ambar_common"
if errorlevel 1 goto :failure

echo [2/3] Generando Ambar-SIGE.exe con Flet Pack...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%AMBAR_WORK%\build-windows.ps1" -ApiUrl "https://ambar-api-y5be.onrender.com" -IconPath "logo-sige.jpg" -OutputName "Ambar-SIGE"
if errorlevel 1 goto :failure
if not exist "%AMBAR_WORK%\dist\Ambar-SIGE.exe" goto :failure

echo [3/3] Copiando el ejecutable...
if not exist "%RELEASE_ROOT%\Ejecutable\" mkdir "%RELEASE_ROOT%\Ejecutable" || goto :failure
copy /y "%AMBAR_WORK%\dist\Ambar-SIGE.exe" "%RELEASE_ROOT%\Ejecutable\Ambar-SIGE.exe" >nul
if errorlevel 1 goto :failure
echo Listo. Abre Ambar-SIGE.exe en la carpeta Ejecutable.
set "AMBAR_EXIT=0"
goto :finish

:failure
echo No se completo la compilacion. Revisa el mensaje anterior.
set "AMBAR_EXIT=1"

:finish
if defined AMBAR_CREATED_WORK powershell.exe -NoProfile -Command "$p = (Resolve-Path -LiteralPath $env:AMBAR_WORK).ProviderPath; $base = (Resolve-Path -LiteralPath $env:TEMP).ProviderPath; if ((Split-Path -Parent $p) -eq $base -and (Split-Path -Leaf $p) -match '^Ambar-SIGE-build-[0-9]+-[0-9]+$' -and -not ((Get-Item -LiteralPath $p).Attributes -band [IO.FileAttributes]::ReparsePoint)) { Remove-Item -LiteralPath $p -Recurse -Force }"
pause
exit /b %AMBAR_EXIT%
