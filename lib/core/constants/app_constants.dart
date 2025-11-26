import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  // Helper method to safely get environment variable
  static String? _getEnv(String key) {
    try {
      // Check if dotenv is loaded by checking if env map is accessible
      final value = dotenv.env[key];
      return value?.isNotEmpty == true ? value : null;
    } catch (e) {
      // dotenv not loaded or error accessing it
      return null;
    }
  }
  // App Information
  static const String appName = 'Islamic Chatbot';
  static const String appVersion = '1.0.0';
  
  // API Configuration
  // Load from environment variables, fallback to hardcoded values for development
  // Note: These should be moved to .env file in production for security
  static String get supabaseUrl {
    return _getEnv('SUPABASE_URL') ?? 'https://bfczhqbesxbtyiqhlnxe.supabase.co';
  }
  
  static String get supabaseAnonKey {
    return _getEnv('SUPABASE_ANON_KEY') ?? 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJmY3pocWJlc3hidHlpcWhsbnhlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAyMDM4MzUsImV4cCI6MjA3NTc3OTgzNX0.6pV_FHyVUl0GIdnEPyBx_kLpYOE3zCkMSybILb7uxtQ';
  }

  // Gemini API key from Google AI Studio
  static String get geminiApiKey {
    return _getEnv('GEMINI_API_KEY') ?? 'AIzaSyAXCnC9_eZ3ww1xnZr5CBuv0fTvzQGDKyg';
  }
  static const String geminiBaseUrl = 'https://generativelanguage.googleapis.com';
  
  // Database Configuration
  static const String databaseName = 'islamic_chatbot.db';
  static const int databaseVersion = 1;
  
  // Theme Colors
  static const int primaryColorValue = 0xFF2E7D32; // Green
  static const int accentColorValue = 0xFF43A047;   // Light Green
  static const int surfaceColorValue = 0xFFEEF3EF;  // Light Surface
  static const int textColorValue = 0xFF121212;      // Dark Text
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // Supported Languages
  static const List<Locale> supportedLocales = [
    Locale('ar', 'SA'), // Arabic
    Locale('en', 'US'), // English
    Locale('ur', 'PK'), // Urdu
    Locale('de', 'DE'), // German
    Locale('fr', 'FR'), // French
    Locale('es', 'ES'), // Spanish
    Locale('zh', 'CN'), // Chinese
  ];
  
  // Default Language (will detect device language if available)
  static const Locale defaultLocale = Locale('ar', 'SA');
  
  // Cache Keys
  static const String userCacheKey = 'user_cache';
  static const String themeCacheKey = 'theme_cache';
  static const String languageCacheKey = 'language_cache';
  static const String faqCacheKey = 'faq_cache';
  static const String scholarsCacheKey = 'scholars_cache';
  
  // Cache TTL (Time To Live) in seconds
  static const int faqCacheTTL = 300;      // 5 minutes
  static const int scholarsCacheTTL = 600; // 10 minutes
  static const int userCacheTTL = 60;      // 1 minute
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 128;
  static const int minNameLength = 2;
  static const int maxNameLength = 100;
  
  // AI Configuration
  static const double minConfidenceThreshold = 0.7;
  static const double mediumConfidenceThreshold = 0.5;
  static const int maxTokens = 700;
  static const double temperature = 0.2;
  
  // Error Messages
  static const String networkErrorMessage = 'Network error. Please check your connection.';
  static const String unknownErrorMessage = 'An unknown error occurred.';
  static const String authErrorMessage = 'Authentication failed. Please try again.';
  
  // Success Messages
  static const String loginSuccessMessage = 'Welcome back!';
  static const String signupSuccessMessage = 'Account created successfully!';
  static const String logoutSuccessMessage = 'Logged out successfully.';
  static const String saveSuccessMessage = 'Saved successfully!';
}
