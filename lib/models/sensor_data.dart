class SensorData {
  final double tdsValue;
  final double temperature;
  final DateTime timestamp;

  SensorData({
    required this.tdsValue,
    required this.temperature,
    required this.timestamp,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      tdsValue: json['tds']?.toDouble() ?? 0.0,
      temperature: json['temperature']?.toDouble() ?? 0.0,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tds': tdsValue,
      'temperature': temperature,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
