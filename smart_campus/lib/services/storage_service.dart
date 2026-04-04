import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';
import '../models/schedule_model.dart';
import '../models/note_model.dart';
import '../models/notification_model.dart';
import '../models/chat_message_model.dart';

/// Handles all local persistence via SharedPreferences
class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Auth ──────────────────────────────────────────────
  static Future<void> saveUser(UserModel user) async {
    await _prefs.setString(AppConstants.keyUserData, user.toJson());
    await _prefs.setBool(AppConstants.keyIsLoggedIn, true);
  }

  static UserModel? getUser() {
    final json = _prefs.getString(AppConstants.keyUserData);
    if (json == null) return null;
    return UserModel.fromJson(json);
  }

  static bool isLoggedIn() => _prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;

  static Future<void> logout() async {
    await _prefs.remove(AppConstants.keyIsLoggedIn);
    await _prefs.remove(AppConstants.keyUserData);
  }

  // ── Theme ─────────────────────────────────────────────
  static bool isDarkMode() => _prefs.getBool(AppConstants.keyDarkMode) ?? false;
  static Future<void> setDarkMode(bool value) =>
      _prefs.setBool(AppConstants.keyDarkMode, value);

  // ── Onboarding ────────────────────────────────────────
  static bool isOnboardingDone() =>
      _prefs.getBool(AppConstants.keyOnboardingDone) ?? false;
  static Future<void> setOnboardingDone() =>
      _prefs.setBool(AppConstants.keyOnboardingDone, true);

  // ── Schedules ─────────────────────────────────────────
  static Future<void> saveSchedules(List<ScheduleModel> schedules) async {
    final list = schedules.map((s) => s.toMap()).toList();
    await _prefs.setString(AppConstants.keySchedules, jsonEncode(list));
  }

  static List<ScheduleModel> getSchedules() {
    final json = _prefs.getString(AppConstants.keySchedules);
    if (json == null) return _defaultSchedules();
    final list = jsonDecode(json) as List;
    return list.map((e) => ScheduleModel.fromMap(e)).toList();
  }

  // ── Notes ─────────────────────────────────────────────
  static Future<void> saveNotes(List<NoteModel> notes) async {
    final list = notes.map((n) => n.toMap()).toList();
    await _prefs.setString(AppConstants.keyNotes, jsonEncode(list));
  }

  static List<NoteModel> getNotes() {
    final json = _prefs.getString(AppConstants.keyNotes);
    if (json == null) return _defaultNotes();
    final list = jsonDecode(json) as List;
    return list.map((e) => NoteModel.fromMap(e)).toList();
  }

  // ── Notifications ─────────────────────────────────────
  static Future<void> saveNotifications(List<NotificationModel> items) async {
    final list = items.map((n) => n.toMap()).toList();
    await _prefs.setString(AppConstants.keyNotifications, jsonEncode(list));
  }

  static List<NotificationModel> getNotifications() {
    final json = _prefs.getString(AppConstants.keyNotifications);
    if (json == null) return _defaultNotifications();
    final list = jsonDecode(json) as List;
    return list.map((e) => NotificationModel.fromMap(e)).toList();
  }

  // ── Chat History ──────────────────────────────────────
  static Future<void> saveChatHistory(List<ChatMessage> messages) async {
    final list = messages.map((m) => m.toMap()).toList();
    await _prefs.setString(AppConstants.keyChatHistory, jsonEncode(list));
  }

  static List<ChatMessage> getChatHistory() {
    final json = _prefs.getString(AppConstants.keyChatHistory);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => ChatMessage.fromMap(e)).toList();
  }

  // ── Default seed data ─────────────────────────────────
  static List<ScheduleModel> _defaultSchedules() => [
        ScheduleModel(id: '1', subject: 'Mathematics', instructor: 'Dr. Ahmed', room: 'Room 101', startTime: '9:00 AM', endTime: '10:30 AM', dayIndex: 0, colorIndex: 0),
        ScheduleModel(id: '2', subject: 'Physics', instructor: 'Prof. Sara', room: 'Lab 2', startTime: '11:00 AM', endTime: '12:30 PM', dayIndex: 0, colorIndex: 2),
        ScheduleModel(id: '3', subject: 'Computer Science', instructor: 'Dr. Ali', room: 'Room 301', startTime: '2:00 PM', endTime: '3:30 PM', dayIndex: 0, colorIndex: 4),
        ScheduleModel(id: '4', subject: 'English', instructor: 'Ms. Nora', room: 'Room 205', startTime: '9:00 AM', endTime: '10:30 AM', dayIndex: 1, colorIndex: 5),
        ScheduleModel(id: '5', subject: 'Chemistry', instructor: 'Dr. Khalid', room: 'Lab 1', startTime: '1:00 PM', endTime: '2:30 PM', dayIndex: 1, colorIndex: 1),
        ScheduleModel(id: '6', subject: 'Mathematics', instructor: 'Dr. Ahmed', room: 'Room 101', startTime: '9:00 AM', endTime: '10:30 AM', dayIndex: 2, colorIndex: 0),
        ScheduleModel(id: '7', subject: 'Computer Science', instructor: 'Dr. Ali', room: 'Room 301', startTime: '11:00 AM', endTime: '12:30 PM', dayIndex: 3, colorIndex: 4),
      ];

  static List<NoteModel> _defaultNotes() => [
        NoteModel(id: '1', title: 'Data Structures - Lecture 3', subject: 'Computer Science', content: 'Binary trees are hierarchical data structures where each node has at most two children. The left child contains values less than the parent, and the right child contains values greater than the parent.\n\nKey operations:\n• Insert: O(log n) average\n• Search: O(log n) average\n• Delete: O(log n) average\n\nBalanced BSTs like AVL trees maintain O(log n) for all operations.', type: NoteType.text, createdAt: DateTime.now().subtract(const Duration(days: 2)), uploadedBy: 'Dr. Ali'),
        NoteModel(id: '2', title: 'Newton\'s Laws of Motion', subject: 'Physics', content: '1st Law: An object at rest stays at rest unless acted upon by a force.\n\n2nd Law: F = ma (Force equals mass times acceleration)\n\n3rd Law: For every action, there is an equal and opposite reaction.\n\nApplications:\n• Rocket propulsion (3rd law)\n• Car braking systems (1st law)\n• Weight calculation (2nd law)', type: NoteType.text, createdAt: DateTime.now().subtract(const Duration(days: 5)), uploadedBy: 'Prof. Sara'),
        NoteModel(id: '3', title: 'Calculus - Integration Basics', subject: 'Mathematics', content: 'Integration is the reverse process of differentiation.\n\nBasic rules:\n• ∫xⁿ dx = xⁿ⁺¹/(n+1) + C\n• ∫eˣ dx = eˣ + C\n• ∫sin(x) dx = -cos(x) + C\n\nDefinite integrals give the area under a curve between two points.', type: NoteType.text, createdAt: DateTime.now().subtract(const Duration(days: 1)), uploadedBy: 'Dr. Ahmed'),
      ];

  static List<NotificationModel> _defaultNotifications() => [
        NotificationModel(id: '1', title: 'Assignment Due Tomorrow', body: 'Your Computer Science assignment on Binary Trees is due tomorrow at 11:59 PM.', category: NotificationCategory.academic, createdAt: DateTime.now().subtract(const Duration(hours: 2))),
        NotificationModel(id: '2', title: 'Class Reminder', body: 'Mathematics class starts in 15 minutes. Room 101.', category: NotificationCategory.academic, createdAt: DateTime.now().subtract(const Duration(hours: 5)), isRead: true),
        NotificationModel(id: '3', title: 'New Note Shared', body: 'Prof. Sara shared new notes for Physics: "Wave Mechanics Chapter 4"', category: NotificationCategory.academic, createdAt: DateTime.now().subtract(const Duration(days: 1))),
        NotificationModel(id: '4', title: 'System Update', body: 'Smart Campus app has been updated with new features. Check out the AI Assistant!', category: NotificationCategory.system, createdAt: DateTime.now().subtract(const Duration(days: 2)), isRead: true),
      ];
}
