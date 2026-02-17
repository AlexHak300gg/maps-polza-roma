class AppConstants {
  // Database
  static const String databaseName = 'eco_point.db';
  static const int databaseVersion = 1;

  // Navigation
  static const String initialRoute = '/login';
  
  // Recycle point types
  static const List<String> recyclePointTypes = [
    'Пластик',
    'Стекло', 
    'Металл',
    'Бумага',
    'Текстиль',
    'Электроника',
    'Батарейки',
    'Опасные отходы',
  ];

  static const Map<String, String> recyclePointTypeIcons = {
    'Пластик': '♻️',
    'Стекло': '🍼',
    'Металл': '🔩',
    'Бумага': '📄',
    'Текстиль': '👕',
    'Электроника': '💻',
    'Батарейки': '🔋',
    'Опасные отходы': '☢️',
  };

  // Default location (Ижевск, Удмуртская Республика)
  static const double defaultLatitude = 56.8528;
  static const double defaultLongitude = 53.2065;
  static const double defaultZoom = 10.0;

  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  static const int maxEmailLength = 100;
  static const int maxPhoneLength = 20;

  // Shared preferences keys
  static const String isLoggedInKey = 'is_logged_in';
  static const String userEmailKey = 'user_email';
  static const String userNameKey = 'user_name';

  // Notification IDs
  static const int noteReminderId = 1000;
}