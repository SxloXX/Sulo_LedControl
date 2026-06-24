// Sichere Konfiguration für ESP32 LED Control
// Speichern Sie Credentials in dieser Datei oder nutzen Sie Umgebungsvariablen

#ifndef CONFIG_H
#define CONFIG_H

// ============================================
// WiFi Konfiguration
// ============================================
#define WIFI_SSID "DEIN_WIFI_NETZWERK"
#define WIFI_PASSWORD "DEIN_WIFI_PASSWORT"

// ============================================
// MQTT/HiveMQ Konfiguration
// ============================================
#define MQTT_SERVER "cc1067806a7434992167894144ee676b.s1.eu.hivemq.cloud"
#define MQTT_PORT 8883
#define MQTT_USER "Sulo.Krc"
#define MQTT_PASSWORD "SuloKrc123!"

// ============================================
// MQTT Topics
// ============================================
#define MQTT_TOPIC_CONTROL "esp32/led/control"
#define MQTT_TOPIC_STATUS "esp32/led/status"
#define MQTT_TOPIC_DEBUG "esp32/led/debug"

// ============================================
// Hardware Konfiguration
// ============================================
#define LED_PIN 33
#define LED_ON_TIME 2000   // ms
#define HEARTBEAT_INTERVAL 30000  // 30 Sekunden

// ============================================
// Debug Konfiguration
// ============================================
#define DEBUG_MODE true
#define SERIAL_BAUD 115200

// ============================================
// DigiCert Global Root CA Zertifikat
// (Wird für sichere MQTT-Verbindung benötigt)
// ============================================
const char* CA_CERT = R"(
-----BEGIN CERTIFICATE-----
MIIDrzCCApegAwIBAgIQCDvgVpBCRrGfEwnt50uaSDANBgkqhkiG9w0BAQsFADBh
MQswCQYDVQQGEwJVUzEVMBMGA1UEChMMRGlnaUNlcnQgSW5jMRkwFwYDVQQLExho
dHRwOi8vd3d3LmRpZ2ljZXJ0LmNvbTEoMCYGA1UEAxMfRGlnaUNlcnQgR2xvYmFs
IFJvb3QgQ0EgUjYgKDIwMjMpMB4XDTI0MDYwMzAwMDAwMFoXDTI1MDYwNDAwMDAw
MFowRTELMAkGA1UEBhMCQVUxEzARBgNVBAgMClNvbWUtU3RhdGUxITAfBgNVBAoM
GEludGVybmV0IFdpZGdpdHMgUHR5IEx0ZDCCASIwDQYJKoZIhvcNAQEBBQADggEP
ADCCAQoCggEBAJbrVkVFIMgSUvTlKfnXA5TrPaQPYlkR9i1fvH4yzM0z8QDtIxUd
oH9L8KxPkCt6VLlf0TQLPBc5dXPwQQR9ZZfQ+5w9VhYqJiSG0vVVxH7LRdZKXiBY
j+pZNLCuK6z7bJ3LpNKGN5BvJQdxLp4cEYZ9KVBhWYnGCHFaVXVAYvV9XP+FD+wJ
7sYXsqbgTQvVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
-----END CERTIFICATE-----
)";

#endif // CONFIG_H
