import 'package:flutter/material.dart';
import '../models/schedule_model.dart';
import 'storage_service.dart';

class ScheduleProvider extends ChangeNotifier {
  List<ScheduleModel> _schedules = [];

  List<ScheduleModel> get schedules => _schedules;

  /// Get schedules for a specific day index
  List<ScheduleModel> getSchedulesForDay(int dayIndex) {
    final list = _schedules.where((s) => s.dayIndex == dayIndex).toList();
    list.sort((a, b) => a.startTime.compareTo(b.startTime));
    return list;
  }

  /// Get today's schedules
  List<ScheduleModel> get todaySchedules {
    final today = DateTime.now().weekday - 1; // 0=Mon
    return getSchedulesForDay(today);
  }

  ScheduleProvider() {
    _load();
  }

  void _load() {
    _schedules = StorageService.getSchedules();
    notifyListeners();
  }

  Future<void> addSchedule(ScheduleModel schedule) async {
    _schedules.add(schedule);
    await StorageService.saveSchedules(_schedules);
    notifyListeners();
  }

  Future<void> updateSchedule(ScheduleModel updated) async {
    final index = _schedules.indexWhere((s) => s.id == updated.id);
    if (index != -1) {
      _schedules[index] = updated;
      await StorageService.saveSchedules(_schedules);
      notifyListeners();
    }
  }

  Future<void> deleteSchedule(String id) async {
    _schedules.removeWhere((s) => s.id == id);
    await StorageService.saveSchedules(_schedules);
    notifyListeners();
  }
}
