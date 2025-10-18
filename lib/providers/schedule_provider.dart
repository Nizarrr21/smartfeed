import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/feeding_schedule.dart';
import '../services/mqtt_service.dart';

class ScheduleProvider with ChangeNotifier {
  List<FeedingSchedule> _schedules = [];
  final MqttService _mqttService;
  Timer? _scheduleCheckTimer;

  ScheduleProvider(this._mqttService) {
    _loadSchedules();
    _startScheduleChecker();
  }

  List<FeedingSchedule> get schedules => _schedules;

  Future<void> _loadSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final schedulesJson = prefs.getString('feeding_schedules');
    
    if (schedulesJson != null) {
      final List<dynamic> decoded = jsonDecode(schedulesJson);
      _schedules = decoded.map((json) => FeedingSchedule.fromJson(json)).toList();
      notifyListeners();
    } else {
      // Set default schedules
      _schedules = [
        FeedingSchedule(
          id: '1',
          name: 'Pagi',
          hour: 7,
          minute: 0,
          isEnabled: true,
          activeDays: [1, 2, 3, 4, 5, 6, 7],
        ),
        FeedingSchedule(
          id: '2',
          name: 'Siang',
          hour: 12,
          minute: 0,
          isEnabled: true,
          activeDays: [1, 2, 3, 4, 5, 6, 7],
        ),
        FeedingSchedule(
          id: '3',
          name: 'Sore',
          hour: 17,
          minute: 0,
          isEnabled: true,
          activeDays: [1, 2, 3, 4, 5, 6, 7],
        ),
      ];
      await _saveSchedules();
    }
  }

  Future<void> _saveSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final schedulesJson = jsonEncode(_schedules.map((s) => s.toJson()).toList());
    await prefs.setString('feeding_schedules', schedulesJson);
  }

  void _startScheduleChecker() {
    // Check every minute
    _scheduleCheckTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkSchedules();
    });
  }

  void _checkSchedules() {
    final now = DateTime.now();
    
    for (var schedule in _schedules) {
      if (schedule.shouldTriggerNow(now)) {
        print('Schedule triggered: ${schedule.name} at ${schedule.timeString}');
        _mqttService.publishFeedCommand();
        // Prevent multiple triggers in the same minute
        break;
      }
    }
  }

  Future<void> addSchedule(FeedingSchedule schedule) async {
    _schedules.add(schedule);
    await _saveSchedules();
    notifyListeners();
  }

  Future<void> updateSchedule(FeedingSchedule schedule) async {
    final index = _schedules.indexWhere((s) => s.id == schedule.id);
    if (index != -1) {
      _schedules[index] = schedule;
      await _saveSchedules();
      notifyListeners();
    }
  }

  Future<void> deleteSchedule(String id) async {
    _schedules.removeWhere((s) => s.id == id);
    await _saveSchedules();
    notifyListeners();
  }

  Future<void> toggleSchedule(String id) async {
    final index = _schedules.indexWhere((s) => s.id == id);
    if (index != -1) {
      _schedules[index] = _schedules[index].copyWith(
        isEnabled: !_schedules[index].isEnabled,
      );
      await _saveSchedules();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _scheduleCheckTimer?.cancel();
    super.dispose();
  }
}
