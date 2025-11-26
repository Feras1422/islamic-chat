import 'dart:convert';

class MultilingualText {
  final String detectedLanguage;
  final String originalText;
  final String englishText;

  const MultilingualText({
    required this.detectedLanguage,
    required this.originalText,
    required this.englishText,
  });

  factory MultilingualText.fromJson(Map<String, dynamic> json) {
    return MultilingualText(
      detectedLanguage: json['detected_language'] as String,
      originalText: json['original_text'] as String,
      englishText: json['english_text'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'detected_language': detectedLanguage,
      'original_text': originalText,
      'english_text': englishText,
    };
  }

  String get languageCode {
    switch (detectedLanguage.toLowerCase()) {
      case 'arabic':
        return 'ar';
      case 'urdu':
        return 'ur';
      case 'english':
        return 'en';
      default:
        return 'en';
    }
  }

  bool get needsTranslation => detectedLanguage.toLowerCase() != 'english';

  bool get isArabic => detectedLanguage.toLowerCase() == 'arabic';

  bool get isUrdu => detectedLanguage.toLowerCase() == 'urdu';

  bool get isEnglish => detectedLanguage.toLowerCase() == 'english';

  @override
  String toString() {
    return 'MultilingualText(detectedLanguage: $detectedLanguage, originalText: $originalText, englishText: $englishText)';
  }

  MultilingualText copyWith({
    String? detectedLanguage,
    String? originalText,
    String? englishText,
  }) {
    return MultilingualText(
      detectedLanguage: detectedLanguage ?? this.detectedLanguage,
      originalText: originalText ?? this.originalText,
      englishText: englishText ?? this.englishText,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MultilingualText &&
        other.detectedLanguage == detectedLanguage &&
        other.originalText == originalText &&
        other.englishText == englishText;
  }

  @override
  int get hashCode {
    return detectedLanguage.hashCode ^
        originalText.hashCode ^
        englishText.hashCode;
  }
}

