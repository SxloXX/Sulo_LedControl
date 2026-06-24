import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

void main() async {
  print('🔧 MQTT Verbindungstest wird gestartet...');
  
  const String broker = 'cc1067806a7434992167894144ee676b.s1.eu.hivemq.cloud';
  const int port = 8883;
  const String username = 'Sulo.Krc';
  const String password = 'Sulber2205';

  final MqttServerClient client = MqttServerClient.withPort(
    broker,
    'flutter_test_${DateTime.now().millisecondsSinceEpoch}',
    port,
  );

  client.logging(on: true);
  client.onConnected = () {
    print('✅ Mit Broker verbunden!');
  };

  client.onDisconnected = () {
    print('🔴 Verbindung getrennt');
  };

  try {
    print('📡 Verbinde zu $broker:$port...');
    print('👤 Benutzer: $username');
    
    final MqttConnectMessage connMess = MqttConnectMessage()
        .withClientIdentifier('flutter_test')
        .withWillTopic('willtopic')
        .withWillMessage('Will message')
        .startClean()
        .withWillQos(MqttQos.atLeastOnce)
        .authenticateAs(username, password);

    client.connectionMessage = connMess;

    await client.connect(username, password).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        print('⏱️ Timeout nach 10 Sekunden!');
        return Future.error('Connection timeout');
      },
    );

    if (client.connectionStatus?.state == MqttConnectionState.connected) {
      print('🟢 Erfolgreich verbunden!');
    } else {
      print('❌ Verbindung fehlgeschlagen. Status: ${client.connectionStatus?.state}');
    }
  } catch (e) {
    print('❌ Fehler: $e');
  } finally {
    client.disconnect();
    print('👋 Test beendet');
  }
}
