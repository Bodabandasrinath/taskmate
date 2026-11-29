class AppConstants {
  static const String appName = 'TaskMate';
  static const String appTagline = 'Smart Task Management for Gig Workers';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String keyIsFirstTime = 'is_first_time';
  static const String keyAuthToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyUserName = 'user_name';
  static const String keyThemeMode = 'theme_mode';

  // Firestore Collections
  static const String collectionUsers = 'users';
  static const String collectionTasks = 'tasks';

  // Animation Durations
  static const Duration splashDuration = Duration(milliseconds: 2200);
  static const Duration animationDuration = Duration(milliseconds: 300);
}
