@echo off
REM Script para instalar todas las dependencias necesarias para compilar

title Instalador de Dependencias - Sherlock GUI

echo.
echo ========================================
echo   SHERLOCK GUI - INSTALADOR BUILD
echo ========================================
echo.
echo Este script instalará todo lo necesario para compilar
echo el ejecutable de Sherlock GUI en Windows.
echo.
pause

REM Verificar Python
echo [1/5] Verificando Python...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Python no está instalado
    echo.
    echo 💡 INSTRUCCIONES:
    echo 1. Ve a https://python.org/downloads/
    echo 2. Descarga Python 3.8 o superior
    echo 3. Durante instalación, marca "Add Python to PATH"
    echo 4. Ejecuta este script nuevamente
    echo.
    pause
    exit /b 1
)

for /f "tokens=2" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
echo ✅ Python %PYTHON_VERSION% encontrado

REM Actualizar pip
echo.
echo [2/5] Actualizando pip...
python -m pip install --upgrade pip
if %errorlevel% neq 0 (
    echo ⚠️ No se pudo actualizar pip, continuando...
) else (
    echo ✅ pip actualizado
)

REM Instalar PyQt5
echo.
echo [3/5] Instalando PyQt5...
python -c "import PyQt5" >nul 2>&1
if %errorlevel% neq 0 (
    echo 📦 PyQt5 no está instalado, instalando...
    pip install PyQt5
    if %errorlevel% neq 0 (
        echo ❌ Error instalando PyQt5
        echo 💡 Intenta: pip install PyQt5 --user
        pause
        exit /b 1
    )
    echo ✅ PyQt5 instalado
) else (
    echo ✅ PyQt5 ya está instalado
)

REM Instalar PyInstaller
echo.
echo [4/5] Instalando PyInstaller...
pyinstaller --version >nul 2>&1
if %errorlevel% neq 0 (
    echo 📦 PyInstaller no está instalado, instalando...
    pip install pyinstaller
    if %errorlevel% neq 0 (
        echo ❌ Error instalando PyInstaller
        pause
        exit /b 1
    )
    echo ✅ PyInstaller instalado
) else (
    echo ✅ PyInstaller ya está instalado
)

REM Instalar dependencias opcionales
echo.
echo [5/5] Instalando dependencias opcionales...

REM Pillow para conversión de íconos
python -c "import PIL" >nul 2>&1
if %errorlevel% neq 0 (
    echo 📦 Instalando Pillow (para conversión de íconos)...
    pip install Pillow
    if %errorlevel% neq 0 (
        echo ⚠️ No se pudo instalar Pillow, continuando...
    ) else (
        echo ✅ Pillow instalado
    )
) else (
    echo ✅ Pillow ya está instalado
)

REM Verificar Sherlock (opcional para el desarrollador)
echo.
echo 📋 Verificando Sherlock (opcional)...
sherlock --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠️ Sherlock no está instalado
    echo 💡 Para probar el GUI, instálalo con: pip install sherlock-project
    echo    (No es necesario para compilar el ejecutable)
) else (
    echo ✅ Sherlock está disponible
)

echo.
echo ========================================
echo     ¡INSTALACIÓN COMPLETADA!
echo ========================================
echo.
echo ✅ Todas las dependencias están listas
echo 🔨 Ya puedes compilar el ejecutable con:
echo    - build_exe.bat (simple)
echo    - python build_windows_exe.py (avanzado)
echo.

REM Crear archivo de verificación
echo # Dependencias instaladas > build_ready.txt
echo Python: %PYTHON_VERSION% >> build_ready.txt
echo PyQt5: OK >> build_ready.txt
echo PyInstaller: OK >> build_ready.txt
echo Fecha: %date% %time% >> build_ready.txt

echo 📄 Archivo de verificación creado: build_ready.txt
echo.
echo ¿Quieres compilar el ejecutable ahora? (S/N)
set /p compile_now=
if /i "%compile_now%"=="S" (
    if exist "build_exe.bat" (
        echo 🚀 Iniciando compilación...
        call build_exe.bat
    ) else (
        echo ⚠️ No se encuentra build_exe.bat
        echo 💡 Crea el archivo build_exe.bat o usa build_windows_exe.py
    )
)

echo.
echo ¡Instalación finalizada!
pause