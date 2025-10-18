import 'package:flutter/material.dart';
import '../models/sensor_data.dart';
import '../services/mqtt_service.dart';

class SensorProvider with ChangeNotifier {
  final MqttService _mqttService;
  
  double _tdsValue = 0.0;
  double _temperature = 0.0;
  String _status = 'Menunggu data...';
  String _calibrationStatus = '';
  bool _isConnected = false;
  
  final List<SensorData> _history = [];
  static const int maxHistoryItems = 50;

  SensorProvider(this._mqttService) {
    _setupListeners();
  }

  double get tdsValue => _tdsValue;
  double get temperature => _temperature;
  String get status => _status;
  String get calibrationStatus => _calibrationStatus;
  bool get isConnected => _isConnected;
  List<SensorData> get history => _history;

  void _setupListeners() {
    _mqttService.tdsStream.listen((tds) {
      _tdsValue = tds;
      _addToHistory();
      notifyListeners();
    });

    _mqttService.tempStream.listen((temp) {
      _temperature = temp;
      _addToHistory();
      notifyListeners();
    });

    _mqttService.statusStream.listen((status) {
      _status = status;
      notifyListeners();
    });

    _mqttService.calStatusStream.listen((calStatus) {
      _calibrationStatus = calStatus;
      notifyListeners();
    });

    _mqttService.connectionStream.listen((connected) {
      _isConnected = connected;
      notifyListeners();
    });
  }

  void _addToHistory() {
    final data = SensorData(
      tdsValue: _tdsValue,
      temperature: _temperature,
      timestamp: DateTime.now(),
    );
    
    _history.add(data);
    
    // Keep only last maxHistoryItems
    if (_history.length > maxHistoryItems) {
      _history.removeAt(0);
    }
  }

  Future<bool> connect({String? broker, int? port}) async {
    return await _mqttService.connect(broker: broker, port: port);
  }

  void sendFeedCommand() {
    _mqttService.publishFeedCommand();
  }

  void calibrateTds(double knownValue) {
    _mqttService.publishCalibrateTds(knownValue);
  }

  void calibrateTemperature(double actualTemp) {
    _mqttService.publishCalibrateTemp(actualTemp);
  }

  void disconnect() {
    _mqttService.disconnect();
  }

  String getTdsStatusText() {
    if (_tdsValue < 150) return 'Sangat Rendah';
    if (_tdsValue < 300) return 'Rendah';
    if (_tdsValue < 500) return 'Normal';
    if (_tdsValue < 800) return 'Tinggi';
    return 'Sangat Tinggi';
  }

  Color getTdsStatusColor() {
    if (_tdsValue < 150) return Colors.red;
    if (_tdsValue < 300) return Colors.orange;
    if (_tdsValue < 500) return Colors.green;
    if (_tdsValue < 800) return Colors.orange;
    return Colors.red;
  }

  String getTemperatureStatusText() {
    if (_temperature < 20) return 'Terlalu Dingin';
    if (_temperature < 24) return 'Dingin';
    if (_temperature < 28) return 'Optimal';
    if (_temperature < 32) return 'Hangat';
    return 'Terlalu Panas';
  }

  Color getTemperatureStatusColor() {
    if (_temperature < 20) return Colors.blue;
    if (_temperature < 24) return Colors.lightBlue;
    if (_temperature < 28) return Colors.green;
    if (_temperature < 32) return Colors.orange;
    return Colors.red;
  }
}
