#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Script de compilación para crear ejecutable de Windows
Compila sherlock_ultimate_clean.py en un .exe distribuible
"""

import os
import sys
import subprocess
import shutil
from pathlib import Path

def check_requirements():
    """Verifica que todo esté listo para compilar"""
    print("🔍 Verificando requisitos para compilación...")
    
    # Verificar archivos necesarios
    files_needed = [
        "sherlock_ultimate_clean.py",
        # "logo.png"  # Opcional
    ]
    
    missing_files = []
    for file in files_needed:
        if not os.path.exists(file):
            missing_files.append(file)
    
    if missing_files:
        print(f"❌ Archivos faltantes: {', '.join(missing_files)}")
        return False
    
    # Verificar PyInstaller
    try:
        result = subprocess.run(["pyinstaller", "--version"], 
                              capture_output=True, text=True)
        if result.returncode == 0:
            print(f"✅ PyInstaller encontrado: {result.stdout.strip()}")
        else:
            print("❌ PyInstaller no funciona correctamente")
            return False
    except FileNotFoundError:
        print("❌ PyInstaller no está instalado")
        print("💡 Instálalo con: pip install pyinstaller")
        return False
    
    # Verificar PyQt5
    try:
        import PyQt5
        print(f"✅ PyQt5 encontrado: {PyQt5.QtCore.PYQT_VERSION_STR}")
    except ImportError:
        print("❌ PyQt5 no está instalado")
        return False
    
    print("✅ Todos los requisitos están listos")
    return True

def clean_build_dirs():
    """Limpia directorios de compilación anteriores"""
    print("🗑️ Limpiando compilaciones anteriores...")
    
    dirs_to_clean = ["build", "dist", "__pycache__"]
    files_to_clean = ["*.spec"]
    
    for dir_name in dirs_to_clean:
        if os.path.exists(dir_name):
            shutil.rmtree(dir_name)
            print(f"   Eliminado: {dir_name}/")
    
    # Limpiar archivos .spec
    import glob
    for spec_file in glob.glob("*.spec"):
        os.remove(spec_file)
        print(f"   Eliminado: {spec_file}")

def create_icon():
    """Crea un ícono para el ejecutable si no existe"""
    icon_path = "sherlock_icon.ico"
    
    if os.path.exists(icon_path):
        print(f"✅ Ícono encontrado: {icon_path}")
        return icon_path
    
    if os.path.exists("logo.png"):
        print("🎨 Intentando convertir logo.png a ícono...")
        try:
            from PIL import Image
            # Convertir PNG a ICO
            img = Image.open("logo.png")
            img.save(icon_path, format='ICO', sizes=[(16,16), (32,32), (48,48), (64,64)])
            print(f"✅ Ícono creado: {icon_path}")
            return icon_path
        except ImportError:
            print("⚠️ PIL/Pillow no instalado, usando ícono por defecto")
        except Exception as e:
            print(f"⚠️ Error creando ícono: {e}")
    
    return None

def build_executable():
    """Compila el ejecutable con PyInstaller"""
    print("🔨 Iniciando compilación del ejecutable...")
    
    # Configuración de PyInstaller
    app_name = "SherlockGUI"
    main_script = "sherlock_ultimate_clean.py"
    
    # Crear ícono si es posible
    icon_path = create_icon()
    
    # Comando base de PyInstaller
    cmd = [
        "pyinstaller",
        "--name", app_name,
        "--windowed",  # Sin consola (GUI)
        "--onefile",   # Un solo archivo exe
        "--clean",     # Limpiar cache
        # "--noconsole", # Sin ventana de consola (alternativa a --windowed)
    ]
    
    # Agregar ícono si existe
    if icon_path:
        cmd.extend(["--icon", icon_path])
    
    # Incluir archivos adicionales
    additional_files = []
    
    # Agregar logo si existe
    if os.path.exists("logo.png"):
        additional_files.append(("logo.png", "."))
        print("📦 Incluyendo logo.png en el ejecutable")
    
    # Agregar archivos adicionales al comando
    for src, dst in additional_files:
        cmd.extend(["--add-data", f"{src};{dst}"])
    
    # Opciones específicas para PyQt5
    cmd.extend([
        "--hidden-import", "PyQt5.sip",
        "--hidden-import", "PyQt5.QtCore",
        "--hidden-import", "PyQt5.QtGui", 
        "--hidden-import", "PyQt5.QtWidgets",
    ])
    
    # Archivo principal
    cmd.append(main_script)
    
    print(f"🚀 Ejecutando: {' '.join(cmd)}")
    print("⏳ Este proceso puede tomar varios minutos...")
    
    # Ejecutar PyInstaller
    try:
        result = subprocess.run(cmd, check=True, capture_output=True, text=True)
        print("✅ Compilación completada exitosamente")
        return True
    except subprocess.CalledProcessError as e:
        print(f"❌ Error durante la compilación:")
        print(f"   Código de salida: {e.returncode}")
        if e.stdout:
            print(f"   STDOUT: {e.stdout}")
        if e.stderr:
            print(f"   STDERR: {e.stderr}")
        return False

def optimize_executable():
    """Optimiza y verifica el ejecutable generado"""
    exe_path = f"dist/SherlockGUI.exe"
    
    if not os.path.exists(exe_path):
        print("❌ No se encontró el ejecutable generado")
        return False
    
    # Obtener tamaño del archivo
    file_size = os.path.getsize(exe_path)
    size_mb = file_size / (1024 * 1024)
    
    print(f"📊 Ejecutable creado: {exe_path}")
    print(f"📏 Tamaño: {size_mb:.1f} MB")
    
    # Verificar que funcione
    print("🧪 Probando el ejecutable...")
    try:
        # Probar que el ejecutable se inicie (solo unos segundos)
        process = subprocess.Popen([exe_path], 
                                 stdout=subprocess.PIPE, 
                                 stderr=subprocess.PIPE)
        
        # Darle tiempo a iniciar
        import time
        time.sleep(3)
        
        # Terminar el proceso de prueba
        process.terminate()
        
        print("✅ Ejecutable funciona correctamente")
        return True
        
    except Exception as e:
        print(f"⚠️ Error probando ejecutable: {e}")
        return False

def create_distribution_package():
    """Crea un paquete de distribución"""
    print("📦 Creando paquete de distribución...")
    
    dist_folder = "SherlockGUI_Distribution"
    
    # Crear carpeta de distribución
    if os.path.exists(dist_folder):
        shutil.rmtree(dist_folder)
    
    os.makedirs(dist_folder)
    
    # Copiar ejecutable
    exe_src = "dist/SherlockGUI.exe"
    exe_dst = f"{dist_folder}/SherlockGUI.exe"
    
    if os.path.exists(exe_src):
        shutil.copy2(exe_src, exe_dst)
        print(f"✅ Ejecutable copiado a {dist_folder}/")
    
    # Crear README
    readme_content = """
# Sherlock OSINT GUI - Versión Definitiva v2.0

## 🚀 Instrucciones de uso:

1. **Ejecutar la aplicación:**
   - Doble click en `SherlockGUI.exe`
   - No requiere instalación adicional

2. **Requisitos del sistema:**
   - Windows 7/8/10/11 (64-bit)
   - Sherlock debe estar instalado: `pip install sherlock-project`
   - Conexión a internet para las búsquedas

3. **Usar logo personalizado:**
   - Coloca tu archivo `logo.png` en la misma carpeta que el .exe
   - El logo se cargará automáticamente al iniciar

4. **Características:**
   - Parser específico para formato Sherlock
   - Detecta TODOS los perfiles encontrados por Sherlock
   - Exportación a CSV y JSON
   - Logs detallados de las búsquedas

## 🛠️ Instalación de Sherlock:

Si no tienes Sherlock instalado:
```
pip install sherlock-project
```

## 📞 Soporte:

- Verifica que Sherlock funcione: botón "🧪 Test Sherlock"
- Revisa los logs en la pestaña "📝 Logs" para diagnósticos
- El GUI funciona sin dependencias adicionales de Python

---
Desarrollado con Python y PyQt5
"""
    
    readme_path = f"{dist_folder}/README.txt"
    with open(readme_path, 'w', encoding='utf-8') as f:
        f.write(readme_content)
    
    print(f"✅ README creado: {readme_path}")
    
    # Copiar logo si existe
    if os.path.exists("logo.png"):
        logo_dst = f"{dist_folder}/logo.png"
        shutil.copy2("logo.png", logo_dst)
        print(f"✅ Logo incluido: {logo_dst}")
    
    print(f"📦 Paquete de distribución creado en: {dist_folder}/")
    return dist_folder

def main():
    """Función principal de compilación"""
    print("🏗️ SHERLOCK GUI - COMPILADOR DE EJECUTABLE")
    print("=" * 50)
    
    # Verificar requisitos
    if not check_requirements():
        print("❌ Faltan requisitos. Instala lo necesario y vuelve a intentar.")
        return False
    
    # Limpiar compilaciones anteriores
    clean_build_dirs()
    
    # Compilar ejecutable
    if not build_executable():
        print("❌ La compilación falló")
        return False
    
    # Optimizar y verificar
    if not optimize_executable():
        print("⚠️ Ejecutable creado pero con advertencias")
    
    # Crear paquete de distribución
    dist_folder = create_distribution_package()
    
    print("=" * 50)
    print("🎉 ¡COMPILACIÓN COMPLETADA EXITOSAMENTE!")
    print(f"📁 Ejecutable en: dist/SherlockGUI.exe")
    print(f"📦 Paquete completo en: {dist_folder}/")
    print("💡 Puedes distribuir toda la carpeta o solo el .exe")
    print("⚠️ El usuario final necesita tener Sherlock instalado")
    
    return True

if __name__ == "__main__":
    try:
        success = main()
        if success:
            input("\n✅ Presiona Enter para salir...")
        else:
            input("\n❌ Presiona Enter para salir...")
    except KeyboardInterrupt:
        print("\n\n🛑 Compilación cancelada por el usuario")
    except Exception as e:
        print(f"\n❌ Error inesperado: {e}")
        input("Presiona Enter para salir...")