import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import 'storage_service.dart';

class NotificationProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  List<NotificationModel> getByCategory(NotificationCategory category) =>
      _notifications.where((n) => n.category == category).toList();

  NotificationProvider() {
    _load();
  }

  void _load() {
    _notifications = StorageService.getNotifications();
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      await StorageService.saveNotifications(_notifications);
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    await StorageService.saveNotifications(_notifications);
    notifyListeners();
  }

  Future<void> addNotification(NotificationModel notification) async {
    _notifications.insert(0, notification);
    await StorageService.saveNotifications(_notifications);
    notifyListeners();
  }

  Future<void> deleteNotification(String id) async {
    _notifications.removeWhere((n) => n.id == id);
    await StorageService.saveNotifications(_notifications);
    notifyListeners();
  }
}
