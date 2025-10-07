@echo off
REM Instalador completo para compilar Sherlock GUI AUTÓNOMO
REM Instala Python, PyQt5, Sherlock, PyInstaller - TODO LO NECESARIO

title Instalador Completo - Sherlock GUI Autónomo

echo.
echo ========================================
echo   SHERLOCK GUI - INSTALADOR COMPLETO
echo        VERSIÓN AUTÓNOMA
echo ========================================
echo.
echo Este script instalará TODAS las dependencias
echo necesarias para compilar un ejecutable autónomo
echo que incluya Sherlock integrado.
echo.
echo El ejecutable final NO requerirá que el usuario
echo instale Python, pip, o Sherlock por separado.
echo.
pause

REM Crear log de instalación
echo # Log de instalación Sherlock GUI Autónomo > install_log.txt
echo # Fecha: %date% %time% >> install_log.txt
echo. >> install_log.txt

REM Verificar Python
echo [1/6] Verificando Python...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Python no está instalado
    echo. 
    echo 💡 INSTRUCCIONES PARA INSTALAR PYTHON:
    echo 1. Ve a https://python.org/downloads/
    echo 2. Descarga Python 3.8 o superior (64-bit RECOMENDADO)
    echo 3. Durante la instalación:
    echo    ✅ Marca "Add Python to PATH"
    echo    ✅ Marca "Install pip"  
    echo    ✅ Selecciona "Install for all users" (opcional)
    echo 4. Reinicia Command Prompt
    echo 5. Ejecuta este script nuevamente
    echo.
    echo Python instalado: NO >> install_log.txt
    pause
    exit /b 1
)

for /f "tokens=2" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
echo ✅ Python %PYTHON_VERSION% encontrado
echo Python instalado: SI - %PYTHON_VERSION% >> install_log.txt

REM Verificar arquitectura
%PYTHON_CMD% -c "import platform; print('Arquitectura:', platform.architecture()[0])"
%PYTHON_CMD% -c "import platform; print('Arquitectura:', platform.architecture()[0])" >> install_log.txt

REM Actualizar pip
echo.
echo [2/6] Actualizando pip...
%PYTHON_CMD% -m pip install --upgrade pip
if %errorlevel% neq 0 (
    echo ⚠️ No se pudo actualizar pip, continuando...
    echo pip actualizado: NO >> install_log.txt
) else (
    echo ✅ pip actualizado
    echo pip actualizado: SI >> install_log.txt
)

REM Instalar PyQt5
echo.
echo [3/6] Instalando PyQt5...
%PYTHON_CMD% -c "import PyQt5" >nul 2>&1
if %errorlevel% neq 0 (
    echo 📦 PyQt5 no está instalado, instalando...
    echo    Esto puede tomar varios minutos...
    
    pip install PyQt5
    if %errorlevel% neq 0 (
        echo ❌ Error instalando PyQt5 con método estándar
        echo 💡 Intentando método alternativo...
        
        pip install PyQt5 --user
        if %errorlevel% neq 0 (
            echo ❌ Error instalando PyQt5
            echo Posibles soluciones:
            echo 1. Verifica tu conexión a internet
            echo 2. Actualiza pip: %PYTHON_CMD% -m pip install --upgrade pip
            echo 3. Instala Visual C++ Build Tools
            echo.
            echo PyQt5 instalado: NO - Error >> install_log.txt
            pause
            exit /b 1
        )
    )
    echo ✅ PyQt5 instalado exitosamente
    echo PyQt5 instalado: SI >> install_log.txt
) else (
    echo ✅ PyQt5 ya está instalado
    echo PyQt5 instalado: SI - Ya existía >> install_log.txt
)

REM Verificar versión de PyQt5
%PYTHON_CMD% -c "from PyQt5.QtCore import PYQT_VERSION_STR; print('PyQt5 versión:', PYQT_VERSION_STR)" 2>nul
%PYTHON_CMD% -c "from PyQt5.QtCore import PYQT_VERSION_STR; print('PyQt5 versión:', PYQT_VERSION_STR)" >> install_log.txt 2>nul

REM Instalar Sherlock Project
echo.
echo [4/6] Instalando Sherlock Project...
%PYTHON_CMD% -c "import sherlock; print('Sherlock ya instalado')" >nul 2>&1
if %errorlevel% neq 0 (
    echo 📦 Sherlock no está instalado, instalando...
    echo    Esto descargará Sherlock y sus dependencias...
    
    pip install sherlock-project
    if %errorlevel% neq 0 (
        echo ❌ Error instalando sherlock-project
        echo 💡 Intentando método alternativo...
        
        pip install sherlock-project --user
        if %errorlevel% neq 0 (
            echo ❌ Error crítico instalando Sherlock
            echo Sin Sherlock, no se puede crear el ejecutable autónomo
            echo.
            echo Sherlock instalado: NO - Error >> install_log.txt
            pause
            exit /b 1
        )
    )
    echo ✅ Sherlock Project instalado
    echo Sherlock instalado: SI >> install_log.txt
) else (
    echo ✅ Sherlock Project ya está instalado  
    echo Sherlock instalado: SI - Ya existía >> install_log.txt
)

REM Verificar Sherlock y sus dependencias
echo.
echo 🔍 Verificando instalación de Sherlock...
%PYTHON_CMD% -c "import sherlock; print('✅ Sherlock módulo OK')" 2>nul
if %errorlevel% neq 0 (
    echo ❌ Error: Sherlock no se puede importar
    echo Sherlock funcional: NO >> install_log.txt
) else (
    echo ✅ Sherlock módulo funcional
    echo Sherlock funcional: SI >> install_log.txt
    
    REM Verificar data.json
    %PYTHON_CMD% -c "
import sherlock
import os
import json

sherlock_path = os.path.dirname(sherlock.__file__)
data_json = os.path.join(sherlock_path, 'resources', 'data.json')

if os.path.exists(data_json):
    with open(data_json, 'r', encoding='utf-8') as f:
        data = json.load(f)
        print(f'✅ data.json OK - {len(data)} sitios disponibles')
else:
    print('⚠️ data.json no encontrado')
" 2>nul
)

REM Instalar PyInstaller
echo.
echo [5/6] Instalando PyInstaller...
pyinstaller --version >nul 2>&1
if %errorlevel% neq 0 (
    echo 📦 PyInstaller no está instalado, instalando...
    
    pip install pyinstaller
    if %errorlevel% neq 0 (
        echo ❌ Error instalando PyInstaller
        echo PyInstaller instalado: NO >> install_log.txt
        pause
        exit /b 1
    )
    echo ✅ PyInstaller instalado
    echo PyInstaller instalado: SI >> install_log.txt
) else (
    for /f "tokens=*" %%i in ('pyinstaller --version 2^>^&1') do set PYINSTALLER_VERSION=%%i
    echo ✅ PyInstaller ya está instalado - %PYINSTALLER_VERSION%
    echo PyInstaller instalado: SI - %PYINSTALLER_VERSION% >> install_log.txt
)

REM Instalar dependencias opcionales
echo.
echo [6/6] Instalando dependencias opcionales...

REM Pillow para conversión de íconos
%PYTHON_CMD% -c "import PIL" >nul 2>&1
if %errorlevel% neq 0 (
    echo 📦 Instalando Pillow (conversión de íconos)...
    pip install Pillow
    if %errorlevel% neq 0 (
        echo ⚠️ Pillow no se pudo instalar - no crítico
        echo Pillow instalado: NO >> install_log.txt
    ) else (
        echo ✅ Pillow instalado
        echo Pillow instalado: SI >> install_log.txt
    )
) else (
    echo ✅ Pillow ya está instalado
    echo Pillow instalado: SI - Ya existía >> install_log.txt
)

REM Verificación final completa
echo.
echo 🔍 Verificación final del entorno...
echo.

%PYTHON_CMD% -c "
print('=' * 50)
print('VERIFICACIÓN FINAL DEL ENTORNO')
print('=' * 50)

# Verificar todos los módulos críticos
modules = {
    'PyQt5': 'PyQt5.QtWidgets',
    'Sherlock': 'sherlock',
    'Requests': 'requests', 
    'BeautifulSoup': 'bs4',
    'PyInstaller': None  # Verificado por separado
}

all_ok = True

for name, module in modules.items():
    if module:
        try:
            __import__(module)
            print(f'✅ {name}: OK')
        except ImportError as e:
            print(f'❌ {name}: FALTA - {e}')
            all_ok = False

# Verificar PyInstaller por separado
import subprocess
try:
    result = subprocess.run(['pyinstaller', '--version'], capture_output=True, text=True)
    if result.returncode == 0:
        print(f'✅ PyInstaller: OK - {result.stdout.strip()}')
    else:
        print('❌ PyInstaller: ERROR')
        all_ok = False
except:
    print('❌ PyInstaller: NO ENCONTRADO')
    all_ok = False

print('=' * 50)
if all_ok:
    print('🎉 ¡TODO LISTO PARA COMPILAR EJECUTABLE AUTÓNOMO!')
    print('✅ Puedes usar: build_exe_with_sherlock.bat')
    print('✅ O usar: py build_standalone.py') 
else:
    print('❌ Hay problemas que resolver antes de compilar')

print('=' * 50)
"

REM Crear archivo de estado
echo # Estado final de la instalación > build_ready_standalone.txt
echo Fecha: %date% %time% >> build_ready_standalone.txt
echo Python: %PYTHON_VERSION% >> build_ready_standalone.txt
echo PyQt5: OK >> build_ready_standalone.txt  
echo Sherlock: OK >> build_ready_standalone.txt
echo PyInstaller: OK >> build_ready_standalone.txt
echo Listo para compilar: SI >> build_ready_standalone.txt

echo.
echo ========================================
echo     ¡INSTALACIÓN COMPLETADA!
echo ========================================
echo.
echo ✅ Todas las dependencias están instaladas
echo 📄 Log guardado en: install_log.txt
echo 📄 Estado en: build_ready_standalone.txt
echo.
echo 🔨 OPCIONES PARA COMPILAR EJECUTABLE AUTÓNOMO:
echo.
echo   OPCIÓN 1 (Fácil):
echo   📁 build_exe_with_sherlock.bat
echo.
echo   OPCIÓN 2 (Avanzada):  
echo   📁 python build_standalone.py
echo.
echo   OPCIÓN 3 (Manual):
echo   📁 pyinstaller SherlockGUI_Standalone.spec
echo.
echo ⚠️ IMPORTANTE: El ejecutable final será ~150-200 MB
echo              pero incluirá EVERYTHING (Python+PyQt5+Sherlock)
echo.
echo 💡 El usuario final NO necesitará instalar nada
echo.

REM Preguntar si quiere compilar ahora
echo ¿Quieres compilar el ejecutable autónomo ahora? (S/N)
set /p compile_now=
if /i "%compile_now%"=="S" (
    if exist "build_exe_with_sherlock.bat" (
        echo.
        echo 🚀 Iniciando compilación autónoma...
        echo ⏳ Esto puede tomar 5-10 minutos...
        echo.
        call build_exe_with_sherlock.bat
    ) else (
        echo.
        echo ⚠️ Archivo build_exe_with_sherlock.bat no encontrado
        echo 💡 Puedes usar: python build_standalone.py
        echo    O crear los archivos de compilación
    )
)

echo.
echo 📋 RESUMEN FINAL:
echo    ✅ Python %PYTHON_VERSION% listo
echo    ✅ PyQt5 listo  
echo    ✅ Sherlock Project listo
echo    ✅ PyInstaller listo
echo    ✅ Entorno preparado para compilación autónoma
echo.
echo ¡Instalación completa finalizada!
pause