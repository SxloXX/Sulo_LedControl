# 🚀 Quick Start Guide - LED Webseite

Schnelleinstieg in 5 Minuten! ⚡

## Schritt 1: Webseite öffnen

1. Öffne `web/led_control.html` mit deinem Browser (Chrome, Firefox, etc.)
2. Du solltest eine moderne, bunte Oberfläche mit einem großen LED-Button sehen
3. Warte 1-2 Sekunden bis die Verbindung aufgebaut ist (grüner Punkt unten)

## Schritt 2: ESP32 Code laden

### 2a. Arduino IDE öffnen
- Falls noch nicht installiert: [Arduino IDE herunterladen](https://www.arduino.cc/en/software)

### 2b. ESP32 Board installieren
```
Datei → Voreinstellungen → 
Zusätzliche Boardverwalter-URLs:
https://dl.espressif.com/dl/package_esp32_index.json

Werkzeuge → Board → Boardverwalter → "esp32" → Installieren
```

### 2c. PubSubClient Bibliothek installieren
```
Sketch → Bibliothek einbinden → Bibliotheken verwalten →
Suche: "PubSubClient" → 
Von Nick O'Leary → Installieren
```

### 2d. Code bearbeiten
Öffne `esp32_led_control.ino`:
```cpp
Zeile 7: const char* ssid = "DEIN_WIFI";
Zeile 8: const char* password = "DEIN_PASSWORD";
```

### 2e. Hochladen
```
1. Verbinde ESP32 mit USB-Kabel
2. Werkzeuge → Board → "ESP32 Dev Module"
3. Werkzeuge → Port → COM[deine Port Nummer]
4. Klick auf Upload-Button (→ Symbol)
```

## Schritt 3: Hardware verbinden

Verbinde LED an PIN 33:
```
ESP32 PIN 33  ----[220Ω]---- LED (+)
ESP32 GND     -------------- LED (-)
```

**Wichtig:** Den Widerstand nicht vergessen! 🔌

## Schritt 4: Testen!

1. **Webseite sollte "🟢 Verbunden" anzeigen**
2. **Klick auf den LED-Button in der Webseite**
3. **LED am ESP32 sollte leuchten/ausschalten**

✅ **Fertig! Glückwunsch!** 🎉

---

## 💡 Was tun wenn es nicht funktioniert?

### Die Webseite zeigt "🔴 Getrennt":
- Browser-Konsole öffnen: `F12` → Console Tab
- Nach roten Fehlern suchen
- WiFi Verbindung am ESP32 überprüfen (Serial Monitor: `Werkzeuge → Serial Monitor`)
- Broker-Adresse überprüfen

### ESP32 zeigt "WiFi Verbindung fehlgeschlagen":
- SSID und Passwort prüfen (Zeile 7-8 in Arduino Sketch)
- WiFi ist 2.4 GHz? (ESP32 unterstützt nicht immer 5 GHz)
- Mit Serial Monitor (115200 Baud) Fehler prüfen

### LED leuchtet nicht:
- Überprüfe Kabelverbindung zu PIN 33
- LED Polung richtig? (Lange Seite = +)
- Mit einfachem Blink-Test testen:
```cpp
void setup() {
  pinMode(33, OUTPUT);
}
void loop() {
  digitalWrite(33, HIGH);
  delay(1000);
  digitalWrite(33, LOW);
  delay(1000);
}
```

---

## 📊 Serielle Ausgabe beispiel

Das sollte im Serial Monitor zu sehen sein (115200 Baud):
```
ESP32 LED Control via MQTT gestartet
LED auf PIN: 33
Verbinde WiFi: MyNetwork
...
WiFi verbunden
IP address: 192.168.1.100
Versuche MQTT Verbindung herzustellen...verbunden
Abonniert Topic: esp32/led/control
```

---

## 🎮 Bedienung

| Aktion | Effekt |
|--------|--------|
| Klick auf großen Button | LED AN/AUS toggen |
| Status anschauen | Grüner Punkt = Verbunden, Roter = Fehler |
| Browser Fenster aktualisieren | Verbindung wird neu aufgebaut |

---

## 🔗 Useful Links

- [ESP32 Pinout](https://randomnerdtutorials.com/esp32-pinout-reference-gpios/)
- [Arduino IDE Tutorial](https://www.arduino.cc/en/Guide)
- [MQTT Erklärung](https://mqtt.org/)
- [PubSubClient GitHub](https://github.com/knolleary/pubsub_client)

---

**Fragen?** Schau in `LED_CONTROL_SETUP.md` für ausführliche Anleitung!
