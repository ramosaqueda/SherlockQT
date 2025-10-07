@echo off
REM Script para compilar Sherlock GUI AUTÓNOMO desde un Virtual Environment
REM Detecta y activa automáticamente el venv donde está instalado Sherlock

title Sherlock GUI - Compilador desde VENV

echo.
echo ========================================
echo   SHERLOCK GUI - COMPILADOR VENV
echo ========================================
echo.
echo Este script activará automáticamente tu entorno virtual
echo donde está instalado Sherlock y compilará el ejecutable
echo autónomo con todo incluido.
echo.

REM Función para detectar comando Python
:detect_python_cmd
py --version >nul 2>&1
if %errorlevel% neq 0 (
    python --version >nul 2>&1
    if %errorlevel% neq 0 (
        echo ❌ Python no encontrado
        pause
        exit /b 1
    ) else (
        set PYTHON_CMD=python
        echo ✅ Python encontrado con comando 'python'
    )
) else (
    set PYTHON_CMD=py
    echo ✅ Python encontrado con comando 'py'
)

REM Verificar si ya estamos en un venv
echo.
echo [1/9] Verificando entorno virtual...
%PYTHON_CMD% -c "
import sys
import os
if hasattr(sys, 'real_prefix') or (hasattr(sys, 'base_prefix') and sys.base_prefix != sys.prefix):
    venv_path = sys.prefix
    print(f'✅ VENV ACTIVO: {venv_path}')
    print('📁 Entorno virtual ya está activado')
else:
    print('⚠️ No hay venv activo - buscando myenv...')
"

REM Intentar activar venv si no está activo
if not defined VIRTUAL_ENV (
    echo 🔍 Buscando y activando venv 'myenv'...
    
    REM Buscar myenv en ubicaciones comunes
    set VENV_PATH=
    if exist "myenv\Scripts\activate.bat" (
        set VENV_PATH=myenv
        echo ✅ Encontrado: myenv\Scripts\activate.bat
    ) else if exist "..\myenv\Scripts\activate.bat" (
        set VENV_PATH=..\myenv
        echo ✅ Encontrado: ..\myenv\Scripts\activate.bat
    ) else if exist "..\..\myenv\Scripts\activate.bat" (
        set VENV_PATH=..\..\myenv
        echo ✅ Encontrado: ..\..\myenv\Scripts\activate.bat
    ) else if exist "venv\Scripts\activate.bat" (
        set VENV_PATH=venv
        echo ✅ Encontrado: venv\Scripts\activate.bat (usando venv como alternativa)
    ) else if exist "env\Scripts\activate.bat" (
        set VENV_PATH=env
        echo ✅ Encontrado: env\Scripts\activate.bat (usando env como alternativa)
    )
    
    if defined VENV_PATH (
        echo 🚀 Activando entorno virtual: %VENV_PATH%
        call "%VENV_PATH%\Scripts\activate.bat"
        
        REM Verificar que la activación funcionó
        if defined VIRTUAL_ENV (
            echo ✅ VENV activado exitosamente: %VIRTUAL_ENV%
        ) else (
            echo ⚠️ VENV activado pero VIRTUAL_ENV no definido
        )
    ) else (
        echo.
        echo ❌ No se encontró el entorno virtual 'myenv'
        echo.
        echo 💡 OPCIONES:
        echo 1. Ejecuta este script desde la carpeta donde está 'myenv'
        echo 2. O activa manualmente tu venv antes de ejecutar:
        echo    myenv\Scripts\activate.bat
        echo    build_exe_with_venv.bat
        echo.
        echo 📁 Ubicaciones buscadas:
        echo    - .\myenv\Scripts\activate.bat
        echo    - ..\myenv\Scripts\activate.bat  
        echo    - ..\..\myenv\Scripts\activate.bat
        echo    - .\venv\Scripts\activate.bat
        echo    - .\env\Scripts\activate.bat
        echo.
        pause
        exit /b 1
    )
) else (
    echo ✅ VENV ya estaba activo: %VIRTUAL_ENV%
)

REM Actualizar comando Python para usar el del venv
echo.
echo [2/9] Configurando Python del venv...
where python >nul 2>&1
if %errorlevel% equ 0 (
    set PYTHON_CMD=python
    echo ✅ Usando Python del venv
) else (
    echo ⚠️ Python del venv no encontrado, usando comando original
)

%PYTHON_CMD% -c "
import sys
print(f'🐍 Python activo: {sys.executable}')
print(f'📁 Prefijo: {sys.prefix}')
"

REM Verificar que Sherlock esté disponible en el venv
echo.
echo [3/9] Verificando Sherlock en venv...
%PYTHON_CMD% -c "
import sherlock
import os
print('✅ Sherlock disponible en venv')
sherlock_path = os.path.dirname(sherlock.__file__)
print(f'📁 Ubicación: {sherlock_path}')

# Verificar data.json
data_json = os.path.join(sherlock_path, 'resources', 'data.json')
if os.path.exists(data_json):
    import json
    with open(data_json, 'r', encoding='utf-8') as f:
        data = json.load(f)
        print(f'📊 data.json: {len(data)} sitios disponibles')
else:
    print('⚠️ data.json no encontrado')
" 2>nul

if %errorlevel% neq 0 (
    echo ❌ Sherlock no está disponible en el venv activo
    echo.
    echo 💡 SOLUCIONES:
    echo 1. Instala Sherlock en tu venv: pip install sherlock-project
    echo 2. O verifica que el venv correcto esté activado
    echo 3. O ejecuta desde donde tengas Sherlock instalado
    echo.
    pause
    exit /b 1
)

REM Verificar PyInstaller en venv
echo.
echo [4/9] Verificando PyInstaller en venv...
pyinstaller --version >nul 2>&1
if %errorlevel% neq 0 (
    echo 📦 PyInstaller no está en el venv, instalando...
    pip install pyinstaller
    if %errorlevel% neq 0 (
        echo ❌ Error instalando PyInstaller en venv
        pause
        exit /b 1
    )
    echo ✅ PyInstaller instalado en venv
) else (
    echo ✅ PyInstaller disponible en venv
)

REM Verificar archivo principal
echo.
echo [5/9] Verificando archivos del proyecto...
if not exist "sherlock_ultimate_clean.py" (
    echo ❌ No se encuentra sherlock_ultimate_clean.py
    pause
    exit /b 1
)
echo ✅ GUI principal encontrado

REM Preparar archivos de Sherlock del venv
echo.
echo [6/9] Preparando archivos de Sherlock del venv...
if not exist "temp_sherlock_venv" mkdir "temp_sherlock_venv"

%PYTHON_CMD% -c "
import sherlock
import os
import shutil
import json

# Obtener ruta de Sherlock en el venv
sherlock_path = os.path.dirname(sherlock.__file__)
print(f'📦 Copiando desde venv: {sherlock_path}')

# Copiar archivos críticos
files_to_copy = {
    'resources/data.json': 'data.json',
    '__init__.py': 'sherlock_init.py',
    'sherlock.py': 'sherlock_main.py'
}

for src_rel, dst_name in files_to_copy.items():
    src = os.path.join(sherlock_path, src_rel)
    dst = os.path.join('temp_sherlock_venv', dst_name)
    
    if os.path.exists(src):
        # Crear directorio destino si no existe
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(src, dst)
        print(f'✅ Copiado: {src_rel} -> {dst_name}')
    else:
        print(f'⚠️ No encontrado: {src_rel}')

print('📦 Archivos preparados para inclusión en ejecutable')
"

REM Limpiar compilaciones anteriores
echo.
echo [7/9] Limpiando compilaciones anteriores...
if exist "dist" rmdir /s /q "dist"
if exist "build" rmdir /s /q "build" 
if exist "*.spec" del "*.spec"
echo ✅ Limpieza completada

REM Compilar con PyInstaller usando el venv
echo.
echo [8/9] Compilando ejecutable AUTÓNOMO desde venv...
echo ⏳ Esto puede tomar varios minutos...
echo 💡 Usando Sherlock instalado en: %VIRTUAL_ENV%
echo.

REM Comando de compilación optimizado para venv
pyinstaller ^
    --name "SherlockGUI_Standalone_VENV" ^
    --windowed ^
    --onefile ^
    --clean ^
    --noconfirm ^
    --add-data "temp_sherlock_venv\data.json;sherlock\resources" ^
    --add-data "temp_sherlock_venv\*.py;sherlock" ^
    --hidden-import PyQt5.sip ^
    --hidden-import PyQt5.QtCore ^
    --hidden-import PyQt5.QtGui ^
    --hidden-import PyQt5.QtWidgets ^
    --hidden-import sherlock ^
    --hidden-import sherlock.sherlock ^
    --hidden-import requests ^
    --hidden-import beautifulsoup4 ^
    --hidden-import bs4 ^
    --hidden-import lxml ^
    --hidden-import urllib3 ^
    --hidden-import certifi ^
    --hidden-import charset_normalizer ^
    --hidden-import idna ^
    --hidden-import PySocks ^
    --collect-submodules sherlock ^
    --collect-data sherlock ^
    --collect-all sherlock-project ^
    sherlock_ultimate_clean.py

if %errorlevel% neq 0 (
    echo ❌ Error durante la compilación
    echo 💡 Revisa los mensajes de error arriba
    pause
    exit /b 1
)

REM Verificar resultado
echo.
echo [9/9] Verificando ejecutable generado...
if exist "dist\SherlockGUI_Standalone_VENV.exe" (
    echo ✅ Ejecutable VENV creado exitosamente
    
    for %%A in ("dist\SherlockGUI_Standalone_VENV.exe") do (
        set size=%%~zA
        set /a size_mb=!size!/1024/1024
        echo 📏 Tamaño: !size_mb! MB
    )
    
    echo 📁 Ubicación: dist\SherlockGUI_Standalone_VENV.exe
) else (
    echo ❌ No se generó el ejecutable
    pause
    exit /b 1
)

REM Crear paquete final
echo.
echo 📦 Creando paquete de distribución VENV...
if exist "SherlockGUI_VENV_Standalone" rmdir /s /q "SherlockGUI_VENV_Standalone"
mkdir "SherlockGUI_VENV_Standalone"

REM Copiar ejecutable
copy "dist\SherlockGUI_Standalone_VENV.exe" "SherlockGUI_VENV_Standalone\" >nul
echo ✅ Ejecutable copiado

REM Copiar logo si existe
if exist "logo.png" (
    copy "logo.png" "SherlockGUI_VENV_Standalone\" >nul
    echo ✅ Logo incluido
)

REM Crear README específico para versión VENV
echo Sherlock OSINT GUI - Ejecutable AUTÓNOMO (Compilado desde VENV) > "SherlockGUI_VENV_Standalone\README.txt"
echo. >> "SherlockGUI_VENV_Standalone\README.txt"
echo ¡EJECUTABLE COMPLETAMENTE AUTÓNOMO CON SHERLOCK INCLUIDO! >> "SherlockGUI_VENV_Standalone\README.txt"
echo. >> "SherlockGUI_VENV_Standalone\README.txt"
echo INSTRUCCIONES: >> "SherlockGUI_VENV_Standalone\README.txt"
echo 1. Ejecuta SherlockGUI_Standalone_VENV.exe >> "SherlockGUI_VENV_Standalone\README.txt"
echo 2. ¡NO necesitas Python, pip, ni Sherlock instalados! >> "SherlockGUI_VENV_Standalone\README.txt"
echo 3. Funciona completamente offline para la interfaz >> "SherlockGUI_VENV_Standalone\README.txt"
echo 4. Solo necesita internet para las búsquedas OSINT >> "SherlockGUI_VENV_Standalone\README.txt"
echo. >> "SherlockGUI_VENV_Standalone\README.txt"
echo CARACTERÍSTICAS ESPECIALES: >> "SherlockGUI_VENV_Standalone\README.txt"
echo ✅ Compilado desde Virtual Environment >> "SherlockGUI_VENV_Standalone\README.txt"
echo ✅ Sherlock %VIRTUAL_ENV% integrado >> "SherlockGUI_VENV_Standalone\README.txt"
echo ✅ Todas las dependencias del venv incluidas >> "SherlockGUI_VENV_Standalone\README.txt"
echo ✅ Datos actualizados de Sherlock incluidos >> "SherlockGUI_VENV_Standalone\README.txt"

REM Limpiar archivos temporales
echo.
echo 🗑️ Limpiando archivos temporales del venv...
if exist "temp_sherlock_venv" rmdir /s /q "temp_sherlock_venv"

echo.
echo ========================================
echo    ¡COMPILACIÓN VENV COMPLETADA!
echo ========================================
echo.
echo 🎉 Tu ejecutable AUTÓNOMO desde VENV está listo
echo 📁 Ejecutable: dist\SherlockGUI_Standalone_VENV.exe
echo 📦 Paquete: SherlockGUI_VENV_Standalone\
echo 🌐 VENV usado: %VIRTUAL_ENV%
echo.
echo ✨ VENTAJAS DE LA VERSIÓN VENV:
echo    ✅ Sherlock exactamente como en tu venv
echo    ✅ Mismas versiones de dependencias
echo    ✅ Datos actualizados incluidos
echo    ✅ Completamente portable
echo    ✅ Usuario NO necesita instalar nada
echo.
echo ⚠️ TAMAÑO: ~150-200 MB (normal para versión completa)
echo.

REM Probar ejecutable
echo ¿Quieres probar el ejecutable VENV ahora? (S/N)
set /p test_exe=
if /i "%test_exe%"=="S" (
    echo 🧪 Iniciando ejecutable desde VENV...
    start "" "dist\SherlockGUI_Standalone_VENV.exe"
    echo ✅ Si se abre correctamente, ¡tu ejecutable VENV está listo!
)

echo.
echo ¡Compilación VENV finalizada!
echo 💡 El ejecutable incluye Sherlock exactamente como está en tu venv
pause