class AppConstants {
  // Storage keys
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserData = 'user_data';
  static const String keyDarkMode = 'dark_mode';
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keySchedules = 'schedules';
  static const String keyNotes = 'notes';
  static const String keyNotifications = 'notifications';
  static const String keyChatHistory = 'chat_history';

  // Route names
  static const String routeOnboarding = '/onboarding';
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeHome = '/home';
  static const String routeSchedule = '/schedule';
  static const String routeNotes = '/notes';
  static const String routeNotifications = '/notifications';
  static const String routeAssistant = '/assistant';
  static const String routeProfile = '/profile';

  // Days of week
  static const List<String> weekDays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];

  static const List<String> weekDaysShort = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  // Subject colors (index maps to color)
  static const List<int> subjectColors = [
    0xFF2563EB, // Blue
    0xFF22C55E, // Green
    0xFFF59E0B, // Amber
    0xFFEF4444, // Red
    0xFF8B5CF6, // Purple
    0xFF06B6D4, // Cyan
    0xFFEC4899, // Pink
    0xFF14B8A6, // Teal
  ];

  // AI mock responses
  static const Map<String, String> aiResponses = {
    'next class': 'Your next class is Mathematics at 2:00 PM in Room 301.',
    'schedule': 'Here\'s your schedule for today: Math at 9AM, Physics at 11AM, CS at 2PM.',
    'notes': 'You have 5 notes saved. The latest one is "Data Structures - Lecture 3".',
    'summarize': 'I can summarize notes for you! Please share the note content and I\'ll give you a concise summary.',
    'help': 'I can help you with:\n• Checking your schedule\n• Finding notes\n• Setting reminders\n• Answering campus questions',
    'hello': 'Hey there! 👋 I\'m your Smart Campus Assistant. How can I help you today?',
    'hi': 'Hi! 😊 Ready to help you navigate campus life. What do you need?',
    'default': 'That\'s a great question! I\'m still learning, but I can help with schedules, notes, and campus info. Try asking about your next class or notes!',
  };
}
