// Core constants for BizMitra mobile application

class AppConstants {
  static const String appName = 'BizMitra';
  static const String appTagline = 'Just speak. BizMitra manages your business.';
  static const String appVersion = '1.0.0';

  // Currency
  static const String currencySymbol = '₹';
  static const String defaultCurrency = 'INR';

  // Supported Languages
  static const String langEnglish = 'en';
  static const String langHindi = 'hi';
  static const String langGujarati = 'gu';

  // Language Display Names
  static const Map<String, String> supportedLanguages = {
    langEnglish: 'English',
    langHindi: 'हिंदी (Hindi)',
    langGujarati: 'ગુજરાતી (Gujarati)',
  };

  // Business Categories
  static const List<String> businessCategories = [
    'Kirana / Grocery',
    'Clothing & Garments',
    'Pharmacy / Medical',
    'Electronics & Mobile',
    'Restaurant & Cafe',
    'Hardware & Sanitary',
    'Stationery & Books',
    'Footwear',
    'Jewellery',
    'Other Retail / Wholesale',
  ];

  // Storage Keys
  static const String keyAuthToken = 'auth_token';
  static const String keyUser = 'user_profile';
  static const String keyBusiness = 'business_profile';
  static const String keyLanguage = 'selected_language';
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyThemeMode = 'theme_mode';
}

class ApiEndpoints {
  static const String baseUrl = 'https://api.bizmitra.in/api/v1'; // Production Django backend URL placeholder

  // Auth
  static const String login = '/auth/login/';
  static const String verifyOtp = '/auth/verify-otp/';
  static const String register = '/auth/register/';
  static const String profile = '/auth/profile/';

  // Business
  static const String businessSetup = '/business/setup/';
  static const String businessDetails = '/business/details/';

  // Sales
  static const String sales = '/sales/';
  static const String saleDetail = '/sales/{id}/';

  // Inventory
  static const String products = '/inventory/products/';
  static const String productStock = '/inventory/products/{id}/stock/';

  // Customers & Khata
  static const String customers = '/customers/';
  static const String customerPayments = '/customers/{id}/payments/';

  // Expenses
  static const String expenses = '/expenses/';

  // AI & Voice
  static const String voiceProcess = '/ai/voice/process/';
  static const String aiQuery = '/ai/chat/query/';
  static const String aiRecommendations = '/ai/recommendations/';

  // OCR
  static const String ocrScan = '/ocr/scan-bill/';
}
