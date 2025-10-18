class FeedingSchedule {
  final String id;
  final String name;
  final int hour;
  final int minute;
  final bool isEnabled;
  final List<int> activeDays; // 1=Monday, 7=Sunday

  FeedingSchedule({
    required this.id,
    required this.name,
    required this.hour,
    required this.minute,
    required this.isEnabled,
    required this.activeDays,
  });

  factory FeedingSchedule.fromJson(Map<String, dynamic> json) {
    return FeedingSchedule(
      id: json['id'] as String,
      name: json['name'] as String,
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      isEnabled: json['isEnabled'] as bool,
      activeDays: List<int>.from(json['activeDays'] as List),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'hour': hour,
      'minute': minute,
      'isEnabled': isEnabled,
      'activeDays': activeDays,
    };
  }

  FeedingSchedule copyWith({
    String? id,
    String? name,
    int? hour,
    int? minute,
    bool? isEnabled,
    List<int>? activeDays,
  }) {
    return FeedingSchedule(
      id: id ?? this.id,
      name: name ?? this.name,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isEnabled: isEnabled ?? this.isEnabled,
      activeDays: activeDays ?? this.activeDays,
    );
  }

  String get timeString {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get daysString {
    if (activeDays.length == 7) return 'Setiap Hari';
    if (activeDays.length == 0) return 'Tidak Ada';
    
    const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return activeDays.map((d) => dayNames[d - 1]).join(', ');
  }

  bool shouldTriggerNow(DateTime now) {
    if (!isEnabled) return false;
    if (!activeDays.contains(now.weekday)) return false;
    if (now.hour != hour) return false;
    if (now.minute != minute) return false;
    return true;
  }
}
