# compilar_portable.ps1 (Versión sin errores de Backtick)

# --- CONFIGURACIÓN ---
# Archivo principal de tu script Python
$ScriptFile = "sherlock_ultimate_clean.py"
# Nombre de la carpeta de tu entorno virtual
$VenvName = "myenv"
# Nombre del ejecutable final
$ExeName = "Sherlock-Ultimate-OSINT"
# Ruta al ejecutable de PyInstaller dentro del entorno virtual
$PyInstallerExe = ".\$VenvName\Scripts\pyinstaller.exe"
# Archivo de icono para el ejecutable (debe ser .ico)
$IconFile = "logo.ico" 
# --- FIN CONFIGURACIÓN ---


Write-Host "--- Proceso de Compilación Standalone (PowerShell) ---"

# 1. Verificar existencia de PyInstaller en el venv
if (-not (Test-Path $PyInstallerExe)) {
    Write-Error "❌ Error: No se encontró pyinstaller.exe en '$VenvName\Scripts\'. Asegúrate de que el entorno exista y PyInstaller esté instalado (pip install pyinstaller)."
    exit 1
}

# 2. Definición de argumentos de PyInstaller en un array (¡Más robusto!)
$Arguments = @(
    "--onefile";           # -F: Empaquetar todo en un único .exe.
    "--windowed";          # -w: Oculta la ventana de la consola (para GUI).
    "--name"; $ExeName;    # Nombre del ejecutable.
    "--icon"; $IconFile;   # Icono para el ejecutable.
    "--hidden-import"; "PyQt5.sip"; # Dependencia común de PyQt5.
    "--hidden-import"; "sherlock";  # **Dependencia forzada de Sherlock** (solución al problema anterior).
    "--add-data"; "logo.png;."; # Incluye el logo para que la GUI lo encuentre en runtime.
    "--noconfirm";         # Sobrescribe archivos sin preguntar.
    $ScriptFile            # El archivo principal a compilar.
)

# 3. Ejecución de la compilación
Write-Host "Iniciando compilación de $ScriptFile con argumentos seguros..."

& $PyInstallerExe $Arguments

# 4. Mensaje de resultado
if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✅ Compilación Standalone finalizada."
    Write-Host "El ejecutable portable se encuentra en: .\dist\$ExeName.exe"
    Write-Host "¡Ya incluye Python, PyQt5 y Sherlock!"
} else {
    Write-Error "❌ La compilación falló. Revisa el log de PyInstaller arriba."
}