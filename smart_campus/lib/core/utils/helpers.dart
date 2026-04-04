import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Helpers {
  /// Returns greeting based on current hour
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  /// Format time from TimeOfDay
  static String formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  /// Format DateTime to readable string
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  /// Format DateTime to time string
  static String formatDateTime(DateTime date) {
    return DateFormat('hh:mm a').format(date);
  }

  /// Get day name from index (0 = Monday)
  static String getDayName(int index) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[index % 7];
  }

  /// Get current day index (0 = Monday)
  static int getCurrentDayIndex() {
    return DateTime.now().weekday - 1; // weekday: 1=Mon, 7=Sun
  }

  /// Check if a class is currently ongoing
  static bool isClassOngoing(String startTime, String endTime) {
    try {
      final now = TimeOfDay.now();
      final start = _parseTime(startTime);
      final end = _parseTime(endTime);
      final nowMinutes = now.hour * 60 + now.minute;
      final startMinutes = start.hour * 60 + start.minute;
      final endMinutes = end.hour * 60 + end.minute;
      return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
    } catch (_) {
      return false;
    }
  }

  static TimeOfDay _parseTime(String time) {
    // Expects format "HH:MM AM/PM"
    final parts = time.split(' ');
    final timeParts = parts[0].split(':');
    int hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);
    if (parts.length > 1) {
      if (parts[1] == 'PM' && hour != 12) hour += 12;
      if (parts[1] == 'AM' && hour == 12) hour = 0;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  /// Get AI response based on user input
  static String getAIResponse(String input) {
    final lower = input.toLowerCase();
    if (lower.contains('next class') || lower.contains('next lecture')) {
      return 'Your next class is Mathematics at 2:00 PM in Room 301. Don\'t forget to bring your calculator! 📚';
    }
    if (lower.contains('schedule') || lower.contains('timetable')) {
      return 'Here\'s your schedule for today:\n• 9:00 AM - Mathematics (Room 101)\n• 11:00 AM - Physics (Lab 2)\n• 2:00 PM - Computer Science (Room 301)\n\nYou have 3 classes today. Good luck! 💪';
    }
    if (lower.contains('note') || lower.contains('notes')) {
      return 'You have notes saved in your library. Head to the Notes section to view, search, or download them. 📝';
    }
    if (lower.contains('summarize') || lower.contains('summary')) {
      return 'Sure! To summarize a note, go to Notes → select a note → tap "Summarize". I\'ll give you a quick overview. ✨';
    }
    if (lower.contains('hello') || lower.contains('hi') || lower.contains('hey')) {
      return 'Hey there! 👋 I\'m your Smart Campus Assistant. I can help with schedules, notes, reminders, and more. What do you need?';
    }
    if (lower.contains('help') || lower.contains('what can you do')) {
      return 'Here\'s what I can help with:\n\n📅 Schedule - "When is my next class?"\n📝 Notes - "Show my notes"\n🔔 Reminders - "Remind me about Physics"\n📊 Grades - "How am I doing?"\n\nJust ask naturally!';
    }
    if (lower.contains('remind') || lower.contains('reminder')) {
      return 'Reminders are set automatically for your classes! You\'ll get a notification 15 minutes before each class. 🔔';
    }
    if (lower.contains('grade') || lower.contains('marks')) {
      return 'Grade tracking is coming soon! For now, check with your professors or the student portal. 📊';
    }
    if (lower.contains('weather')) {
      return 'I don\'t have weather data right now, but you can check your phone\'s weather app. Stay prepared! ☀️';
    }
    return 'That\'s interesting! I\'m still learning, but I\'m getting smarter every day. Try asking about your schedule, notes, or classes. 🤖';
  }

  /// Truncate text with ellipsis
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
}
