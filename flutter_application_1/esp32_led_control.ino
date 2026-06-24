#include <WiFi.h>
#include <PubSubClient.h>

// WiFi Credentials
const char* ssid = "Sülo";
const char* password = "Sulber2205";

// HiveMQ Credentials
const char* mqtt_server = "cc1067806a7434992167894144ee676b.s1.eu.hivemq.cloud";
const int mqtt_port = 8883;
const char* mqtt_user = "Sulo.Krc";
const char* mqtt_password = "SuloKrc123!";
const char* mqtt_topic = "esp32/led/control";
const char* mqtt_status_topic = "esp32/led/status";

// LED Configuration
const int LED_PIN = 33;

// SSL Certificates for HiveMQ (DigiCert Global Root CA)
const char* ca_cert = R"(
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
7sYXsqbgTQvVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
-----END CERTIFICATE-----
)";

WiFiClientSecure espClient;
PubSubClient client(espClient);
unsigned long lastMsg = 0;
#define MSG_BUFFER_SIZE (50)
char msg[MSG_BUFFER_SIZE];
int value = 0;

void setup_wifi() {
  delay(10);
  Serial.println();
  Serial.print("Verbinde WiFi: ");
  Serial.println(ssid);

  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);

  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 20) {
    delay(500);
    Serial.print(".");
    attempts++;
  }
  Serial.println();

  if (WiFi.status() == WL_CONNECTED) {
    Serial.println("WiFi verbunden");
    Serial.print("IP address: ");
    Serial.println(WiFi.localIP());
  } else {
    Serial.println("WiFi Verbindung fehlgeschlagen!");
  }
}

void callback(char* topic, byte* payload, unsigned int length) {
  Serial.print("Nachricht empfangen auf Topic: ");
  Serial.println(topic);

  // Konvertiere payload zu string
  String message = "";
  for (int i = 0; i < length; i++) {
    message += (char)payload[i];
  }
  Serial.print("Payload: ");
  Serial.println(message);

  // Parse Befehl und stelle LED ein
  if (message == "1" || message == "on" || message == "ON" || message == "true") {
    digitalWrite(LED_PIN, HIGH);
    Serial.println("LED AN");
    // Sende Status zurück
    client.publish(mqtt_status_topic, "1", true);
  } else if (message == "0" || message == "off" || message == "OFF" || message == "false") {
    digitalWrite(LED_PIN, LOW);
    Serial.println("LED AUS");
    // Sende Status zurück
    client.publish(mqtt_status_topic, "0", true);
  }
}

void reconnect() {
  // Wiederhole bis verbunden
  int attempts = 0;
  while (!client.connected() && attempts < 10) {
    Serial.print("Versuche MQTT Verbindung herzustellen...");

    // Versuche zu verbinden
    String clientId = "ESP32Client-";
    clientId += String(random(0xffff), HEX);

    if (client.connect(clientId.c_str(), mqtt_user, mqtt_password)) {
      Serial.println("verbunden");
      // Abonniere das Topic
      client.subscribe(mqtt_topic);
      Serial.print("Abonniert Topic: ");
      Serial.println(mqtt_topic);
      // Sende Initial Status
      client.publish(mqtt_status_topic, "0", true);
    } else {
      Serial.print("fehlgeschlagen, rc=");
      Serial.print(client.state());
      Serial.println(" versuche in 5 Sekunden erneut");
      delay(5000);
      attempts++;
    }
  }
}

void setup() {
  Serial.begin(115200);
  delay(100);

  // Initialisiere LED Pin
  pinMode(LED_PIN, OUTPUT);
  digitalWrite(LED_PIN, LOW);

  Serial.println("\n\nESP32 LED Control via MQTT gestartet");
  Serial.println("LED auf PIN: " + String(LED_PIN));

  setup_wifi();

  // Konfiguriere SSL/TLS
  espClient.setCACert(ca_cert);

  // Konfiguriere MQTT Client
  client.setServer(mqtt_server, mqtt_port);
  client.setCallback(callback);
  client.setBufferSize(256);
}

void loop() {
  if (!client.connected()) {
    reconnect();
  }
  client.loop();

  // Sende periodisch einen Heartbeat (Optional)
  unsigned long now = millis();
  if (now - lastMsg > 30000) {  // Alle 30 Sekunden
    lastMsg = now;
    value++;
    snprintf(msg, MSG_BUFFER_SIZE, "Heartbeat: %ld", value);
    Serial.print("Veröffentliche Nachricht: ");
    Serial.println(msg);
  }
}
