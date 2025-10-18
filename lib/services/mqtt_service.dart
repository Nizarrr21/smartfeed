import 'dart:async';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  MqttServerClient? _client;
  String _broker = 'broker.hivemq.com';
  int _port = 1883;
  bool _isConnected = false;

  // Topics
  static const String topicFeed = 'fishfeeder/feed';
  static const String topicStatus = 'fishfeeder/status';
  static const String topicTds = 'fishfeeder/tds';
  static const String topicTemp = 'fishfeeder/temperature';
  static const String topicCalTds = 'fishfeeder/calibrate/tds';
  static const String topicCalTemp = 'fishfeeder/calibrate/temp';
  static const String topicCalStatus = 'fishfeeder/calibrate/status';

  // Stream controllers
  final StreamController<double> _tdsController = StreamController<double>.broadcast();
  final StreamController<double> _tempController = StreamController<double>.broadcast();
  final StreamController<String> _statusController = StreamController<String>.broadcast();
  final StreamController<String> _calStatusController = StreamController<String>.broadcast();
  final StreamController<bool> _connectionController = StreamController<bool>.broadcast();

  Stream<double> get tdsStream => _tdsController.stream;
  Stream<double> get tempStream => _tempController.stream;
  Stream<String> get statusStream => _statusController.stream;
  Stream<String> get calStatusStream => _calStatusController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;

  bool get isConnected => _isConnected;

  Future<bool> connect({String? broker, int? port}) async {
    if (broker != null) _broker = broker;
    if (port != null) _port = port;

    try {
      // Disconnect existing connection if any
      if (_client != null) {
        _client!.disconnect();
      }

      final clientId = 'flutter_fishfeeder_${DateTime.now().millisecondsSinceEpoch}';
      _client = MqttServerClient.withPort(_broker, clientId, _port);
      
      _client!.logging(on: true);
      _client!.keepAlivePeriod = 20;
      _client!.autoReconnect = true;
      _client!.onDisconnected = _onDisconnected;
      _client!.onConnected = _onConnected;
      _client!.onSubscribed = _onSubscribed;
      _client!.onAutoReconnect = _onAutoReconnect;
      _client!.onAutoReconnected = _onAutoReconnected;
      _client!.pongCallback = _pong;

      final connMessage = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .startClean()
          .withWillQos(MqttQos.atMostOnce);

      _client!.connectionMessage = connMessage;

      print('Connecting to MQTT broker: $_broker:$_port');
      
      try {
        await _client!.connect();
      } catch (e) {
        print('Connection exception: $e');
        _client!.disconnect();
        _isConnected = false;
        _connectionController.add(false);
        return false;
      }

      if (_client!.connectionStatus!.state == MqttConnectionState.connected) {
        print('MQTT connected successfully');
        _isConnected = true;
        _connectionController.add(true);

        // Subscribe to topics
        _subscribeToTopics();

        // Listen to messages
        _client!.updates!.listen(_onMessage);

        return true;
      } else {
        print('MQTT connection failed - status: ${_client!.connectionStatus}');
        _isConnected = false;
        _connectionController.add(false);
        _client!.disconnect();
        return false;
      }
    } catch (e) {
      print('MQTT connection error: $e');
      _isConnected = false;
      _connectionController.add(false);
      _client?.disconnect();
      return false;
    }
  }

  void _subscribeToTopics() {
    _client!.subscribe(topicTds, MqttQos.atMostOnce);
    _client!.subscribe(topicTemp, MqttQos.atMostOnce);
    _client!.subscribe(topicStatus, MqttQos.atMostOnce);
    _client!.subscribe(topicCalStatus, MqttQos.atMostOnce);
    print('Subscribed to topics');
  }

  void _onConnected() {
    print('MQTT client connected');
    _isConnected = true;
    _connectionController.add(true);
  }

  void _onDisconnected() {
    print('MQTT client disconnected');
    _isConnected = false;
    _connectionController.add(false);
  }

  void _onSubscribed(String topic) {
    print('Subscribed to topic: $topic');
  }

  void _onAutoReconnect() {
    print('MQTT auto reconnecting...');
  }

  void _onAutoReconnected() {
    print('MQTT auto reconnected successfully');
    _isConnected = true;
    _connectionController.add(true);
  }

  void _pong() {
    print('Ping response received');
  }

  void _onMessage(List<MqttReceivedMessage<MqttMessage>> event) {
    final MqttPublishMessage message = event[0].payload as MqttPublishMessage;
    final payload = MqttPublishPayload.bytesToStringAsString(message.payload.message);
    final topic = event[0].topic;

    print('Received message: $payload from topic: $topic');

    switch (topic) {
      case topicTds:
        final tds = double.tryParse(payload);
        if (tds != null) {
          _tdsController.add(tds);
        }
        break;
      case topicTemp:
        final temp = double.tryParse(payload);
        if (temp != null) {
          _tempController.add(temp);
        }
        break;
      case topicStatus:
        _statusController.add(payload);
        break;
      case topicCalStatus:
        _calStatusController.add(payload);
        break;
    }
  }

  void publishFeedCommand() {
    if (_isConnected && _client != null) {
      final builder = MqttClientPayloadBuilder();
      builder.addString('OPEN');
      _client!.publishMessage(topicFeed, MqttQos.atMostOnce, builder.payload!);
      print('Published feed command');
    }
  }

  void publishCalibrateTds(double knownValue) {
    if (_isConnected && _client != null) {
      final builder = MqttClientPayloadBuilder();
      builder.addString(knownValue.toString());
      _client!.publishMessage(topicCalTds, MqttQos.atMostOnce, builder.payload!);
      print('Published TDS calibration: $knownValue');
    }
  }

  void publishCalibrateTemp(double actualTemp) {
    if (_isConnected && _client != null) {
      final builder = MqttClientPayloadBuilder();
      builder.addString(actualTemp.toString());
      _client!.publishMessage(topicCalTemp, MqttQos.atMostOnce, builder.payload!);
      print('Published Temperature calibration: $actualTemp');
    }
  }

  void disconnect() {
    _client?.disconnect();
    _isConnected = false;
    _connectionController.add(false);
  }

  void dispose() {
    _tdsController.close();
    _tempController.close();
    _statusController.close();
    _calStatusController.close();
    _connectionController.close();
    disconnect();
  }
}
