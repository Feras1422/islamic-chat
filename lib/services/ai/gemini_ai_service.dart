import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../core/constants/app_constants.dart';

class GeminiAIService {
  static final GeminiAIService _instance = GeminiAIService._internal();
  factory GeminiAIService() => _instance;
  GeminiAIService._internal();

  final Dio _dio = Dio();
  final Logger _logger = Logger();

  void initialize() {
    _dio.options.baseUrl = AppConstants.geminiBaseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (object) => _logger.d(object),
    ));
    
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        options.queryParameters['key'] = AppConstants.geminiApiKey;
        handler.next(options);
      },
      onError: (error, handler) {
        _logger.e('Gemini AI Error: ${error.message}');
        handler.next(error);
      },
    ));
  }

  Future<String> askQuestion(String question, {String language = 'ar'}) async {
    try {
      final systemPrompt = _buildSystemPrompt(language);
      
      final response = await _dio.post(
        '/v1beta/models/gemini-1.5-flash-latest:generateContent',
        data: {
          'contents': [
            {
              'parts': [
                {'text': systemPrompt},
                {'text': question}
              ]
            }
          ],
          'generationConfig': {
            'temperature': AppConstants.temperature,
            'maxOutputTokens': AppConstants.maxTokens,
            'topP': 0.8,
            'topK': 40,
          },
          'safetySettings': [
            {
              'category': 'HARM_CATEGORY_HARASSMENT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_HATE_SPEECH',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_SEXUALLY_EXPLICIT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_DANGEROUS_CONTENT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            }
          ]
        },
      );

      if (response.data['candidates'] != null && 
          response.data['candidates'].isNotEmpty &&
          response.data['candidates'][0]['content'] != null &&
          response.data['candidates'][0]['content']['parts'] != null &&
          response.data['candidates'][0]['content']['parts'].isNotEmpty) {
        
        return response.data['candidates'][0]['content']['parts'][0]['text'] as String;
      } else {
        throw Exception('No valid response from Gemini AI');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> searchFAQsWithAI(
    String query, 
    List<Map<String, dynamic>> faqs,
    {String language = 'ar'}
  ) async {
    try {
      final searchPrompt = _buildFAQSearchPrompt(query, faqs, language);
      
      final response = await _dio.post(
        '/v1beta/models/gemini-1.5-flash-latest:generateContent',
        data: {
          'contents': [
            {
              'parts': [
                {'text': searchPrompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.1,
            'maxOutputTokens': 1000,
            'topP': 0.8,
            'topK': 40,
          },
          'safetySettings': [
            {
              'category': 'HARM_CATEGORY_HARASSMENT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_HATE_SPEECH',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_SEXUALLY_EXPLICIT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_DANGEROUS_CONTENT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            }
          ]
        },
      );

      if (response.data['candidates'] != null && 
          response.data['candidates'].isNotEmpty &&
          response.data['candidates'][0]['content'] != null &&
          response.data['candidates'][0]['content']['parts'] != null &&
          response.data['candidates'][0]['content']['parts'].isNotEmpty) {
        
        final resultText = response.data['candidates'][0]['content']['parts'][0]['text'] as String;
        return _parseFAQSearchResults(resultText, faqs);
      } else {
        throw Exception('No valid response from Gemini AI');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> summarizeAnswer(String answer, {String language = 'ar'}) async {
    try {
      final summarizePrompt = _buildSummarizePrompt(answer, language);
      
      final response = await _dio.post(
        '/v1beta/models/gemini-1.5-flash-latest:generateContent',
        data: {
          'contents': [
            {
              'parts': [
                {'text': summarizePrompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.2,
            'maxOutputTokens': 300,
            'topP': 0.8,
            'topK': 40,
          },
          'safetySettings': [
            {
              'category': 'HARM_CATEGORY_HARASSMENT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_HATE_SPEECH',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_SEXUALLY_EXPLICIT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_DANGEROUS_CONTENT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            }
          ]
        },
      );

      if (response.data['candidates'] != null && 
          response.data['candidates'].isNotEmpty &&
          response.data['candidates'][0]['content'] != null &&
          response.data['candidates'][0]['content']['parts'] != null &&
          response.data['candidates'][0]['content']['parts'].isNotEmpty) {
        
        return response.data['candidates'][0]['content']['parts'][0]['text'] as String;
      } else {
        throw Exception('No valid response from Gemini AI');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _buildSystemPrompt(String language) {
    if (language == 'ar') {
      return '''
أنت مساعد إسلامي متخصص. مهمتك هي الإجابة على الأسئلة الإسلامية بدقة ووضوح.

القواعد:
1. أجب باللغة العربية فقط
2. كن مختصراً وواضحاً
3. استشهد بالقرآن الكريم أو الحديث الشريف عند الحاجة
4. إذا لم تكن متأكداً من الإجابة، قل أنك غير متأكد ونصح بالاستشارة مع عالم مؤهل
5. تجنب الإجابات الطويلة، ركز على النقاط الأساسية
6. استخدم لغة بسيطة ومفهومة

أجب على السؤال التالي:
''';
    } else {
      return '''
You are an Islamic assistant. Your task is to answer Islamic questions accurately and clearly.

Rules:
1. Answer in English only
2. Be concise and clear
3. Cite Quran or authentic hadith when relevant
4. If uncertain, say you are not sure and suggest consulting a qualified scholar
5. Avoid long answers, focus on key points
6. Use simple and understandable language

Answer the following question:
''';
    }
  }

  String _buildFAQSearchPrompt(String query, List<Map<String, dynamic>> faqs, String language) {
    final faqList = faqs.map((faq) => 
      'ID: ${faq['id']}\nQ: ${faq['question']}\nA: ${faq['answer']}'
    ).join('\n\n');

    if (language == 'ar') {
      return '''
أنت مساعد للبحث الدلالي في الأسئلة الشائعة الإسلامية. مهمتك هي العثور على أفضل الأسئلة الشائعة المطابقة فقط - لا تقم بإنشاء إجابات جديدة.

قواعد مهمة:
- يجب عليك أن تجد من الأسئلة الشائعة الموجودة فقط
- لا تقم بإنشاء إجابات جديدة أو اختراع محتوى
- إذا لم تجد إجابات مناسبة، اكتب: NO_MATCH

السؤال: $query

الأسئلة الشائعة المتاحة:
$faqList

أعطني أفضل 3 أسئلة شائعة مرتبة حسب التطابق (مع درجة الثقة من 0.0 إلى 1.0) بالتنسيق التالي:
ID: [معرف السؤال] | CONFIDENCE: [درجة الثقة] | MATCH: [سبب التطابق]

إذا لم تجد إجابات مناسبة، اكتب: NO_MATCH
''';
    } else {
      return '''
You are an assistant for semantic search of Islamic FAQs. Your task is to find the best matching FAQs only - do NOT generate new answers.

Important rules:
- You must only find from existing FAQs
- DO NOT create new answers or invent content
- If no suitable matches found, write: NO_MATCH

Question: $query

Available FAQs:
$faqList

Give me the best 3 FAQs ranked by semantic match (with confidence score from 0.0 to 1.0) in this format:
ID: [FAQ ID] | CONFIDENCE: [confidence score] | MATCH: [reason for match]

If no suitable answers found, write: NO_MATCH
''';
    }
  }

  String _buildSummarizePrompt(String answer, String language) {
    if (language == 'ar') {
      return '''
أنت مساعد لتلخيص الإجابات الطويلة. مهمتك هي تلخيص الإجابة التالية بشكل مختصر وواضح مع الحفاظ على المعلومات المهمة.

الإجابة الأصلية:
$answer

أعطني تلخيصاً مختصراً (أقل من 100 كلمة) يركز على النقاط الأساسية:
''';
    } else {
      return '''
You are an assistant for summarizing long answers. Your task is to summarize the following answer concisely and clearly while preserving important information.

Original answer:
$answer

Give me a brief summary (less than 100 words) focusing on key points:
''';
    }
  }

  // تحليل نتائج البحث من Gemini AI وتحويلها إلى قائمة من FAQs مع درجات الثقة
  // التنسيق المتوقع: "ID: [رقم] | CONFIDENCE: [0.0-1.0] | MATCH: [سبب]"
  // ترجع أفضل 3 نتائج مرتبة حسب درجة الثقة (من الأعلى إلى الأدنى)
  List<Map<String, dynamic>> _parseFAQSearchResults(String resultText, List<Map<String, dynamic>> faqs) {
    final results = <Map<String, dynamic>>[];
    
    if (resultText.contains('NO_MATCH')) {
      return results;
    }

    final lines = resultText.split('\n');
    for (final line in lines) {
      if (line.contains('ID:') && line.contains('CONFIDENCE:')) {
        try {
          final idMatch = RegExp(r'ID:\s*(\d+)').firstMatch(line);
          final confidenceMatch = RegExp(r'CONFIDENCE:\s*([\d.]+)').firstMatch(line);
          
          if (idMatch != null && confidenceMatch != null) {
            final id = int.parse(idMatch.group(1)!);
            final confidence = double.parse(confidenceMatch.group(1)!);
            
            final faq = faqs.firstWhere(
              (f) => f['id'] == id,
              orElse: () => <String, dynamic>{},
            );
            
            if (faq.isNotEmpty) {
              results.add({
                'faq': faq,
                'confidence': confidence,
                'matched_text': line,
              });
            }
          }
        } catch (e) {
          _logger.w('Error parsing FAQ search result: $e');
        }
      }
    }

    results.sort((a, b) => (b['confidence'] as double).compareTo(a['confidence'] as double));
    
    return results.take(3).toList();
  }

  Exception _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Network timeout. Please check your connection.');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 400) {
          return Exception('Invalid request to Gemini AI');
        } else if (statusCode == 401) {
          return Exception('Invalid Gemini AI API key');
        } else if (statusCode == 429) {
          return Exception('Rate limit exceeded. Please try again later.');
        }
        return Exception('Gemini AI server error: $statusCode');
      case DioExceptionType.cancel:
        return Exception('Request cancelled');
      case DioExceptionType.connectionError:
        return Exception('Network error. Please check your connection.');
      default:
        return Exception('Unknown error occurred');
    }
  }
}



