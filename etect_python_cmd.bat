@echo off
REM Script para detectar automáticamente el comando correcto de Python en Windows
REM Funciona tanto con instalaciones modernas (py) como clásicas (python)

title Detector de Comando Python

echo.
echo ========================================
echo    DETECTOR DE COMANDO PYTHON
echo ========================================
echo.
echo Este script detecta automáticamente si usar
echo 'py' o 'python' en tu sistema Windows.
echo.

REM Función para detectar comando Python
:detect_python_cmd
set PYTHON_CMD=

echo 🔍 Probando comando 'py' (Python Launcher - Recomendado)...
py --version >nul 2>&1
if %errorlevel% equ 0 (
    set PYTHON_CMD=py
    for /f "tokens=2" %%i in ('py --version 2^>^&1') do set PYTHON_VERSION=%%i
    echo ✅ ENCONTRADO: 'py' funciona - Python %PYTHON_VERSION%
    echo    💡 Python Launcher detectado (instalación moderna)
    goto :python_found
)

echo ⚠️ Comando 'py' no disponible, probando 'python'...
python --version >nul 2>&1
if %errorlevel% equ 0 (
    set PYTHON_CMD=python
    for /f "tokens=2" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
    echo ✅ ENCONTRADO: 'python' funciona - Python %PYTHON_VERSION%
    echo    💡 Instalación clásica detectada
    goto :python_found
)

echo ❌ NINGÚN COMANDO FUNCIONA
echo.
echo 💡 PYTHON NO ESTÁ INSTALADO O NO ESTÁ EN PATH
echo.
echo Instrucciones para instalar Python:
echo 1. Ve a https://python.org/downloads/
echo 2. Descarga Python 3.8+ (MARCA "Add Python to PATH")
echo 3. Reinstala y ejecuta este script nuevamente
echo.
pause
exit /b 1

:python_found
echo.
echo ========================================
echo         DETECCIÓN COMPLETADA
echo ========================================
echo.
echo ✅ Comando a usar: %PYTHON_CMD%
echo 📦 Versión: %PYTHON_VERSION%
echo.

REM Verificar pip
echo 🔍 Verificando pip...
%PYTHON_CMD% -m pip --version >nul 2>&1
if %errorlevel% equ 0 (
    echo ✅ pip disponible
) else (
    echo ⚠️ pip no disponible - puede haber problemas
)

REM Mostrar información adicional
echo.
echo 📋 INFORMACIÓN ADICIONAL:
%PYTHON_CMD% -c "
import sys
import platform

print(f'🐍 Python: {sys.version}')
print(f'💻 Sistema: {platform.system()} {platform.release()}')  
print(f'🏗️ Arquitectura: {platform.architecture()[0]}')
print(f'📁 Ejecutable: {sys.executable}')
"

echo.
echo 💡 PARA USAR EN TUS SCRIPTS:
echo    Reemplaza 'python' con '%PYTHON_CMD%'
echo    Ejemplo: %PYTHON_CMD% mi_script.py
echo.

REM Crear archivo de configuración
echo # Configuración de comando Python detectada > python_cmd_config.txt
echo PYTHON_CMD=%PYTHON_CMD% >> python_cmd_config.txt
echo PYTHON_VERSION=%PYTHON_VERSION% >> python_cmd_config.txt
echo DETECTION_DATE=%date% %time% >> python_cmd_config.txt

echo 📄 Configuración guardada en: python_cmd_config.txt
echo.

REM Probar un comando simple
echo 🧪 Probando comando básico...
%PYTHON_CMD% -c "print('✅ Comando %PYTHON_CMD% funciona correctamente')"

if %errorlevel% equ 0 (
    echo.
    echo 🎉 ¡TODO LISTO! Tu comando Python es: %PYTHON_CMD%
    echo.
    echo Ahora puedes usar los scripts de compilación con confianza.
    echo Todos los scripts han sido actualizados para detectar
    echo automáticamente si usar 'py' o 'python'.
) else (
    echo.
    echo ⚠️ Hay un problema con el comando detectado
)

echo.
pause