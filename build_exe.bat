@echo off
REM Script batch para compilar Sherlock GUI a ejecutable de Windows
REM Versión simplificada para usuarios que prefieren comandos directos

title Sherlock GUI - Compilador Ejecutable

echo.
echo ========================================
echo    SHERLOCK GUI - COMPILADOR EXE
echo ========================================
echo.

REM Verificar que Python esté instalado
echo [1/7] Verificando Python...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Python no encontrado
    echo 💡 Instala Python desde python.org
    pause
    exit /b 1
)
echo ✅ Python encontrado

REM Verificar que PyQt5 esté instalado
echo.
echo [2/7] Verificando PyQt5...
python -c "import PyQt5; print('✅ PyQt5 OK')" 2>nul
if %errorlevel% neq 0 (
    echo ❌ PyQt5 no está instalado
    echo 💡 Instálalo con: pip install PyQt5
    pause
    exit /b 1
)

REM Verificar archivo principal
echo.
echo [3/7] Verificando archivos...
if not exist "sherlock_ultimate_clean.py" (
    echo ❌ No se encuentra sherlock_ultimate_clean.py
    echo 💡 Asegúrate de tener el archivo en esta carpeta
    pause
    exit /b 1
)
echo ✅ Archivo principal encontrado

REM Instalar PyInstaller si no está
echo.
echo [4/7] Verificando/Instalando PyInstaller...
pyinstaller --version >nul 2>&1
if %errorlevel% neq 0 (
    echo 📦 PyInstaller no encontrado, instalando...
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

REM Limpiar compilaciones anteriores
echo.
echo [5/7] Limpiando compilaciones anteriores...
if exist "dist" rmdir /s /q "dist"
if exist "build" rmdir /s /q "build"
if exist "*.spec" del "*.spec"
echo ✅ Limpieza completada

REM Compilar ejecutable
echo.
echo [6/7] Compilando ejecutable...
echo ⏳ Esto puede tomar varios minutos...
echo.

REM Comando de compilación con todas las opciones
set COMPILE_CMD=pyinstaller ^
    --name "SherlockGUI" ^
    --windowed ^
    --onefile ^
    --clean ^
    --hidden-import PyQt5.sip ^
    --hidden-import PyQt5.QtCore ^
    --hidden-import PyQt5.QtGui ^
    --hidden-import PyQt5.QtWidgets

REM Agregar logo si existe
if exist "logo.png" (
    echo 📦 Incluyendo logo.png...
    set COMPILE_CMD=%COMPILE_CMD% --add-data "logo.png;."
)

REM Agregar ícono si existe
if exist "sherlock_icon.ico" (
    echo 🎨 Usando ícono personalizado...
    set COMPILE_CMD=%COMPILE_CMD% --icon "sherlock_icon.ico"
)

REM Ejecutar compilación
%COMPILE_CMD% sherlock_ultimate_clean.py

if %errorlevel% neq 0 (
    echo ❌ Error durante la compilación
    echo 💡 Revisa los mensajes de error arriba
    pause
    exit /b 1
)

REM Verificar resultado
echo.
echo [7/7] Verificando resultado...
if exist "dist\SherlockGUI.exe" (
    echo ✅ Ejecutable creado exitosamente
    
    REM Mostrar información del archivo
    for %%A in ("dist\SherlockGUI.exe") do (
        set size=%%~zA
        set /a size_mb=!size!/1024/1024
        echo 📏 Tamaño: !size_mb! MB
    )
    
    echo 📁 Ubicación: dist\SherlockGUI.exe
) else (
    echo ❌ No se pudo crear el ejecutable
    pause
    exit /b 1
)

REM Crear carpeta de distribución
echo.
echo 📦 Creando paquete de distribución...

REM Crear carpeta
if exist "SherlockGUI_Portable" rmdir /s /q "SherlockGUI_Portable"
mkdir "SherlockGUI_Portable"

REM Copiar ejecutable
copy "dist\SherlockGUI.exe" "SherlockGUI_Portable\" >nul

REM Copiar logo si existe
if exist "logo.png" (
    copy "logo.png" "SherlockGUI_Portable\" >nul
    echo ✅ Logo incluido en el paquete
)

REM Crear README simple
echo Sherlock OSINT GUI - Ejecutable Portable > "SherlockGUI_Portable\LEEME.txt"
echo. >> "SherlockGUI_Portable\LEEME.txt"
echo INSTRUCCIONES: >> "SherlockGUI_Portable\LEEME.txt"
echo 1. Ejecuta SherlockGUI.exe >> "SherlockGUI_Portable\LEEME.txt"
echo 2. Asegurate de tener Sherlock instalado: pip install sherlock-project >> "SherlockGUI_Portable\LEEME.txt"
echo 3. Coloca tu logo.png en esta carpeta para usarlo >> "SherlockGUI_Portable\LEEME.txt"

echo ✅ Paquete portable creado en: SherlockGUI_Portable\

echo.
echo ========================================
echo       ¡COMPILACIÓN COMPLETADA!
echo ========================================
echo.
echo 🎉 Tu ejecutable está listo para distribuir
echo 📁 Ejecutable: dist\SherlockGUI.exe
echo 📦 Paquete completo: SherlockGUI_Portable\
echo.
echo 💡 IMPORTANTE:
echo    - El ejecutable NO incluye Sherlock
echo    - Los usuarios necesitan: pip install sherlock-project
echo    - Funciona en Windows 7/8/10/11 de 64-bit
echo.
echo ¿Quieres probar el ejecutable ahora? (S/N)
set /p test_exe=
if /i "%test_exe%"=="S" (
    echo 🧪 Iniciando ejecutable...
    start "" "dist\SherlockGUI.exe"
    echo ✅ Ejecutable iniciado
)

echo.
echo ¡Compilación finalizada!
pause