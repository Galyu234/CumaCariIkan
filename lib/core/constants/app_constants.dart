class AppConstants {
  AppConstants._();

  // # bagian konfigurasi API key Gemini dan info aplikasi
  // Gemini AI Key disuntikkan saat runtime/build via: --dart-define=GEMINI_API_KEY=KEY_ANDA
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  // App Info
  static const String appName = 'CumaCariIkan';
  static const String appTagline = 'Kenali Ikan, Jelajahi Keanekaragaman';
  static const String appVersion = '1.0.0';

  // UI Constants
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXLarge = 20.0;
  static const double borderRadiusRound = 100.0;

  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;

  static const double iconSizeSmall = 20.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;

  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;

  // Animation Durations
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  // Splash Screen
  static const Duration splashDuration = Duration(seconds: 3);

  // Image
  static const int maxImageWidth = 1024;
  static const int maxImageHeight = 1024;
  static const int imageQuality = 85;
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5 MB

  // # bagian konfigurasi koleksi Firestore dan Storage
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String scansCollection = 'scans';
  static const String albumsCollection = 'albums';
  static const String albumItemsCollection = 'items';
  static const String fishSpeciesCollection = 'fish_species';

  // Firebase Storage Paths
  static const String profileImagePath = 'users/{uid}/profile/profile.jpg';
  static const String scanImagePath = 'users/{uid}/scans/{scanId}.jpg';

  // # bagian konstanta habitat dan status identifikasi
  // Habitat Types
  static const String habitatFreshwater = 'Freshwater';
  static const String habitatSaltwater = 'Saltwater';
  static const String habitatBrackish = 'Brackish';

  static const Map<String, String> habitatLabels = {
    habitatFreshwater: 'Air Tawar',
    habitatSaltwater: 'Air Laut',
    habitatBrackish: 'Air Payau',
  };

  // Scan Status
  static const String statusFishIdentified = 'FISH_IDENTIFIED';
  static const String statusUncertain = 'UNCERTAIN';
  static const String statusNotFish = 'NOT_FISH';

  // Error Types
  static const String errorNetwork = 'NETWORK_ERROR';
  static const String errorAiService = 'AI_SERVICE_ERROR';
  static const String errorInvalidResponse = 'INVALID_RESPONSE';
  static const String errorImage = 'IMAGE_ERROR';

  // Default Album Names
  static const String albumAllCollection = 'Semua Koleksi';
  static const String albumFreshwater = 'Ikan Air Tawar';
  static const String albumSaltwater = 'Ikan Air Laut';
  static const String albumBrackish = 'Ikan Air Payau';
  static const String albumFavorites = 'Favorit';

  // Confidence Levels
  static const String confidenceHigh = 'high';
  static const String confidenceMedium = 'medium';
  static const String confidenceLow = 'low';

  static const Map<String, String> confidenceLabels = {
    confidenceHigh: 'Tinggi',
    confidenceMedium: 'Sedang',
    confidenceLow: 'Rendah',
  };
}

