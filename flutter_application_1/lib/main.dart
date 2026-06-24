import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

void main() {
  runApp(const LEDControlApp());
}

class LEDControlApp extends StatelessWidget {
  const LEDControlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LED Controller Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563eb),
          brightness: Brightness.light,
        ),
        fontFamily: 'Segoe UI',
      ),
      home: const LEDControlScreen(),
    );
  }
}

class LEDControlScreen extends StatefulWidget {
  const LEDControlScreen({super.key});

  @override
  State<LEDControlScreen> createState() => _LEDControlScreenState();
}

class _LEDControlScreenState extends State<LEDControlScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  late MqttServerClient client;
  bool isConnected = false;
  bool isLedOn = false;
  String connectionStatus = 'Verbindung wird hergestellt...';
  String errorMessage = '';
  List<String> activityLog = [];
  late AnimationController _pulseController;
  late AnimationController _scaleController;

  static const String broker = 'cc1067806a7434992167894144ee676b.s1.eu.hivemq.cloud';
  static const int port = 8883;
  static const String username = 'Sulo.Krc';
  static const String password = 'Sulber2205';
  static const String topic = 'esp32/led/control';
  static const String statusTopic = 'esp32/led/status';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _initMQTT();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController.dispose();
    _scaleController.dispose();
    try {
      client.disconnect();
    } catch (e) {
      debugPrint('Disconnect error: $e');
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!isConnected) {
        _reconnectMQTT();
      }
    }
  }

  Future<void> _initMQTT() async {
    try {
      _addLog('🔧 MQTT Setup wird gestartet...');
      
      client = MqttServerClient.withPort(
        broker,
        'flutter_${DateTime.now().millisecondsSinceEpoch}',
        port,
      );

      client.secure = true;
      client.onConnected = _onConnected;
      client.onDisconnected = _onDisconnected;
      client.onSubscribed = _onSubscribed;

      final connMessage = MqttConnectMessage()
          .withClientIdentifier('flutter_${DateTime.now().millisecondsSinceEpoch}')
          .withWillTopic('flutter/will')
          .withWillMessage('offline')
          .startClean()
          .withWillQos(MqttQos.atLeastOnce);

      client.connectionMessage = connMessage;
      
      _addLog('📡 Verbinde zu $broker:$port...');

      try {
        await client.connect(username, password).timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            _addLog('❌ Verbindungs-Timeout (10s)');
            client.disconnect();
            throw Exception('Verbindungs-Timeout');
          },
        );
      } catch (e) {
        debugPrint('Connection error: $e');
        _addLog('❌ Verbindungsfehler: $e');
        client.disconnect();
        setState(() {
          connectionStatus = 'Fehler';
          errorMessage = e.toString();
          isConnected = false;
        });
        return;
      }

      if (client.connectionStatus?.state == MqttConnectionState.connected) {
        _addLog('✅ Mit Broker verbunden');
        client.subscribe(statusTopic, MqttQos.atLeastOnce);
        _addLog('📡 Topic abonniert: $statusTopic');
        
        client.updates!.listen(
          (List<MqttReceivedMessage<MqttMessage>> c) {
            for (final MqttReceivedMessage<MqttMessage> msg in c) {
              try {
                final MqttPublishMessage recMess = msg.payload as MqttPublishMessage;
                final payload = recMess.payload;
                final message = String.fromCharCodes(payload.message);

                if (msg.topic == statusTopic) {
                  setState(() {
                    isLedOn = message == '1' || message.toLowerCase() == 'on';
                  });
                  _addLog('📩 Status empfangen: $message');
                }
              } catch (e) {
                debugPrint('Message parse error: $e');
              }
            }
          },
          onError: (e) {
            _addLog('❌ Update-Fehler: $e');
            debugPrint('Update error: $e');
          },
        );
      } else {
        _addLog('❌ Nicht verbunden. Status: ${client.connectionStatus?.state}');
      }
    } catch (e) {
      debugPrint('Init MQTT error: $e');
      _addLog('❌ Init-Fehler: $e');
      setState(() {
        connectionStatus = 'Fehler';
        errorMessage = e.toString();
        isConnected = false;
      });
    }
  }

  Future<void> _reconnectMQTT() async {
    try {
      if (!isConnected) {
        _addLog('🔄 Versuche Verbindung neu aufzubauen...');
        await _initMQTT();
      }
    } catch (e) {
      debugPrint('Reconnect error: $e');
      _addLog('❌ Reconnect-Fehler: $e');
    }
  }

  void _onConnected() {
    setState(() {
      connectionStatus = '🟢 Verbunden';
      isConnected = true;
      errorMessage = '';
    });
    _addLog('🟢 MQTT verbunden');
    debugPrint('MQTT Connected');
  }

  void _onDisconnected() {
    setState(() {
      connectionStatus = '🔴 Getrennt';
      isConnected = false;
    });
    _addLog('🔴 MQTT getrennt');
    debugPrint('MQTT Disconnected');
  }

  void _onSubscribed(String topic) {
    _addLog('✅ Abonniert: $topic');
    debugPrint('Subscribed to $topic');
  }

  void _addLog(String message) {
    setState(() {
      final timestamp = DateTime.now().toString().split('.')[0].split(' ')[1];
      activityLog.insert(0, '[$timestamp] $message');
      if (activityLog.length > 15) {
        activityLog.removeLast();
      }
    });
  }

  void _toggleLED() {
    if (!isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Nicht verbunden')),
      );
      _addLog('❌ LED-Befehl: Keine Verbindung');
      return;
    }

    try {
      final String message = isLedOn ? '0' : '1';
      final MqttClientPayloadBuilder builder = MqttClientPayloadBuilder();
      builder.addString(message);

      client.publishMessage(
        topic,
        MqttQos.atLeastOnce,
        builder.payload!,
      );

      setState(() {
        isLedOn = !isLedOn;
      });

      _addLog('💡 LED ${isLedOn ? 'AN' : 'AUS'}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isLedOn ? 'LED eingeschaltet' : 'LED ausgeschaltet'),
          duration: const Duration(milliseconds: 1200),
        ),
      );
    } catch (e) {
      _addLog('❌ Fehler: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue[50]!,
              Colors.blue[100]!,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Align(
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Text(
                        '💡 LED Controller',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[900],
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'ESP32 MQTT Remote',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.blue[600],
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Status Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue[300]!.withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isConnected ? Colors.green : Colors.red,
                              boxShadow: [
                                BoxShadow(
                                  color: (isConnected ? Colors.green : Colors.red)
                                      .withValues(alpha: 0.3 + (_pulseController.value * 0.4)),
                                  blurRadius: 8 + (_pulseController.value * 8),
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Verbindungsstatus',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[600],
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              connectionStatus,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[900],
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: _reconnectMQTT,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.refresh, color: Colors.blue[700], size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // LED Control Button
                Center(
                  child: Column(
                    children: [
                      ScaleTransition(
                        scale: _scaleController.drive(Tween(begin: 1.0, end: 0.9)),
                        child: GestureDetector(
                          onTapDown: (_) {
                            _scaleController.forward();
                          },
                          onTapUp: (_) {
                            _scaleController.reverse();
                            _toggleLED();
                          },
                          onTapCancel: () {
                            _scaleController.reverse();
                          },
                          child: Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: isLedOn
                                    ? [Colors.amber[300]!, Colors.amber[600]!]
                                    : [Colors.blue[300]!, Colors.blue[600]!],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (isLedOn ? Colors.amber : Colors.blue)[600]!
                                      .withValues(alpha: 0.4),
                                  blurRadius: 25,
                                  spreadRadius: 5,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AnimatedBuilder(
                                    animation: _pulseController,
                                    builder: (context, child) {
                                      return Transform.scale(
                                        scale: isLedOn
                                            ? 1.0 + (_pulseController.value * 0.15)
                                            : 1.0,
                                        child: const Text(
                                          '💡',
                                          style: TextStyle(fontSize: 70),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    isLedOn ? 'AN' : 'AUS',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Tippen zum Umschalten',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Info Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildPrettyCard('🔌', 'PIN', 'GPIO 33'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildPrettyCard('🌐', 'Broker', 'HiveMQ Cloud'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildPrettyCard('📡', 'Topic', topic),
                const SizedBox(height: 20),

                // Activity Log
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue[300]!.withValues(alpha: 0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📋 Aktivitätslog',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[900],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Divider(color: Colors.blue[100]),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 150,
                        child: activityLog.isEmpty
                            ? Center(
                                child: Text(
                                  'Keine Aktivitäten',
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 13,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: activityLog.length,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Text(
                                      activityLog[index],
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[700],
                                        fontFamily: 'Courier',
                                        height: 1.4,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrettyCard(String icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.blue[300]!.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[600],
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
