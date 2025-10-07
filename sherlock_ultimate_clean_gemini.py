#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Sherlock OSINT Tool - VERSIÓN DEFINITIVA (CON LOGO)
Parser específico que reconoce exactamente el formato de salida de Sherlock
"""

import sys
import json
import subprocess
import tempfile
import os
import re
from datetime import datetime

# Verificar e importar PyQt5
try:
    from PyQt5.QtWidgets import (QApplication, QMainWindow, QWidget, QVBoxLayout, 
                                QHBoxLayout, QLabel, QLineEdit, QPushButton, 
                                QTableWidget, QTableWidgetItem, QProgressBar, 
                                QTextEdit, QTabWidget, QCheckBox, QGroupBox,
                                QGridLayout, QHeaderView, QMessageBox, QFileDialog,
                                QStatusBar, QSplitter, QListWidget, QListWidgetItem, 
                                QSpinBox, QComboBox)
    from PyQt5.QtCore import QThread, pyqtSignal, Qt, QTimer
    from PyQt5.QtGui import QFont, QPixmap
    
    print(" PyQt5 importado correctamente")
    
except ImportError as e:
    print(f" Error importando PyQt5: {e}")
    print(" Instálalo con: pip install PyQt5")
    sys.exit(1)


class UltimateSherlockWorker(QThread):
    """Worker con parser ESPECÍFICO para el formato de Sherlock"""
    
    progress_updated = pyqtSignal(int)
    result_found = pyqtSignal(str, str, str)  # username, site, url
    search_finished = pyqtSignal()
    log_message = pyqtSignal(str)
    
    def __init__(self, username, selected_sites=None, timeout=30):
        super().__init__()
        self.username = username
        self.selected_sites = selected_sites or []
        self.timeout = timeout
        self.is_running = False
        self.should_stop = False
        
    def run(self):
        """Ejecuta búsqueda con parser específico de Sherlock"""
        self.is_running = True
        self.should_stop = False
        
        self.log_message.emit(f" Búsqueda DEFINITIVA iniciada para: {self.username}")
        self.log_message.emit(f"⏱️ Timeout: {self.timeout} segundos")
        
        try:
            success = self.method_stdout_parser()
            
            if success:
                self.log_message.emit(" Búsqueda completada exitosamente")
            else:
                self.log_message.emit("️ Búsqueda completada sin resultados")
                
        except Exception as e:
            self.log_message.emit(f" Error general: {str(e)}")
        
        self.search_finished.emit()
        self.is_running = False
    
    def method_stdout_parser(self):
        """Captura stdout con parser específico de Sherlock"""
        try:
            self.log_message.emit(" Iniciando captura con parser específico para Sherlock")
            
            # Construir comando
            #cmd = ["sherlock", self.username, "--timeout", str(self.timeout), "--no-color"]
            cmd = [sys.executable, '-m', 'sherlock', self.username, "--timeout", str(self.timeout), "--no-color"]
            # Agregar sitios seleccionados
            if self.selected_sites:
                limited_sites = self.selected_sites[:20]  # Limitar para no saturar
                for site in limited_sites:
                    cmd.extend(["--site", site])
                self.log_message.emit(f" Limitado a {len(limited_sites)} sitios específicos")
                if len(limited_sites) <= 5:
                    self.log_message.emit(f"   Sitios: {', '.join(limited_sites)}")
            else:
                self.log_message.emit(" Buscando en TODOS los sitios disponibles (~400)")
            
            self.log_message.emit(f" Ejecutando comando Sherlock...")
            
            # Ejecutar proceso
            process = subprocess.Popen(
                cmd, 
                stdout=subprocess.PIPE, 
                stderr=subprocess.PIPE,
                universal_newlines=True,
                bufsize=1
            )
            
            found_count = 0
            lines_processed = 0
            
            self.log_message.emit(" Capturando salida en tiempo real...")
            
            # Leer stdout línea por línea
            while True:
                if self.should_stop:
                    process.terminate()
                    self.log_message.emit(" Proceso terminado por usuario")
                    break
                
                # Leer línea
                output = process.stdout.readline()
                
                # Si no hay más salida y el proceso terminó
                if output == '' and process.poll() is not None:
                    break
                
                if output:
                    line = output.strip()
                    lines_processed += 1
                    
                    # Mostrar línea en logs (filtrar líneas vacías)
                    if line:
                        # Mostrar líneas importantes
                        if any(keyword in line for keyword in ["[+]", "[*]", "Checking", "Found", "Update available"]):
                            self.log_message.emit(f" {line}")
                        
                        # Parser específico para formato Sherlock
                        if self.parse_sherlock_output_line(line):
                            found_count += 1
                            self.log_message.emit(f" RESULTADO #{found_count} DETECTADO")
                        
                        # Actualizar progreso cada 10 líneas
                        if lines_processed % 10 == 0:
                            # Progreso estimado basado en líneas procesadas
                            estimated_progress = min(int(lines_processed / 50), 90)
                            self.progress_updated.emit(estimated_progress)
            
            # Obtener código de salida
            return_code = process.wait()
            self.log_message.emit(f" Proceso terminado con código: {return_code}")
            
            # Leer stderr para errores
            stderr_output = process.stderr.read()
            if stderr_output.strip():
                self.log_message.emit(f"️ STDERR: {stderr_output[:300]}...")
            
            self.log_message.emit(f" RESUMEN: {found_count} perfiles detectados de {lines_processed} líneas procesadas")
            self.progress_updated.emit(100)
            
            return found_count > 0
            
        except FileNotFoundError:
            self.log_message.emit(" ERROR: Comando 'sherlock' no encontrado")
            self.log_message.emit(" Asegúrate de que Sherlock esté instalado: pip install sherlock-project")
            return False
        except Exception as e:
            self.log_message.emit(f" Error ejecutando Sherlock: {str(e)}")
            return False
    
    def parse_sherlock_output_line(self, line):
        """Parser ESPECÍFICO para el formato exacto de Sherlock"""
        try:
           
            
            sherlock_pattern = r'^\[([+\*\-])\]\s*([^:]+?):\s*(https?://[^\s]+)'
            
            match = re.match(sherlock_pattern, line)
            if match:
                status_symbol = match.group(1)  # +, *, -
                site_name = match.group(2).strip()
                url = match.group(3).strip()
                
                # Solo procesar resultados positivos [+]
                if status_symbol == '+':
                    self.result_found.emit(self.username, site_name, url)
                    self.log_message.emit(f" PARSEADO: {site_name} -> {url[:50]}...")
                    return True
                else:
                    # Log de otros estados para diagnóstico
                    self.log_message.emit(f" Estado {status_symbol}: {site_name}")
            
            return False
            
        except Exception as e:
            self.log_message.emit(f"️ Error parseando línea: {str(e)}")
            return False
    
    def stop(self):
        """Detiene búsqueda"""
        self.should_stop = True


class UltimateSherlockGUI(QMainWindow):
    """GUI definitivo con logo personalizado"""
    
    def __init__(self):
        super().__init__()
        self.worker = None
        self.results = []
        self.init_ui()
        
    def init_ui(self):
        """Inicializa interfaz con logo y header profesional"""
        self.setWindowTitle("Sherlock OSINT - Rafo GUI v2.0")
        self.setGeometry(100, 100, 1200, 800)
        
        central_widget = QWidget()
        self.setCentralWidget(central_widget)
        main_layout = QVBoxLayout(central_widget)
        
        # Logo y encabezado
        header_layout = QHBoxLayout()
        
        # Cargar logo
        logo_label = QLabel()
        try:
            # Intentar cargar logo.png desde la raíz del proyecto
            logo_path = "logo.png"
            if os.path.exists(logo_path):
                pixmap = QPixmap(logo_path)
                if not pixmap.isNull():
                    # Para logos horizontales, mantener proporción y ajustar altura
                    original_width = pixmap.width()
                    original_height = pixmap.height()
                    
                    # Altura objetivo para el header
                    target_height = 60
                    # Calcular ancho manteniendo proporción
                    aspect_ratio = original_width / original_height
                    target_width = int(target_height * aspect_ratio)
                    
                    # Redimensionar manteniendo proporción exacta
                    scaled_pixmap = pixmap.scaled(target_width, target_height, Qt.KeepAspectRatio, Qt.SmoothTransformation)
                    logo_label.setPixmap(scaled_pixmap)
                    
                    # Ajustar tamaño del label al logo
                    logo_label.setFixedSize(target_width, target_height)
                    # Note: add_log se llamará después de crear el widget de logs
                else:
                    logo_label.setText("️")  # Emoji como fallback
                    logo_label.setStyleSheet("font-size: 48px;")
                    logo_label.setFixedSize(80, 60)
            else:
                # Si no existe logo.png, usar emoji
                logo_label.setText("️")
                logo_label.setStyleSheet("font-size: 48px;")
                logo_label.setFixedSize(80, 60)
                
        except Exception as e:
            # Fallback en caso de error
            logo_label.setText("️")
            logo_label.setStyleSheet("font-size: 48px;")
            logo_label.setFixedSize(80, 60)
        
        logo_label.setAlignment(Qt.AlignCenter)
        
        # Texto del título (ajustado para logo horizontal)
        title_layout = QVBoxLayout()
        title_label = QLabel("️ SHERLOCK OSINT")
        title_label.setStyleSheet("""
            font-size: 28px; 
            font-weight: bold; 
            color: #2c3e50; 
            margin: 0px;
            margin-left: 15px;
        """)
        title_label.setAlignment(Qt.AlignLeft | Qt.AlignVCenter)
        
        subtitle_label = QLabel("Versión v1.1 - Para ECOH-SACFI By Rafo")
        subtitle_label.setStyleSheet("""
            font-size: 13px; 
            color: #7f8c8d; 
            font-style: italic;
            margin: 0px;
            margin-left: 15px;
        """)
        subtitle_label.setAlignment(Qt.AlignLeft | Qt.AlignVCenter)
        
        title_layout.addWidget(title_label)
        title_layout.addWidget(subtitle_label)
        title_layout.setSpacing(3)
        
        # Agregar logo y título al header
        header_layout.addWidget(logo_label)
        header_layout.addLayout(title_layout)
        header_layout.addStretch()  # Empujar contenido a la izquierda
        
        # Información adicional en el header (ajustada)
        info_layout = QVBoxLayout()
        info_layout.setAlignment(Qt.AlignRight | Qt.AlignVCenter)
        
        status_info = QLabel(" Detecta TODOS los perfiles")
        status_info.setStyleSheet("font-size: 12px; color: #27ae60; font-weight: bold;")
        
        parser_info = QLabel(" Parser: [+] Sitio: URL")
        parser_info.setStyleSheet("font-size: 11px; color: #666;")
        
        info_layout.addWidget(status_info)
        info_layout.addWidget(parser_info)
        header_layout.addLayout(info_layout)
        
        # Separador
        separator = QLabel()
        separator.setFixedHeight(2)
        separator.setStyleSheet("background-color: #bdc3c7; margin: 10px 0px;")
        
        # Agregar header al layout principal
        main_layout.addLayout(header_layout)
        main_layout.addWidget(separator)
        
        # Panel de configuración
        config_group = QGroupBox("️ Configuración")
        config_layout = QGridLayout(config_group)
        
        # Username
        config_layout.addWidget(QLabel(" Usuario:"), 0, 0)
        self.username_input = QLineEdit()
        self.username_input.setPlaceholderText("Ejemplo: elpepe, johnsmith, etc.")
        self.username_input.returnPressed.connect(self.start_search)
        config_layout.addWidget(self.username_input, 0, 1)
        
        # Timeout
        config_layout.addWidget(QLabel("⏱️ Timeout:"), 0, 2)
        self.timeout_input = QSpinBox()
        self.timeout_input.setRange(10, 120)
        self.timeout_input.setValue(30)
        self.timeout_input.setSuffix(" seg")
        config_layout.addWidget(self.timeout_input, 0, 3)
        
        # Botones principales
        buttons_layout = QHBoxLayout()
        
        self.start_button = QPushButton(" INICIAR BÚSQUEDA")
        self.start_button.clicked.connect(self.start_search)
        self.start_button.setStyleSheet("""
            QPushButton { 
                background-color: #4CAF50; 
                color: white; 
                padding: 12px 20px; 
                font-weight: bold; 
                font-size: 14px;
                border-radius: 6px;
                border: none;
            }
            QPushButton:hover { background-color: #45a049; }
        """)
        
        self.stop_button = QPushButton(" DETENER")
        self.stop_button.clicked.connect(self.stop_search)
        self.stop_button.setEnabled(False)
        self.stop_button.setStyleSheet("""
            QPushButton { 
                background-color: #f44336; 
                color: white; 
                padding: 12px 20px; 
                font-weight: bold; 
                font-size: 14px;
                border-radius: 6px;
                border: none;
            }
            QPushButton:hover { background-color: #da190b; }
        """)
        
        test_button = QPushButton(" Test Sherlock")
        test_button.clicked.connect(self.test_sherlock)
        test_button.setToolTip("Verifica que Sherlock funcione")
        
        buttons_layout.addWidget(self.start_button)
        buttons_layout.addWidget(self.stop_button)
        buttons_layout.addWidget(test_button)
        buttons_layout.addStretch()
        
        config_layout.addLayout(buttons_layout, 1, 0, 1, 4)
        main_layout.addWidget(config_group)
        
        # Progreso
        progress_layout = QHBoxLayout()
        progress_layout.addWidget(QLabel(" Progreso:"))
        
        self.progress_bar = QProgressBar()
        self.progress_bar.setStyleSheet("""
            QProgressBar {
                border: 2px solid #ddd;
                border-radius: 5px;
                text-align: center;
                font-weight: bold;
            }
            QProgressBar::chunk {
                background-color: #4CAF50;
                width: 10px;
            }
        """)
        progress_layout.addWidget(self.progress_bar, 1)
        
        self.progress_label = QLabel(" Esperando...")
        progress_layout.addWidget(self.progress_label)
        
        main_layout.addLayout(progress_layout)
        
        # Splitter principal
        splitter = QSplitter(Qt.Horizontal)
        
        # Panel izquierdo - Sitios
        sites_group = QGroupBox(" Sitios a Verificar")
        sites_layout = QVBoxLayout(sites_group)
        
        # Info
        info_label = QLabel(" Selecciona sitios específicos o deja vacío para TODOS (~400)")
        info_label.setStyleSheet("color: #666; font-style: italic;")
        sites_layout.addWidget(info_label)
        
        # Botones de selección
        sites_buttons = QHBoxLayout()
        
        select_all_btn = QPushButton(" Todos")
        select_all_btn.clicked.connect(self.select_all_sites)
        
        select_none_btn = QPushButton(" Ninguno")
        select_none_btn.clicked.connect(self.select_no_sites)
        
        select_popular_btn = QPushButton(" Populares")
        select_popular_btn.clicked.connect(self.select_popular_sites)
        
        sites_buttons.addWidget(select_all_btn)
        sites_buttons.addWidget(select_none_btn)
        sites_buttons.addWidget(select_popular_btn)
        sites_layout.addLayout(sites_buttons)
        
        # Lista de sitios
        self.sites_list = QListWidget()
        self.sites_list.setMaximumHeight(200)
        
        # Sitios populares
        popular_sites = [
            "GitHub", "Reddit", "Twitter", "Instagram", "Facebook", 
            "LinkedIn", "YouTube", "Discord", "TikTok", "Snapchat",
            "SoundCloud", "Spotify", "Twitch", "Steam", "DeviantART",
            "Behance", "BitBucket", "Docker Hub", "Pastebin"
        ]
        
        for site in popular_sites:
            item = QListWidgetItem(site)
            item.setFlags(item.flags() | Qt.ItemIsUserCheckable)
            # Solo algunos seleccionados por defecto
            if site in ["GitHub", "Reddit", "Twitter", "Instagram", "Facebook"]:
                item.setCheckState(Qt.Checked)
            else:
                item.setCheckState(Qt.Unchecked)
            self.sites_list.addItem(item)
        
        sites_layout.addWidget(self.sites_list)
        
        # Contador
        self.sites_count_label = QLabel(" Sitios seleccionados: 5")
        sites_layout.addWidget(self.sites_count_label)
        
        # Conectar cambios
        self.sites_list.itemChanged.connect(self.update_sites_count)
        
        splitter.addWidget(sites_group)
        
        # Panel derecho - Tabs
        tabs = QTabWidget()
        
        # Tab Resultados
        results_tab = QWidget()
        results_layout = QVBoxLayout(results_tab)
        
        # Info de resultados
        self.results_count_label = QLabel(" Resultados encontrados: 0")
        self.results_count_label.setFont(QFont("", 11, QFont.Bold))
        results_layout.addWidget(self.results_count_label)
        
        # Tabla
        self.results_table = QTableWidget()
        self.results_table.setColumnCount(3)
        self.results_table.setHorizontalHeaderLabels(["Usuario", "Sitio", "URL"])
        
        header = self.results_table.horizontalHeader()
        header.setSectionResizeMode(0, QHeaderView.ResizeToContents)
        header.setSectionResizeMode(1, QHeaderView.ResizeToContents) 
        header.setSectionResizeMode(2, QHeaderView.Stretch)
        
        self.results_table.setAlternatingRowColors(True)
        results_layout.addWidget(self.results_table)
        
        # Botones exportar
        export_layout = QHBoxLayout()
        
        export_csv_btn = QPushButton(" CSV")
        export_csv_btn.clicked.connect(self.export_csv)
        
        export_json_btn = QPushButton(" JSON")  
        export_json_btn.clicked.connect(self.export_json)
        
        copy_urls_btn = QPushButton(" Copiar URLs")
        copy_urls_btn.clicked.connect(self.copy_urls)
        
        export_layout.addWidget(export_csv_btn)
        export_layout.addWidget(export_json_btn)
        export_layout.addWidget(copy_urls_btn)
        export_layout.addStretch()
        
        results_layout.addLayout(export_layout)
        tabs.addTab(results_tab, " Resultados")
        
        # Tab Logs
        logs_tab = QWidget()
        logs_layout = QVBoxLayout(logs_tab)
        
        # Botones logs
        logs_buttons = QHBoxLayout()
        
        save_logs_btn = QPushButton(" Guardar")
        save_logs_btn.clicked.connect(self.save_logs)
        
        clear_logs_btn = QPushButton("️ Limpiar")
        clear_logs_btn.clicked.connect(self.clear_logs)
        
        logs_buttons.addWidget(QLabel(" Logs detallados:"))
        logs_buttons.addStretch()
        logs_buttons.addWidget(save_logs_btn)
        logs_buttons.addWidget(clear_logs_btn)
        
        logs_layout.addLayout(logs_buttons)
        
        # Área de logs
        self.logs_text = QTextEdit()
        self.logs_text.setReadOnly(True)
        self.logs_text.setStyleSheet("""
            QTextEdit {
                background-color: #1a1a1a;
                color: #ffffff;
                font-family: 'Consolas', 'Courier New', monospace;
                font-size: 9px;
                border: 1px solid #333;
            }
        """)
        logs_layout.addWidget(self.logs_text)
        
        tabs.addTab(logs_tab, " Logs")
        
        splitter.addWidget(tabs)
        splitter.setSizes([280, 920])
        main_layout.addWidget(splitter)
        
        # Status bar
        self.status_bar = QStatusBar()
        self.setStatusBar(self.status_bar)
        self.status_bar.showMessage(" Sherlock GUI DEFINITIVO - Listo")
        
        # Log inicial (después de crear el widget de logs)
        self.add_log(" Sherlock GUI DEFINITIVO v2.0 iniciado correctamente")
        self.add_log(" Parser específico para formato Sherlock: [+] Sitio: URL")
        self.add_log(" Debería detectar TODOS los perfiles que encuentra Sherlock")
        
        # Verificar logo después de crear logs
        self.check_logo_status()
        
        # Auto-verificar Sherlock después de 1 segundo (sin errores)
        try:
            QTimer.singleShot(1000, self.auto_check_sherlock)
        except Exception as e:
            self.add_log(f"️ No se pudo iniciar auto-verificación: {e}")
    
    def check_logo_status(self):
        """Verifica el estado del logo y registra información"""
        try:
            logo_path = "logo.png"
            if os.path.exists(logo_path):
                pixmap = QPixmap(logo_path)
                if not pixmap.isNull():
                    width, height = pixmap.width(), pixmap.height()
                    aspect_ratio = width / height
                    self.add_log(f"️ Logo cargado: {width}x{height} (proporción {aspect_ratio:.2f}:1)")
                    self.add_log(" Manteniendo proporción original del logo")
                else:
                    self.add_log("️ Archivo logo.png existe pero no es válido, usando emoji")
            else:
                self.add_log(" No se encontró logo.png, usando emoji como logo")
        except Exception as e:
            self.add_log(f"️ Error verificando logo: {e}")
            
    def auto_check_sherlock(self):
        """Verifica Sherlock automáticamente"""
        try:
            result = subprocess.run(
                #["sherlock", "--version"], 
                [sys.executable, '-m', 'sherlock', "--version"], # <--- CORRECCIÓN CLAVE
                capture_output=True, text=True, timeout=5
            )
            
            if result.returncode == 0:
                version = result.stdout.strip()
                self.add_log(f" {version}")
                self.status_bar.showMessage(f" {version} - Listo para búsqueda")
            else:
                self.add_log("️ Sherlock instalado pero no responde correctamente")
                self.status_bar.showMessage("️ Sherlock con problemas")
                
        except FileNotFoundError:
            self.add_log(" Sherlock NO detectado")
            self.add_log(" Instala con: pip install sherlock-project")
            self.status_bar.showMessage(" Sherlock no encontrado")
        except Exception as e:
            self.add_log(f"️ Error verificando Sherlock: {e}")
    
    def get_selected_sites(self):
        """Obtiene sitios seleccionados"""
        selected = []
        for i in range(self.sites_list.count()):
            item = self.sites_list.item(i)
            if item.checkState() == Qt.Checked:
                selected.append(item.text())
        return selected
    
    def update_sites_count(self):
        """Actualiza contador de sitios"""
        count = len(self.get_selected_sites())
        self.sites_count_label.setText(f" Sitios seleccionados: {count}")
    
    def select_all_sites(self):
        """Selecciona todos"""
        for i in range(self.sites_list.count()):
            self.sites_list.item(i).setCheckState(Qt.Checked)
    
    def select_no_sites(self):
        """Deselecciona todos"""
        for i in range(self.sites_list.count()):
            self.sites_list.item(i).setCheckState(Qt.Unchecked)
    
    def select_popular_sites(self):
        """Selecciona solo populares"""
        popular = ["GitHub", "Reddit", "Twitter", "Instagram", "Facebook", "LinkedIn"]
        
        for i in range(self.sites_list.count()):
            item = self.sites_list.item(i)
            if item.text() in popular:
                item.setCheckState(Qt.Checked)
            else:
                item.setCheckState(Qt.Unchecked)
    
    def test_sherlock(self):
        """Test rápido de Sherlock"""
        try:
            self.add_log(" Probando Sherlock con usuario de prueba...")
            
            # Test rápido solo con GitHub
            result = subprocess.run(
                #["sherlock", "test", "--site", "GitHub", "--timeout", "10"], 
                [sys.executable, '-m', 'sherlock', "test", "--site", "GitHub", "--timeout", "10"], # <--- CORRECCIÓN CLAVE

                capture_output=True, text=True, timeout=15
            )
            
            self.add_log(f" Código: {result.returncode}")
            
            if result.stdout:
                # Mostrar algunas líneas de salida
                lines = result.stdout.split('\n')[:8]
                for line in lines:
                    if line.strip():
                        self.add_log(f" {line.strip()}")
            
            if result.returncode == 0:
                QMessageBox.information(self, " Test OK", "Sherlock funciona correctamente")
            else:
                QMessageBox.warning(self, "️ Test", "Sherlock ejecutó pero puede haber problemas")
                
        except FileNotFoundError:
            QMessageBox.critical(self, " Error", "Sherlock no está instalado")
            self.add_log(" Sherlock no encontrado para test")
        except Exception as e:
            QMessageBox.critical(self, " Error", f"Error en test: {str(e)}")
            self.add_log(f" Error probando Sherlock: {e}")
    
    def start_search(self):
        """Inicia búsqueda"""
        username = self.username_input.text().strip()
        if not username:
            QMessageBox.warning(self, "Error", "Ingresa un nombre de usuario")
            return
        
        selected_sites = self.get_selected_sites()
        timeout = self.timeout_input.value()
        
        # Limpiar
        self.clear_results()
        self.clear_logs()
        
        # UI
        self.start_button.setEnabled(False)
        self.stop_button.setEnabled(True)
        self.progress_bar.setValue(0)
        self.progress_label.setText(" Iniciando...")
        self.status_bar.showMessage(" Búsqueda en progreso...")
        
        # Log inicial
        self.add_log("=" * 60)
        self.add_log(" BÚSQUEDA DEFINITIVA INICIADA")
        self.add_log(f" Usuario: {username}")
        self.add_log(f"⏱️ Timeout: {timeout} segundos")
        self.add_log(f" Sitios: {len(selected_sites) if selected_sites else 'TODOS (~400)'}")
        if selected_sites and len(selected_sites) <= 10:
            self.add_log(f"   Lista: {', '.join(selected_sites)}")
        self.add_log("=" * 60)
        
        # Worker
        self.worker = UltimateSherlockWorker(username, selected_sites, timeout)
        self.worker.progress_updated.connect(self.update_progress)
        self.worker.result_found.connect(self.add_result)
        self.worker.search_finished.connect(self.search_completed)
        self.worker.log_message.connect(self.add_log)
        self.worker.start()
    
    def stop_search(self):
        """Detiene búsqueda"""
        if self.worker:
            self.worker.stop()
            self.add_log(" Solicitud de detener enviada...")
    
    def update_progress(self, value):
        """Actualiza progreso"""
        self.progress_bar.setValue(value)
        self.progress_label.setText(f" {value}%")
    
    def add_result(self, username, site, url):
        """Agrega resultado"""
        row = self.results_table.rowCount()
        self.results_table.insertRow(row)
        
        self.results_table.setItem(row, 0, QTableWidgetItem(username))
        self.results_table.setItem(row, 1, QTableWidgetItem(site))
        self.results_table.setItem(row, 2, QTableWidgetItem(url))
        
        # Guardar
        self.results.append({
            "username": username, 
            "site": site, 
            "url": url,
            "timestamp": datetime.now().isoformat()
        })
        
        # Actualizar contadores
        total = len(self.results)
        self.results_count_label.setText(f" Resultados encontrados: {total}")
        self.status_bar.showMessage(f" Búsqueda en progreso... {total} encontrados")
    
    def add_log(self, message):
        """Agrega log"""
        timestamp = datetime.now().strftime("%H:%M:%S")
        formatted = f"[{timestamp}] {message}"
        
        # Verificar que el widget de logs exista antes de usarlo
        if hasattr(self, 'logs_text') and self.logs_text:
            self.logs_text.append(formatted)
            
            # Auto-scroll
            cursor = self.logs_text.textCursor()
            cursor.movePosition(cursor.End)
            self.logs_text.setTextCursor(cursor)
        else:
            # Si no existe el widget, imprimir en consola como fallback
            print(formatted)
    
    def search_completed(self):
        """Completa búsqueda"""
        self.start_button.setEnabled(True)
        self.stop_button.setEnabled(False)
        self.progress_bar.setValue(100)
        self.progress_label.setText(" Completado")
        
        total = len(self.results)
        self.status_bar.showMessage(f" Búsqueda completada - {total} perfiles")
        
        # Log final
        self.add_log("=" * 60)
        self.add_log(" BÚSQUEDA COMPLETADA")
        self.add_log(f" Total encontrados: {total}")
        self.add_log("=" * 60)
        
        # Mensaje
        if total > 0:
            QMessageBox.information(self, " ¡Completada!", 
                                  f"¡Se encontraron {total} perfiles!\n\n"
                                  f"Revisa la pestaña 'Resultados'.")
        else:
            QMessageBox.information(self, "Completada", 
                                  "No se encontraron perfiles.\n\n"
                                  "Revisa los logs para detalles.")
    
    def clear_results(self):
        """Limpia resultados"""
        self.results_table.setRowCount(0)
        self.results = []
        self.results_count_label.setText(" Resultados encontrados: 0")
    
    def clear_logs(self):
        """Limpia logs"""
        self.logs_text.clear()
        self.add_log("️ Logs limpiados - Nueva búsqueda")
    
    def copy_urls(self):
        """Copia URLs al portapapeles"""
        if not self.results:
            QMessageBox.warning(self, "Error", "No hay URLs para copiar")
            return
        
        urls = [result["url"] for result in self.results]
        urls_text = "\n".join(urls)
        
        try:
            clipboard = QApplication.clipboard()
            clipboard.setText(urls_text)
            
            QMessageBox.information(self, " Copiado", 
                                  f"Se copiaron {len(urls)} URLs al portapapeles")
            self.add_log(f" {len(urls)} URLs copiadas")
            
        except Exception as e:
            QMessageBox.critical(self, "Error", f"Error copiando: {e}")
    
    def export_csv(self):
        """Exporta a CSV"""
        if not self.results:
            QMessageBox.warning(self, "Error", "No hay resultados para exportar")
            return
        
        filename, _ = QFileDialog.getSaveFileName(
            self, "Exportar CSV", 
            f"sherlock_ultimate_{datetime.now().strftime('%Y%m%d_%H%M%S')}.csv", 
            "CSV files (*.csv)"
        )
        
        if filename:
            try:
                with open(filename, 'w', newline='', encoding='utf-8') as f:
                    f.write("Usuario,Sitio,URL,Timestamp\n")
                    for result in self.results:
                        f.write(f"{result['username']},{result['site']},{result['url']},{result.get('timestamp', '')}\n")
                
                QMessageBox.information(self, " Guardado", f"CSV guardado:\n{filename}")
                self.add_log(f" CSV exportado: {filename}")
                
            except Exception as e:
                QMessageBox.critical(self, "Error", f"Error exportando: {e}")
    
    def export_json(self):
        """Exporta a JSON"""
        if not self.results:
            QMessageBox.warning(self, "Error", "No hay resultados")
            return
        
        filename, _ = QFileDialog.getSaveFileName(
            self, "Exportar JSON", 
            f"sherlock_ultimate_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json", 
            "JSON files (*.json)"
        )
        
        if filename:
            try:
                export_data = {
                    "search_info": {
                        "timestamp": datetime.now().isoformat(),
                        "total_results": len(self.results),
                        "tool": "Sherlock Ultimate GUI v2.0"
                    },
                    "results": self.results
                }
                
                with open(filename, 'w', encoding='utf-8') as f:
                    json.dump(export_data, f, indent=2, ensure_ascii=False)
                
                QMessageBox.information(self, " Guardado", f"JSON guardado:\n{filename}")
                self.add_log(f" JSON exportado: {filename}")
                
            except Exception as e:
                QMessageBox.critical(self, "Error", f"Error exportando: {e}")
    
    def save_logs(self):
        """Guarda logs"""
        filename, _ = QFileDialog.getSaveFileName(
            self, "Guardar Logs", 
            f"sherlock_logs_{datetime.now().strftime('%Y%m%d_%H%M%S')}.txt", 
            "Text files (*.txt)"
        )
        
        if filename:
            try:
                with open(filename, 'w', encoding='utf-8') as f:
                    f.write("SHERLOCK ULTIMATE GUI - LOGS\n")
                    f.write("=" * 50 + "\n\n")
                    f.write(self.logs_text.toPlainText())
                
                QMessageBox.information(self, " Guardado", f"Logs guardados:\n{filename}")
                
            except Exception as e:
                QMessageBox.critical(self, "Error", f"Error guardando: {e}")


def main():
    """Función principal"""
    
    print(" Iniciando Sherlock Ultimate GUI v2.0...")
    
    # Crear aplicación
    app = QApplication(sys.argv)
    app.setApplicationName("Sherlock Ultimate GUI")
    app.setApplicationVersion("2.0")
    
    # Estilo básico
    app.setStyleSheet("""
        QMainWindow {
            background-color: #f8f9fa;
        }
        QGroupBox {
            font-weight: bold;
            font-size: 12px;
            border: 2px solid #dee2e6;
            border-radius: 8px;
            margin-top: 12px;
            padding-top: 10px;
            background-color: white;
        }
        QGroupBox::title {
            subcontrol-origin: margin;
            left: 15px;
            padding: 0 10px 0 10px;
            color: #495057;
        }
        QPushButton {
            padding: 6px 12px;
            border-radius: 4px;
            border: 1px solid #dee2e6;
            background-color: #ffffff;
            font-weight: 500;
        }
        QPushButton:hover {
            background-color: #e9ecef;
            border-color: #adb5bd;
        }
        QLineEdit, QSpinBox {
            padding: 6px 10px;
            border: 1px solid #ced4da;
            border-radius: 4px;
            background-color: white;
        }
        QTableWidget {
            border: 1px solid #dee2e6;
            border-radius: 4px;
            background-color: white;
        }
        QHeaderView::section {
            background-color: #495057;
            color: white;
            padding: 8px;
            border: none;
            font-weight: bold;
        }
    """)
    
    # Crear ventana
    try:
        window = UltimateSherlockGUI()
        window.show()
        
        print(" GUI iniciado correctamente")
        print("️ Logo: Coloca 'logo.png' en la raíz para logo personalizado")
        print(" Parser específico para formato Sherlock activado")
        print(" Listo para detectar TODOS los perfiles")
        
    except Exception as e:
        print(f" Error iniciando GUI: {e}")
        return
    
    # Ejecutar
    sys.exit(app.exec_())


if __name__ == "__main__":
    main()