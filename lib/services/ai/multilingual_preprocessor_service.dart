import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:logger/logger.dart';
import 'dart:convert';
import '../../core/constants/app_constants.dart';
import '../../data/models/multilingual_text.dart';

// معالجة النصوص متعددة اللغات: اكتشاف اللغة والترجمة للإنجليزية للبحث الدلالي
class MultilingualPreprocessorService {
  static final MultilingualPreprocessorService _instance = 
      MultilingualPreprocessorService._internal();
  factory MultilingualPreprocessorService() => _instance;
  MultilingualPreprocessorService._internal();

  final Logger _logger = Logger();
  GenerativeModel? _model;

  void initialize() {
    try {
      _model = GenerativeModel(
        model: 'gemini-2.0-flash-lite',
        apiKey: AppConstants.geminiApiKey,
        generationConfig: GenerationConfig(
          temperature: 0.0,
          maxOutputTokens: 200,
          topP: 0.8,
          topK: 40,
        ),
        safetySettings: [
          SafetySetting(HarmCategory.harassment, HarmBlockThreshold.medium),
          SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.medium),
          SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.medium),
          SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.medium),
        ],
      );
      _logger.i('Multilingual preprocessor service initialized successfully');
    } catch (e) {
      _logger.e('Failed to initialize multilingual preprocessor: $e');
      rethrow;
    }
  }

  // معالجة النص متعدد اللغات: اكتشاف اللغة وتحديدها، ثم ترجمة النص للإنجليزية
  // يتم استخدام Gemini AI لاكتشاف اللغة وترجمة النص
  // النتيجة: MultilingualText يحتوي على اللغة المكتشفة، النص الأصلي، والنص المترجم
  // إذا فشلت العملية، يتم افتراض أن النص إنجليزي وإرجاع النص الأصلي
  Future<MultilingualText> preprocessText(String text) async {
    if (_model == null) {
      throw Exception('Multilingual preprocessor service not initialized');
    }

    if (text.isEmpty) {
      return MultilingualText(
        detectedLanguage: 'English',
        originalText: text,
        englishText: text,
      );
    }

    try {
      final prompt = _buildPreprocessPrompt(text);
      final content = [Content.text(prompt)];
      
      final response = await _model!.generateContent(content);
      
      if (response.text != null && response.text!.isNotEmpty) {
        return _parsePreprocessorResponse(response.text!, text);
      } else {
        throw Exception('No valid response from Gemini AI');
      }
    } catch (e) {
      _logger.e('Error preprocessing text with Gemini AI: $e');
      return MultilingualText(
        detectedLanguage: 'English',
        originalText: text,
        englishText: text,
      );
    }
  }

  Future<List<MultilingualText>> preprocessBatch(List<String> texts) async {
    final results = <MultilingualText>[];
    for (final text in texts) {
      try {
        final result = await preprocessText(text);
        results.add(result);
      } catch (e) {
        _logger.e('Error preprocessing text in batch: $e');
        results.add(MultilingualText(
          detectedLanguage: 'English',
          originalText: text,
          englishText: text,
        ));
      }
    }
    return results;
  }

  String _buildPreprocessPrompt(String text) {
    return '''
You are a multilingual text preprocessor for a semantic search system.

Your purpose is to standardize user input or stored data for accurate AI embeddings and vector search.

Supported languages: Arabic, Urdu, and English.

Follow these rules carefully:
1. Detect the language of the input text. (Arabic | Urdu | English)
2. If the text is not English, translate it into clear, natural English while keeping the original meaning.
3. Do not add any commentary or notes.
4. Output a valid JSON object in the following format:
{
  "detected_language": "Arabic | Urdu | English",
  "original_text": "<the exact original text>",
  "english_text": "<clean translated English text>"
}

Input:
$text
''';
  }

  MultilingualText _parsePreprocessorResponse(String response, String originalText) {
    try {
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(response);
      
      if (jsonMatch != null) {
        final jsonString = jsonMatch.group(0)!;
        final jsonData = json.decode(jsonString) as Map<String, dynamic>;
        
        return MultilingualText.fromJson(jsonData);
      } else {
        _logger.w('No JSON found in response, attempting fallback parsing');
        return _parseFallbackResponse(response, originalText);
      }
    } catch (e) {
      _logger.e('Error parsing preprocessor response: $e');
      return _parseFallbackResponse(response, originalText);
    }
  }

  MultilingualText _parseFallbackResponse(String response, String originalText) {
    String detectedLanguage = 'English';
    
    if (response.toLowerCase().contains('arabic')) {
      detectedLanguage = 'Arabic';
    } else if (response.toLowerCase().contains('urdu')) {
      detectedLanguage = 'Urdu';
    }
    
    final englishMatch = RegExp(r'"english_text":\s*"([^"]*)"').firstMatch(response);
    String englishText = englishMatch != null 
        ? englishMatch.group(1)! 
        : originalText;
    
    return MultilingualText(
      detectedLanguage: detectedLanguage,
      originalText: originalText,
      englishText: englishText,
    );
  }

  Future<String> translateToLanguage(String text, String targetLanguage) async {
    if (_model == null) {
      throw Exception('Multilingual preprocessor service not initialized');
    }

    if (text.isEmpty) {
      return text;
    }

    final languageMap = {
      'ar': 'Arabic',
      'ur': 'Urdu',
      'en': 'English',
      'de': 'German',
      'fr': 'French',
      'es': 'Spanish',
      'zh': 'Chinese',
    };
    
    final targetLangName = languageMap[targetLanguage] ?? targetLanguage;

    try {
      final prompt = '''
Translate the following text to $targetLangName. 
Return only the translated text, no explanations, no JSON, just the translation.

Text to translate:
$text
''';
      
      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);
      
      if (response.text != null && response.text!.isNotEmpty) {
        String translated = response.text!.trim();
        translated = translated.replaceAll(RegExp(r'```[a-z]*\n?'), '');
        translated = translated.replaceAll('```', '');
        return translated.trim();
      } else {
        throw Exception('No valid response from Gemini AI');
      }
    } catch (e) {
      _logger.e('Error translating text to $targetLangName: $e');
      // Fallback: return original text if translation fails
      return text;
    }
  }
}

