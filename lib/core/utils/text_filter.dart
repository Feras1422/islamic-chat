import 'dart:core';

/// Utility class for filtering repetitive text using regex
class TextFilter {
  /// Normalize text by removing punctuation, extra spaces, and converting to lowercase
  static String _normalizeText(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[؟?!،,.\s]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Check if two texts are too similar (repetitive) using regex
  /// Returns true if texts are considered duplicates
  static bool _isRepetitive(String text1, String text2) {
    final normalized1 = _normalizeText(text1);
    final normalized2 = _normalizeText(text2);
    
    // Exact match after normalization
    if (normalized1 == normalized2) {
      return true;
    }
    
    // Check if one text contains the other (with at least 80% similarity)
    if (normalized1.length > 10 && normalized2.length > 10) {
      final shorter = normalized1.length < normalized2.length ? normalized1 : normalized2;
      final longer = normalized1.length < normalized2.length ? normalized2 : normalized1;
      
      // If shorter text is 80%+ of longer text and is contained in it
      if (shorter.length >= longer.length * 0.8 && longer.contains(shorter)) {
        return true;
      }
    }
    
    // Check for repeated phrases (3+ consecutive words repeated)
    final words1 = normalized1.split(' ').where((w) => w.length >= 3).toList();
    final words2 = normalized2.split(' ').where((w) => w.length >= 3).toList();
    
    if (words1.length >= 3 && words2.length >= 3) {
      // Check for 3+ consecutive matching words
      for (int i = 0; i <= words1.length - 3; i++) {
        final phrase = words1.sublist(i, i + 3).join(' ');
        if (normalized2.contains(phrase)) {
          return true;
        }
      }
    }
    
    return false;
  }

  /// Filter out repetitive items from a list based on a text extractor function
  static List<T> filterRepetitive<T>(
    List<T> items,
    String Function(T) textExtractor,
  ) {
    if (items.isEmpty) return items;
    
    final filtered = <T>[];
    final seenTexts = <String>[];
    
    for (final item in items) {
      final text = textExtractor(item);
      final normalized = _normalizeText(text);
      
      bool isDuplicate = false;
      for (final seenText in seenTexts) {
        if (_isRepetitive(normalized, seenText)) {
          isDuplicate = true;
          break;
        }
      }
      
      if (!isDuplicate) {
        filtered.add(item);
        seenTexts.add(normalized);
      }
    }
    
    return filtered;
  }
}





