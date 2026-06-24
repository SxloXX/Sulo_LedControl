# 💡 ESP32 LED Control über MQTT Webseite

Ein modernes Web-Interface zur Fernsteuerung einer LED auf einem ESP32-Mikrocontroller über MQTT und HiveMQ Cloud.

## 🎯 Features

- ✨ **Modernes, responsives Design** - Funktioniert auf Desktop, Tablet und Mobilgeräten
- 🔐 **Sichere MQTT-Verbindung** - SSL/TLS verschlüsselte Kommunikation
- ⚡ **Echtzeit-Steuerung** - Sofortige LED-Kontrolle über die Web-UI
- 📊 **Live Status-Anzeige** - Verbindungsstatus und LED-Zustand in Echtzeit
- 🎨 **Fancy UI** - Gradient-Buttons, Animationen und modernes Design
- 📱 **Responsive** - Perfekt auf allen Bildschirmgrößen

## 🛠️ Vorraussetzungen

### Für die Webseite:
- Moderner Web-Browser (Chrome, Firefox, Safari, Edge)
- Internetverbindung zur HiveMQ Cloud
- Die bereitgestellten HiveMQ-Credentials

### Für den ESP32:
- Arduino IDE
- ESP32 Development Board
- LED + Widerstand (z.B. 220Ω)
- USB-Kabel zum Programmieren
- WiFi-Verbindung verfügbar

### Erforderliche Arduino Libraries:
- **WiFi** (Standard ESP32)
- **PubSubClient** - [Installieren via Arduino IDE Library Manager](https://github.com/knolleary/pubsub_client)

## 📋 Hardware Setup

### ESP32 LED Verbindung:

```
ESP32 PIN 33 ----[220Ω Widerstand]---- LED Anode
ESP32 GND -------------------------------- LED Kathode
```

**Sicherheitshinweis:** Immer einen Widerstand verwenden um die LED und den ESP32 zu schützen!

## 🚀 Setup Anleitung

### 1️⃣ Webseite verwenden

1. Öffne die Datei `web/led_control.html` in deinem Browser
2. Die Webseite verbindet sich automatisch mit dem HiveMQ Server
3. Klicke auf den großen LED-Button um die LED zu steuern

**Alternative:** Öffne die Seite unter:
```
file:///path/to/web/led_control.html
```

### 2️⃣ ESP32 programmieren

#### Schritt 1: Arduino IDE vorbereiten
```
1. Öffne Arduino IDE
2. Gehe zu: Datei → Voreinstellungen
3. Board Manager URLs hinzufügen:
   https://dl.espressif.com/dl/package_esp32_index.json
4. Boards → Board Manager → "ESP32 by Espressif Systems" installieren
```

#### Schritt 2: Abhängigkeiten installieren
```
1. Sketch → Bibliothek einbinden → Bibliotheken verwalten
2. Suche nach "PubSubClient" von Nick O'Leary
3. Installiere die neueste Version
```

#### Schritt 3: Code konfigurieren

Öffne `esp32_led_control.ino` und ändere diese Zeilen:

```cpp
// Zeile 7-8: Deine WiFi Credentials
const char* ssid = "DEIN_WIFI_NETZWERK";
const char* password = "DEIN_WIFI_PASSWORT";
```

#### Schritt 4: Upload
```
1. Wähle Board: Tools → Board → ESP32 Dev Module
2. Wähle COM Port: Tools → Port → COM[X]
3. Klicke Upload Button (→ Symbol)
4. Überwache Serial Monitor (Tools → Serial Monitor) auf Ausgaben
```

## 📡 MQTT Topic Struktur

```
esp32/led/control    - Befehl von der Webseite an ESP32
  Werte: "1" oder "0" oder "on" oder "off"
  
esp32/led/status     - Status vom ESP32 an die Webseite
  Werte: "1" (AN) oder "0" (AUS)
```

## 🔌 HiveMQ Konfiguration

Die Verbindungsdaten sind bereits in den Dateien konfiguriert:

```
Host:      cc1067806a7434992167894144ee676b.s1.eu.hivemq.cloud
Port:      8883 (MQTT over WebSocket/TLS)
Username:  Sulo.Krc
Password:  [Aus Sicherheitsgründen in separater Datei speichern]
Client ID: mqtt_5036d150_[zufällig]
```

## 🔒 Sicherheit

⚠️ **WICHTIG:** 
- Die Passwörter sollten NICHT im Code gespeichert sein
- Für Produktivumgebungen:
  - Backend-Server verwenden, der MQTT-Befehle weiterleitet
  - Umgebungsvariablen für Credentials nutzen
  - JWT oder API-Token statt Passwort verwenden
  - HTTPS verwenden (nicht HTTP)

## 🐛 Troubleshooting

### Webseite verbindet sich nicht:
```
1. Browser Console öffnen (F12 → Console Tab)
2. Überprüfe auf Fehler
3. Stelle sicher, dass HiveMQ Broker aktiv ist
4. Überprüfe Firewall-Einstellungen
```

### ESP32 verbindet sich nicht mit WiFi:
```
1. Überprüfe WiFi SSID und Passwort
2. Öffne Serial Monitor (115200 Baud)
3. Achte auf Fehlermeldungen
4. WiFi Signal Stärke überprüfen
```

### LED reagiert nicht:
```
1. Überprüfe Kabelverbindung zu PIN 33
2. Teste LED mit einfachem Blink-Sketch
3. Überprüfe Widerstand Wert
4. Stelle sicher, dass LED richtig gepolt ist (+/-)
```

## 📊 Serial Monitor Ausgabe (erwartet)

```
ESP32 LED Control via MQTT gestartet
LED auf PIN: 33
Verbinde WiFi: [SSID]
...
WiFi verbunden
IP address: 192.168.x.x
Versuche MQTT Verbindung herzustellen...verbunden
Abonniert Topic: esp32/led/control
```

## 🎨 Design Details

Die Webseite verwendet:
- **CSS Gradients** für moderne Farbeffekte
- **CSS Animations** für Puls-Effekte
- **Responsive Design** für alle Geräte
- **MQTT.js Library** für WebSocket Verbindung
- **Material-ähnliche Icons** mit Emojis

## 📱 Browser Unterstützung

| Browser | Unterstützung |
|---------|--------------|
| Chrome  | ✅ Vollständig |
| Firefox | ✅ Vollständig |
| Safari  | ✅ Vollständig |
| Edge    | ✅ Vollständig |
| IE 11   | ❌ Nicht unterstützt |

## 📚 Weitere Ressourcen

- [PubSubClient Dokumentation](https://pubsubclient.knolleary.net/)
- [ESP32 Pinout Diagramm](https://randomnerdtutorials.com/esp32-pinout-reference-gpios/)
- [HiveMQ Cloud Dokumentation](https://docs.hivemq.cloud/)
- [MQTT Spezifikation](http://mqtt.org/)

## 📝 Changelog

### Version 1.0 (Initial Release)
- ✨ LED Webseite erstellt
- 🔌 MQTT Integration
- 🎨 Modernes Design mit Animationen
- 📱 Responsive Layout
- 🐛 Fehlerbehandlung und Status-Updates

## 👨‍💻 Autor

Erstellt mit ❤️ für das LED-Steuerungsprojekt

## 📄 Lizenz

Dieses Projekt ist frei verwendbar und modifizierbar.

---

**Hinweis:** Stelle sicher, dass alle Credentials sicher gespeichert sind und niemals in öffentliche Repositories gelangt!
