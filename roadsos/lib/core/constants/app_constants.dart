// ============================================================
// RoadSoS — Core App Constants
// Member 1: Lead Dev | Flutter App Architecture
// ============================================================

class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'RoadSoS';
  static const String appTagline = 'Every second counts.';
  static const String appVersion = '1.0.0';

  // Emergency Numbers (India)
  static const String ambulanceNumber = '108';
  static const String policeNumber = '100';
  static const String fireNumber = '101';
  static const String nationalEmergency = '112';

  // Google Maps / Places API
  // TODO: Replace with your actual API key from Google Cloud Console
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';

  // Firebase Collection Names
  static const String usersCollection = 'users';
  static const String incidentsCollection = 'incidents';

  // Local Storage Keys
  static const String keyEmergencyContacts = 'emergency_contacts';
  static const String keySmsEnabled = 'sms_enabled';
  static const String keyWhatsAppEnabled = 'whatsapp_enabled';
  static const String keyUserName = 'user_name';
  static const String keyLanguage = 'language';
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keyOfflineFirstAidData = 'offline_first_aid_data';

  // Location Settings
  static const double hospitalSearchRadiusKm = 10.0;
  static const int locationTimeoutSeconds = 10;
  static const int maxEmergencyContacts = 3;

  // Google Places API Types
  static const List<String> hospitalPlaceTypes = ['hospital'];
  static const List<String> policePlaceTypes = ['police'];
  static const List<String> fireStationPlaceTypes = ['fire_station'];

  // Chatbot Settings
  static const int totalChatbotQuestions = 8;

  // SOS Settings
  static const int sosCountdownSeconds = 3; // 3-second confirm before fire
  static const int alertRetryCount = 3;

  // SMS Template
  static const String smsTemplateOnline =
      '🚨 EMERGENCY ALERT — {name} needs help!\n\n'
      '📍 Location: {mapsLink}\n'
      '🕐 Time: {time}\n'
      '🏥 Severity: {severity}\n\n'
      'First Aid Summary: {summary}\n\n'
      'Sent via RoadSoS Emergency App';

  static const String smsTemplateOffline =
      '🚨 EMERGENCY ALERT — {name} needs help!\n\n'
      '📍 GPS: Lat {lat}, Lng {lng}\n'
      '🗺 Maps: https://maps.google.com/?q={lat},{lng}\n'
      '🕐 Time: {time}\n\n'
      'No internet — offline mode. Call 108 immediately.\n'
      'Sent via RoadSoS Emergency App';

  // First Aid Categories
  static const List<String> firstAidCategories = [
    'unconscious_victim',
    'bleeding',
    'fractures',
    'burns',
    'choking',
    'cardiac_arrest',
    'shock',
    'spinal_injury',
  ];

  // Severity Levels
  static const String severityCritical = 'CRITICAL';
  static const String severityModerate = 'MODERATE';
  static const String severityLow = 'LOW';

  // Supported Languages
  static const List<Map<String, String>> supportedLanguages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'hi', 'name': 'हिंदी'},
  ];

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
  static const Duration sosCountdownAnimation = Duration(seconds: 1);
}
