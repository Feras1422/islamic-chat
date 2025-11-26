import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'dart:convert';
import '../../core/constants/app_constants.dart';
import '../../core/config/cache_config.dart';
import '../../core/models/pagination_model.dart';
import '../../data/models/user.dart';
import '../../data/models/faq.dart';
import '../../data/models/scholar.dart';
import '../../data/models/question.dart' show Question, ScholarAnswer, DeliveredAnswer, DeliveredAnswerSearchResult;
import '../../data/models/saved_answer.dart';
import '../ai/gemini_ai_service_v2.dart';
import '../ai/multilingual_preprocessor_service.dart';
import '../ai/gemini_embedding_service.dart' show GeminiEmbeddingService, EmbeddingVector;
import '../ai/vector_store.dart' show VectorStore, VectorSearchResult;
import '../../data/models/multilingual_text.dart';
import '../../core/utils/text_filter.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final Dio _dio = Dio();
  final Logger _logger = Logger();
  final GeminiAIServiceV2 _geminiAI = GeminiAIServiceV2();
  final MultilingualPreprocessorService _preprocessor = MultilingualPreprocessorService();
  final GeminiEmbeddingService _embeddingService = GeminiEmbeddingService();
  final VectorStore _vectorStore = VectorStore();
  CacheStore? _cacheStore;

  Future<void> initialize() async {
    if (AppConstants.supabaseUrl.isEmpty) {
      throw Exception('Supabase URL is not configured. Please check AppConstants.');
    }
    
    _dio.options.baseUrl = AppConstants.supabaseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    _dio.options.sendTimeout = const Duration(seconds: 30);
    _dio.options.followRedirects = true;
    _dio.options.validateStatus = (status) => status != null && status < 500;
    
    _dio.options.headers = {
      'apikey': AppConstants.supabaseAnonKey,
      'Content-Type': 'application/json',
    };
    
    try {
      _cacheStore = await CacheConfig.initializeStore();
      final cacheInterceptor = CacheConfig.createInterceptor(_cacheStore!);
      _dio.interceptors.add(cacheInterceptor);
      _logger.i('Cache interceptor initialized');
    } catch (e) {
      _logger.w('Failed to initialize cache: $e');
    }
    
    try {
      _geminiAI.initialize();
    } catch (e) {
      _logger.w('Failed to initialize Gemini AI service: $e');
      // Continue without Gemini AI - app can still function
    }
    
    try {
      _preprocessor.initialize();
    } catch (e) {
      _logger.w('Failed to initialize preprocessor: $e');
    }
    
    try {
      _embeddingService.initialize();
    } catch (e) {
      _logger.w('Failed to initialize embedding service: $e');
    }
    
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (object) => _logger.d(object),
    ));
    
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        options.headers['apikey'] = AppConstants.supabaseAnonKey;
        options.headers['Content-Type'] = 'application/json';
        handler.next(options);
      },
      onError: (error, handler) {
        _logger.e('API Error: ${error.message}');
        handler.next(error);
      },
    ));
  }

  Future<User> login(String email, String password) async {
    try {
      _logger.d('Attempting login for: $email');
      
      // Check if we have a valid base URL
      if (_dio.options.baseUrl.isEmpty) {
        throw Exception('Server configuration error. Please check your internet connection and try again.');
      }
      
      final response = await _dio.post('/auth/v1/token?grant_type=password', data: {
        'email': email.trim().toLowerCase(),
        'password': password,
      });
      
      _logger.d('Login response received: ${response.statusCode}');
      
      if (response.data == null || response.data['user'] == null) {
        throw Exception('Invalid response from server. Please try again.');
      }
      
      final userData = response.data['user'] as Map<String, dynamic>;
      final userMetadata = userData['user_metadata'] as Map<String, dynamic>? ?? {};
      
      String userRole = userMetadata['role'] ?? 'user';
      try {
        final userRecord = await _dio.get('/rest/v1/users', queryParameters: {
          'email': 'eq.${email.trim().toLowerCase()}',
          'limit': 1,
        });
        
        if (userRecord.data != null && (userRecord.data as List).isNotEmpty) {
          final userFromTable = (userRecord.data as List)[0];
          userRole = userFromTable['role'] ?? userMetadata['role'] ?? 'user';
          _logger.d('Role from public.users table: $userRole');
        }
      } catch (e) {
        _logger.w('Could not fetch role from users table: $e');
        // Don't fail login if role fetch fails, use default
      }
      
      return User.fromJson({
        'id': userData['id'],
        'email': userData['email'],
        'fullName': userMetadata['full_name'] ?? '',
        'role': userRole,
        'createdAt': userData['created_at'],
        'updatedAt': userData['updated_at'],
      });
    } on DioException catch (e) {
      _logger.e('Login failed: ${e.type} - ${e.message}');
      _logger.e('Response data: ${e.response?.data}');
      _logger.e('Status code: ${e.response?.statusCode}');
      
      // Handle specific error cases
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Connection timeout. Please check your internet connection and try again.');
      }
      
      if (e.type == DioExceptionType.connectionError) {
        throw Exception('Cannot connect to server. Please check your internet connection.');
      }
      
      if (e.response?.statusCode == 400) {
        final data = e.response?.data;
        String errorMsg = 'Invalid email or password';
        
        if (data is Map) {
          errorMsg = data['msg'] ?? 
                    data['message'] ?? 
                    data['error'] ?? 
                    data['error_description'] ?? 
                    'Invalid email or password';
        } else if (data is String) {
          errorMsg = data;
        }
        
        throw Exception(errorMsg);
      }
      
      if (e.response?.statusCode == 401) {
        throw Exception('Invalid email or password. Please check your credentials.');
      }
      
      if (e.response?.statusCode == 404) {
        throw Exception('Account not found. Please sign up to create an account.');
      }
      
      if (e.response?.statusCode == 429) {
        throw Exception('Too many login attempts. Please wait a moment and try again.');
      }
      
      if (e.response?.statusCode != null && e.response!.statusCode! >= 500) {
        throw Exception('Server error. Please try again later.');
      }
      
      throw _handleError(e);
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      _logger.e('Unexpected error during login: $e');
      throw Exception('An unexpected error occurred. Please try again.');
    }
  }

  Future<User> signup(String email, String password, String fullName, {String role = 'user'}) async {
    try {
      _logger.d('Attempting signup for: $email with role: $role');
      final response = await _dio.post('/auth/v1/signup', data: {
        'email': email,
        'password': password,
        'data': {
          'full_name': fullName,
          'role': role,
        },
      });
      
      _logger.d('Signup response: ${response.data}');
      
      final userData = response.data['user'] as Map<String, dynamic>;
      final userMetadata = userData['user_metadata'] as Map<String, dynamic>? ?? {};
      
      final user = User.fromJson({
        'id': userData['id'],
        'email': userData['email'],
        'fullName': userMetadata['full_name'] ?? fullName,
        'role': userMetadata['role'] ?? role,
        'createdAt': userData['created_at'],
        'updatedAt': userData['updated_at'],
      });
      
      try {
        await _createUserRecord(user);
        _logger.i('User record created in users table');
      } catch (e) {
        _logger.w('Could not create user record in users table: $e');
      }
      
      return user;
    } on DioException catch (e) {
      _logger.e('Signup failed with error: ${e.response?.data}');
      if (e.response?.statusCode == 400) {
        final data = e.response?.data;
        if (data is Map) {
          final errorMsg = data['msg'] ?? data['message'] ?? data['error'] ?? data['error_description'];
          throw Exception(errorMsg ?? 'Signup failed');
        } else if (data is String) {
          throw Exception('Signup failed: $data');
        }
      }
      throw _handleError(e);
    }
  }

  Future<void> _createUserRecord(User user) async {
    try {
      final response = await _dio.post('/rest/v1/users', data: {
        'email': user.email,
        'full_name': user.fullName,
        'role': user.role,
      });
      _logger.d('Created user record: ${response.data}');
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        _logger.d('User already exists in users table');
      } else {
        _logger.e('Error creating user record: ${e.response?.data}');
      }
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/v1/logout');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<FAQ>> getFAQs({int limit = 200, String? language}) async {
    try {
      final queryParams = <String, dynamic>{
        'limit': limit.toString(),
        'select': 'id,question,answer,tags,lang',
      };
      
      if (language != null) {
        queryParams['lang'] = 'eq.$language';
      }
      
      _logger.d('Fetching FAQs with params: $queryParams');
      
      final response = await _dio.get(
        '/rest/v1/faqs', 
        queryParameters: queryParams,
        options: Options(
          extra: {
            'cacheOptions': CacheConfig.createOptions(
              maxAge: CachePolicies.faqCache,
            ),
          },
        ),
      );
      
      _logger.d('FAQ Response received. Data type: ${response.data.runtimeType}');
      _logger.d('FAQ Response length: ${(response.data as List?)?.length ?? 0}');
      
      if (response.data == null || (response.data as List).isEmpty) {
        _logger.w('FAQs table is empty or no data returned');
        return [];
      }
      
      final dataList = response.data as List;
      _logger.d('Processing ${dataList.length} FAQs from response');
      
      final faqs = (dataList).map((json) {
        try {
          final faq = FAQ.fromJson({
            'id': json['id'],
            'question': json['question'] ?? '',
            'answer': json['answer'] ?? '',
            'tags': json['tags'] ?? '',
            'language': json['lang'] ?? 'en',
            'createdAt': DateTime.now().toIso8601String(),
            'updatedAt': null,
          });
          return faq;
        } catch (e, stackTrace) {
          _logger.e('Error parsing FAQ: $e');
          _logger.e('StackTrace: $stackTrace');
          _logger.e('JSON: $json');
          return null;
        }
      }).whereType<FAQ>().toList();
      
      _logger.d('Successfully parsed ${faqs.length} FAQs');
      return faqs;
    } on DioException catch (e) {
      _logger.e('FAQ DioException: ${e.message}');
      _logger.e('FAQ Error Response: ${e.response?.data}');
      _logger.e('FAQ Status Code: ${e.response?.statusCode}');
      
      // If FAQs table doesn't exist or is empty, return empty list instead of error
      if (e.response?.statusCode == 400 || e.response?.statusCode == 404) {
        _logger.w('FAQs table not found, returning empty list');
        return [];
      }
      
      throw _handleError(e);
    } catch (e, stackTrace) {
      _logger.e('Unexpected error fetching FAQs: $e');
      _logger.e('StackTrace: $stackTrace');
      return [];
    }
  }

  Future<PaginatedResponse<FAQ>> getFAQsPaginated({
    int page = 1,
    int pageSize = 20,
    String? language,
  }) async {
    try {
      final offset = (page - 1) * pageSize;
      final queryParams = <String, dynamic>{
        'limit': pageSize.toString(),
        'offset': offset.toString(),
        'select': 'id,question,answer,tags,lang',
        'order': 'id.desc',
      };
      
      if (language != null) {
        queryParams['lang'] = 'eq.$language';
      }
      
      _logger.d('Fetching paginated FAQs: page=$page, pageSize=$pageSize');
      
      final response = await _dio.get(
        '/rest/v1/faqs',
        queryParameters: queryParams,
        options: Options(
          extra: {
            'cacheOptions': CacheConfig.createOptions(
              maxAge: CachePolicies.faqCache,
            ),
          },
        ),
      );
      
      final contentRange = response.headers.value('content-range');
      int totalCount = 0;
      if (contentRange != null) {
        final match = RegExp(r'(\d+)').allMatches(contentRange);
        if (match.isNotEmpty) {
          totalCount = int.parse(match.last.group(0)!);
        }
      }
      
      if (response.data == null || (response.data as List).isEmpty) {
        return PaginatedResponse<FAQ>(
          data: [],
          pagination: PaginationInfo(
            page: page,
            pageSize: pageSize,
            totalCount: 0,
            totalPages: 0,
          ),
        );
      }
      
      final dataList = response.data as List;
      final faqs = dataList.map((json) {
        try {
          return FAQ.fromJson({
            'id': json['id'],
            'question': json['question'] ?? '',
            'answer': json['answer'] ?? '',
            'tags': json['tags'] ?? '',
            'language': json['lang'] ?? 'en',
            'createdAt': DateTime.now().toIso8601String(),
            'updatedAt': null,
          });
        } catch (e) {
          _logger.e('Error parsing FAQ: $e');
          return null;
        }
      }).whereType<FAQ>().toList();
      
      final totalPages = (totalCount / pageSize).ceil();
      
      return PaginatedResponse<FAQ>(
        data: faqs,
        pagination: PaginationInfo(
          page: page,
          pageSize: pageSize,
          totalCount: totalCount,
          totalPages: totalPages,
        ),
      );
    } catch (e) {
      _logger.e('Error fetching paginated FAQs: $e');
      return PaginatedResponse<FAQ>(
        data: [],
        pagination: PaginationInfo(
          page: 1,
          pageSize: pageSize,
          totalCount: 0,
          totalPages: 0,
        ),
      );
    }
  }

  Future<List<FAQSearchResult>> searchFAQs(String query, {int topK = 3, String? language}) async {
    try {
      final response = await _dio.post('/rest/v1/rpc/search_faqs', data: {
        'query_text': query,
        'top_k': topK,
        'lang_filter': language,
      });
      
      if (response.data == null || (response.data as List).isEmpty) {
        return [];
      }
      
      return (response.data as List)
          .map((json) => FAQSearchResult.fromJson(json))
          .toList();
    } on DioException catch (e) {
      _logger.e('Search FAQ Error: ${e.response?.data}');
      
      // If search function doesn't exist, return empty results instead of error
      if (e.response?.statusCode == 400 || e.response?.statusCode == 404) {
        _logger.w('Search FAQ function not found, returning empty results');
        return [];
      }
      
      throw _handleError(e);
    } catch (e) {
      _logger.e('Unexpected error searching FAQs: $e');
      return [];
    }
  }

  Future<List<Scholar>> getScholars({int limit = 100}) async {
    try {
      final response = await _dio.get('/rest/v1/scholars', queryParameters: {
        'limit': limit.toString(),
        'order': 'updated_at.desc',
      });
      
      _logger.d('Scholars Response: ${response.data}');
      
      if (response.data == null || (response.data as List).isEmpty) {
        return [];
      }
      
      return (response.data as List).map((json) {
        return Scholar.fromJson({
          'id': json['id'],
          'email': json['email'] ?? '',
          'name': json['name'] ?? '',
          'role': json['role'] ?? '',
          'avatar': json['avatar'],
          'bio': json['bio'],
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': json['updated_at'],
        });
      }).toList();
    } on DioException catch (e) {
      _logger.e('Scholars Error: ${e.response?.data}');
      
      if (e.response?.statusCode == 400 || e.response?.statusCode == 404) {
        _logger.w('Scholars table not found, returning empty list');
        return [];
      }
      
      throw _handleError(e);
    } catch (e) {
      _logger.e('Unexpected error fetching scholars: $e');
      return [];
    }
  }

  Future<Scholar> getScholarProfile(String email) async {
    try {
      final response = await _dio.get('/rest/v1/scholars', queryParameters: {
        'email': 'eq.$email',
        'limit': 1,
      });
      
      _logger.d('Scholar Profile Response: ${response.data}');
      
      if (response.data == null || (response.data as List).isEmpty) {
        throw Exception('Scholar not found');
      }
      
      final scholarData = (response.data as List)[0];
      
      return Scholar.fromJson({
        'id': scholarData['id'],
        'email': scholarData['email'] ?? email,
        'name': scholarData['name'] ?? '',
        'role': scholarData['role'] ?? '',
        'avatar': scholarData['avatar'],
        'bio': scholarData['bio'],
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': scholarData['updated_at'],
      });
    } on DioException catch (e) {
      _logger.e('Scholar Profile Error: ${e.response?.data}');
      throw _handleError(e);
    }
  }

  Future<Scholar> updateScholarProfile(String email, String name, String role, String? avatar, String? bio) async {
    try {
      final response = await _dio.patch('/rest/v1/scholars', queryParameters: {
        'email': 'eq.$email',
      }, data: {
        'name': name,
        'role': role,
        'avatar': avatar,
        'bio': bio,
        'updated_at': DateTime.now().toIso8601String(),
      });
      
      _logger.d('Update Scholar Profile Response: ${response.data}');
      
      final responseData = response.data;
      final scholarData = responseData is List ? responseData[0] : responseData;
      
      return Scholar.fromJson({
        'id': scholarData['id'],
        'email': scholarData['email'] ?? email,
        'name': scholarData['name'] ?? name,
        'role': scholarData['role'] ?? role,
        'avatar': scholarData['avatar'] ?? avatar,
        'bio': scholarData['bio'] ?? bio,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': scholarData['updated_at'] ?? DateTime.now().toIso8601String(),
      });
    } on DioException catch (e) {
      _logger.e('Update Scholar Profile Error: ${e.response?.data}');
      throw _handleError(e);
    }
  }

  // التحقق من وجود سؤال مشابه أو مكرر باستخدام خوارزمية متعددة المستويات:
  // 1. تطهير النص من علامات الترقيم والمسافات الزائدة
  // 2. البحث عن تطابق كامل للنص
  // 3. البحث عن تطابق 70% من الكلمات (للكلمات التي يزيد طولها عن 3 أحرف)
  // 4. حساب التشابه الدلالي باستخدام Levenshtein distance عند عدم وجود تطابق كافٍ
  Future<Question?> checkDuplicateQuestion(String question) async {
    try {
      final pendingQuestions = await getPendingQuestions();
      
      if (pendingQuestions.isEmpty) {
        return null;
      }
      
      final normalizedQuestion = question.trim().toLowerCase();
      
      final cleanQuestion = normalizedQuestion
          .replaceAll(RegExp(r'[؟?!،,.\s]+'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      
      final words = cleanQuestion.split(' ').where((word) => word.length >= 3).toList();
      
      if (words.isEmpty) {
        for (final pendingQ in pendingQuestions) {
          final pendingNormalized = pendingQ.question
              .toLowerCase()
              .replaceAll(RegExp(r'[؟?!،,.\s]+'), ' ')
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim();
          
          if (pendingNormalized == cleanQuestion) {
            _logger.d('Found exact duplicate question: ${pendingQ.question}');
            return pendingQ;
          }
        }
        return null;
      }
      
      final minWordsMatch = (words.length * 0.7).ceil();
      
      for (final pendingQ in pendingQuestions) {
        final pendingNormalized = pendingQ.question
            .toLowerCase()
            .replaceAll(RegExp(r'[؟?!،,.\s]+'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
        
        int matchCount = 0;
        for (final word in words) {
          final wordPattern = RegExp(r'\b' + RegExp.escape(word) + r'\b', caseSensitive: false);
          if (wordPattern.hasMatch(pendingNormalized)) {
            matchCount++;
          }
        }
        
        if (matchCount >= minWordsMatch) {
          _logger.d('Found similar duplicate question (${matchCount}/${words.length} words match): ${pendingQ.question}');
          return pendingQ;
        }
        
        if (_calculateSimilarity(cleanQuestion, pendingNormalized) >= 0.9) {
          _logger.d('Found highly similar question: ${pendingQ.question}');
          return pendingQ;
        }
      }
      
      return null;
    } catch (e) {
      _logger.w('Error checking for duplicate questions: $e');
      return null;
    }
  }
  
  // حساب نسبة التشابه بين نصين باستخدام خوارزمية Levenshtein distance
  // النتيجة تتراوح بين 0.0 (مختلفان تماماً) و 1.0 (متطابقان تماماً)
  // الخوارزمية تحسب عدد التعديلات المطلوبة (إضافة، حذف، استبدال) لتحويل نص إلى آخر
  double _calculateSimilarity(String str1, String str2) {
    if (str1 == str2) return 1.0;
    if (str1.isEmpty || str2.isEmpty) return 0.0;
    
    final longer = str1.length > str2.length ? str1 : str2;
    final shorter = str1.length > str2.length ? str2 : str1;
    
    if (longer.length == 0) return 1.0;
    
    final distance = _levenshteinDistance(longer, shorter);
    return (longer.length - distance) / longer.length;
  }
  
  // حساب مسافة Levenshtein بين نصين باستخدام البرمجة الديناميكية
  // المسافة تمثل الحد الأدنى لعدد التعديلات (إضافة، حذف، استبدال حرف) المطلوبة
  // لتحويل النص الأول إلى النص الثاني
  int _levenshteinDistance(String s, String t) {
    if (s == t) return 0;
    if (s.isEmpty) return t.length;
    if (t.isEmpty) return s.length;
    
    final v0 = List<int>.generate(t.length + 1, (i) => i);
    final v1 = List<int>.filled(t.length + 1, 0);
    
    for (var i = 0; i < s.length; i++) {
      v1[0] = i + 1;
      
      for (var j = 0; j < t.length; j++) {
        final cost = (s[i] == t[j]) ? 0 : 1;
        v1[j + 1] = [
          v1[j] + 1,
          v0[j + 1] + 1,
          v0[j] + cost
        ].reduce((a, b) => a < b ? a : b);
      }
      
      final temp = v0;
      v0.setAll(0, v1);
      v1.setAll(0, temp);
    }
    
    return v0[t.length];
  }
  
  Future<Question> submitQuestion(String userEmail, String question) async {
    try {
      final duplicate = await checkDuplicateQuestion(question);
      if (duplicate != null) {
        _logger.d('Duplicate question detected (ID: ${duplicate.id}), but allowing submission for tracking');
      }
      
      final response = await _dio.post('/rest/v1/pending_questions', data: {
        'user_email': userEmail,
        'question': question,
        'status': 'queued',
      });
      
      _logger.d('Submit Question Response: ${response.data}');
      
      final responseData = response.data;
      dynamic questionData;
      
      if (responseData is List && responseData.isNotEmpty) {
        questionData = responseData[0];
      } else if (responseData is Map) {
        questionData = responseData;
      } else {
        _logger.w('Unexpected response format, creating default question');
        return Question.fromJson({
          'id': 0,
          'userEmail': userEmail,
          'question': question,
          'status': 'queued',
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': null,
        });
      }
      
      final idValue = questionData['id'];
      final id = idValue is int 
          ? idValue 
          : (idValue is String ? int.tryParse(idValue) : (idValue is num ? idValue.toInt() : null)) ?? 0;
      
      return Question.fromJson({
        'id': id,
        'userEmail': questionData['user_email'] ?? userEmail,
        'question': questionData['question'] ?? question,
        'status': questionData['status'] ?? 'queued',
        'createdAt': questionData['created_at'] ?? DateTime.now().toIso8601String(),
        'updatedAt': questionData['updated_at'],
      });
    } on DioException catch (e) {
      _logger.e('Submit Question Error: ${e.response?.data}');
      
      if (e.response?.statusCode == null || 
          (e.response!.statusCode! >= 200 && e.response!.statusCode! < 300)) {
        _logger.w('Question submitted but response format unexpected');
        return Question.fromJson({
          'id': 0,
          'userEmail': userEmail,
          'question': question,
          'status': 'queued',
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': null,
        });
      }
      
      throw _handleError(e);
    } catch (e) {
      _logger.e('Unexpected error submitting question: $e');
      return Question.fromJson({
        'id': 0,
        'userEmail': userEmail,
        'question': question,
        'status': 'queued',
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': null,
      });
    }
  }

  Future<List<Question>> getPendingQuestions({int limit = 200}) async {
    try {
      final response = await _dio.get('/rest/v1/pending_questions', queryParameters: {
        'status': 'eq.queued',
        'limit': limit.toString(),
      });
      
      _logger.d('Pending Questions Response: ${response.data}');
      
      if (response.data == null || (response.data as List).isEmpty) {
        return [];
      }
      
      return (response.data as List).map((json) {
        final idValue = json['id'];
        final id = idValue is int 
            ? idValue 
            : (idValue is String ? int.tryParse(idValue) : (idValue is num ? idValue.toInt() : null)) ?? 0;
        
        return Question.fromJson({
          'id': id,
          'userEmail': json['user_email'] ?? '',
          'question': json['question'] ?? '',
          'status': json['status'] ?? 'queued',
          'createdAt': json['created_at'] ?? DateTime.now().toIso8601String(),
          'updatedAt': json['updated_at'],
        });
      }).toList();
    } on DioException catch (e) {
      _logger.e('Pending Questions Error: ${e.response?.data}');
      
      if (e.response?.statusCode == 400 || e.response?.statusCode == 404) {
        _logger.w('Pending questions table not found, returning empty list');
        return [];
      }
      
      throw _handleError(e);
    } catch (e) {
      _logger.e('Unexpected error fetching pending questions: $e');
      return [];
    }
  }

  Future<ScholarAnswer> submitScholarAnswer(int pendingId, String scholarEmail, String answer) async {
    try {
      _logger.d('Submitting scholar answer for pending_id: $pendingId');
      
      Question? originalQuestion;
      try {
        final pendingQuestions = await getPendingQuestions(limit: 500);
        originalQuestion = pendingQuestions.firstWhere((q) => q.id == pendingId);
        _logger.d('Found original question: ${originalQuestion.question} for user: ${originalQuestion.userEmail}');
      } catch (e) {
        _logger.w('Could not fetch original question from pending_questions: $e');
        try {
          final response = await _dio.get('/rest/v1/pending_questions', queryParameters: {
            'id': 'eq.$pendingId',
            'limit': '1',
          });
          if (response.data != null && (response.data as List).isNotEmpty) {
            final json = (response.data as List)[0];
            final idValue = json['id'];
            final id = idValue is int 
                ? idValue 
                : (idValue is String ? int.tryParse(idValue) : (idValue is num ? idValue.toInt() : null)) ?? 0;
            originalQuestion = Question.fromJson({
              'id': id,
              'userEmail': json['user_email'] ?? '',
              'question': json['question'] ?? '',
              'status': json['status'] ?? 'queued',
              'createdAt': json['created_at'] ?? DateTime.now().toIso8601String(),
              'updatedAt': json['updated_at'],
            });
            _logger.d('Fetched question directly from database');
          }
        } catch (fetchError) {
          _logger.e('Failed to fetch question directly: $fetchError');
        }
      }
      
      final response = await _dio.post('/rest/v1/scholar_answers', data: {
        'pending_id': pendingId,
        'scholar_email': scholarEmail,
        'answer': answer,
      });
      
      _logger.d('Scholar Answer Response: ${response.data}');
      
      final responseData = response.data;
      final answerData = responseData is List ? responseData[0] : responseData;
      
      ScholarAnswer? scholarAnswer;
      try {
        final idValue = answerData['id'];
        final id = idValue is int 
            ?           idValue 
          : (idValue is String ? int.tryParse(idValue) : (idValue is num ? idValue.toInt() : null)) ?? 0;
        
        final pendingIdValue = answerData['pending_id'];
        final convertedPendingId = pendingIdValue is int
            ? pendingIdValue
            : (pendingIdValue is String
                ? int.tryParse(pendingIdValue)
                : (pendingIdValue is num
                    ? pendingIdValue.toInt()
                    : null)) ?? pendingId;
        
        scholarAnswer = ScholarAnswer.fromJson({
          'id': id,
          'pendingId': convertedPendingId,
          'scholarEmail': answerData['scholar_email'] ?? scholarEmail,
          'answer': answerData['answer'] ?? answer,
          'createdAt': answerData['created_at'] ?? DateTime.now().toIso8601String(),
          'updatedAt': answerData['updated_at'],
        });
      } catch (parseError) {
        _logger.w('Error parsing ScholarAnswer response (but answer was submitted): $parseError');
        scholarAnswer = ScholarAnswer(
          id: 0,
          pendingId: pendingId,
          scholarEmail: scholarEmail,
          answer: answer,
          createdAt: DateTime.now(),
        );
      }
      
      _logger.d('Scholar answer submitted. Database trigger will automatically create delivered answer and update status for pending_id: $pendingId');
      
      if (originalQuestion != null) {
        try {
          await _deliverAnswerToDuplicates(originalQuestion, answer, scholarEmail, pendingId);
        } catch (dupError) {
          _logger.w('Error delivering to duplicates (non-critical): $dupError');
        }
      } else {
        _logger.w('Could not find original question, skipping duplicate delivery');
      }
      
      return scholarAnswer!;
    } on DioException catch (e) {
      _logger.e('Scholar Answer Error: ${e.response?.data}');
      throw _handleError(e);
    }
  }
  
  // إيصال الإجابة تلقائياً لجميع الأسئلة المكررة عند الإجابة على سؤال واحد
  // الخوارزمية: 1. تجلب جميع الأسئلة المعلقة
  // 2. تطبق نفس منطق البحث عن الأسئلة المكررة (regex + similarity)
  // 3. تنشئ delivered_answer لكل سؤال مكرر
  // 4. تحدث حالة السؤال إلى "answered" لكل سؤال مكرر
  Future<void> _deliverAnswerToDuplicates(
    Question originalQuestion,
    String answer,
    String scholarEmail,
    int originalPendingId,
  ) async {
    try {
      _logger.d('Finding duplicate questions for: ${originalQuestion.question}');
      
      final allPending = await getPendingQuestions(limit: 500);
      
      final duplicates = <Question>[];
      
      final normalizedOriginal = originalQuestion.question
          .trim()
          .toLowerCase()
          .replaceAll(RegExp(r'[؟?!،,.\s]+'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      
      final originalWords = normalizedOriginal.split(' ').where((word) => word.length >= 3).toList();
      final minWordsMatch = originalWords.isEmpty ? 1 : (originalWords.length * 0.7).ceil();
      
      for (final question in allPending) {
        if (question.id == originalQuestion.id) {
          continue;
        }
        
        if (question.status == 'answered') {
          continue;
        }
        
        final normalizedQ = question.question
            .trim()
            .toLowerCase()
            .replaceAll(RegExp(r'[؟?!،,.\s]+'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
        
        bool isDuplicate = false;
        
        if (originalWords.isEmpty) {
          isDuplicate = normalizedQ == normalizedOriginal;
        } else {
          int matchCount = 0;
          for (final word in originalWords) {
            final wordPattern = RegExp(r'\b' + RegExp.escape(word) + r'\b', caseSensitive: false);
            if (wordPattern.hasMatch(normalizedQ)) {
              matchCount++;
            }
          }
          
          if (matchCount >= minWordsMatch) {
            isDuplicate = true;
          } else if (_calculateSimilarity(normalizedOriginal, normalizedQ) >= 0.9) {
            isDuplicate = true;
          }
        }
        
        if (isDuplicate) {
          duplicates.add(question);
          _logger.d('Found duplicate question (ID: ${question.id}, User: ${question.userEmail}, Status: ${question.status}): ${question.question}');
        }
      }
      
      if (duplicates.isEmpty) {
        _logger.d('No duplicate questions found');
        return;
      }
      
      _logger.d('Delivering answer to ${duplicates.length} duplicate questions');
      int successCount = 0;
      for (final duplicate in duplicates) {
        try {
          _logger.d('Processing duplicate: ID=${duplicate.id}, User=${duplicate.userEmail}, Question="${duplicate.question.substring(0, duplicate.question.length > 50 ? 50 : duplicate.question.length)}..."');
          
          await _createDeliveredAnswer(
            userEmail: duplicate.userEmail,
            pendingId: duplicate.id,
            question: duplicate.question,
            answer: answer,
            scholarEmail: scholarEmail,
          );
          
          _logger.d('✓ Created delivered_answer for duplicate ID: ${duplicate.id}');
          
          await updateQuestionStatus(duplicate.id, 'answered');
          
          _logger.d('✓ Updated status to answered for duplicate ID: ${duplicate.id}');
          successCount++;
          
          _logger.i('✓ Successfully delivered answer to duplicate question ID: ${duplicate.id} for user: ${duplicate.userEmail}');
        } catch (e, stackTrace) {
          _logger.e('Failed to deliver answer to duplicate question ${duplicate.id}: $e');
          _logger.e('Stack trace: $stackTrace');
        }
      }
      
      _logger.i('Duplicate delivery completed: ${successCount}/${duplicates.length} successful');
      
      if (duplicates.isNotEmpty) {
        _logger.i('Successfully delivered answer to ${duplicates.length} duplicate question(s)');
      }
    } catch (e) {
      _logger.w('Error delivering answers to duplicates: $e');
    }
  }
  
  Future<void> _createDeliveredAnswer({
    required String userEmail,
    required int pendingId,
    required String question,
    required String answer,
    required String scholarEmail,
  }) async {
    try {
      await _dio.post('/rest/v1/delivered_answers', data: {
        'user_email': userEmail,
        'pending_id': pendingId,
        'question': question,
        'answer': answer,
        'scholar_email': scholarEmail,
        'created_at': DateTime.now().toIso8601String(),
      });
      _logger.d('Created delivered answer for user: $userEmail, pending_id: $pendingId');
    } on DioException catch (e) {
      _logger.e('Error creating delivered answer: ${e.response?.data}');
      throw e;
    }
  }

  Future<void> updateQuestionStatus(int questionId, String newStatus) async {
    try {
      _logger.d('Updating question $questionId status to: $newStatus');
      
      await _dio.patch(
        '/rest/v1/pending_questions',
        data: {
          'status': newStatus,
        },
        queryParameters: {
          'id': 'eq.$questionId',
        },
      );
      
      _logger.d('Question status updated successfully');
    } on DioException catch (e) {
      _logger.e('Error updating question status: ${e.response?.data}');
      _logger.w('Failed to update question $questionId status to $newStatus');
    }
  }

  Future<List<ScholarAnswer>> getScholarAnswers(String scholarEmail, {int limit = 200}) async {
    try {
      final response = await _dio.get('/rest/v1/scholar_answers', queryParameters: {
        'scholar_email': 'eq.$scholarEmail',
        'limit': limit,
        'order': 'created_at.desc',
      });
      
      return (response.data as List).map((json) {
        final idValue = json['id'];
        final id = idValue is int 
            ? idValue 
            : (idValue is String ? int.tryParse(idValue) : (idValue is num ? idValue.toInt() : null)) ?? 0;
        
        final pendingIdValue = json['pending_id'];
        final pendingId = pendingIdValue is int
            ? pendingIdValue
            : (pendingIdValue is String
                ? int.tryParse(pendingIdValue)
                : (pendingIdValue is num
                    ? pendingIdValue.toInt()
                    : null)) ?? 0;
        
        return ScholarAnswer.fromJson({
          'id': id,
          'pendingId': pendingId,
          'scholarEmail': json['scholar_email'] ?? '',
          'answer': json['answer'] ?? '',
          'createdAt': json['created_at'] ?? DateTime.now().toIso8601String(),
          'updatedAt': json['updated_at'],
        });
      }).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<SavedAnswer> saveAnswer(String userEmail, int faqId) async {
    try {
      final response = await _dio.post('/rest/v1/saved_answers', data: {
        'user_email': userEmail,
        'faq_id': faqId,
        'saved_at': DateTime.now().toIso8601String(),
      });
      
      _logger.d('Save Answer Response: ${response.data}');
      
      final responseData = response.data;
      final savedData = responseData is List ? responseData[0] : responseData;
      
      return SavedAnswer.fromJson({
        'id': savedData['id'],
        'userEmail': savedData['user_email'] ?? userEmail,
        'faqId': savedData['faq_id'] ?? faqId,
        'savedAt': savedData['saved_at'] ?? DateTime.now().toIso8601String(),
      });
    } on DioException catch (e) {
      _logger.e('Save Answer Error: ${e.response?.data}');
      
      if (e.response?.statusCode == null || 
          (e.response!.statusCode! >= 200 && e.response!.statusCode! < 300)) {
        // Question was saved, return default saved answer
        return SavedAnswer.fromJson({
          'id': 0,
          'userEmail': userEmail,
          'faqId': faqId,
          'savedAt': DateTime.now().toIso8601String(),
        });
      }
      
      throw _handleError(e);
    } catch (e) {
      _logger.e('Unexpected error saving answer: $e');
      return SavedAnswer.fromJson({
        'id': 0,
        'userEmail': userEmail,
        'faqId': faqId,
        'savedAt': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<List<SavedAnswer>> getSavedAnswers(String userEmail, {int limit = 100}) async {
    try {
      final response = await _dio.get('/rest/v1/saved_answers', queryParameters: {
        'user_email': 'eq.$userEmail',
        'limit': limit,
        'order': 'saved_at.desc',
      });
      
      _logger.d('Saved Answers Response: ${response.data}');
      
      if (response.data == null || (response.data as List).isEmpty) {
        return [];
      }
      
      return (response.data as List).map((json) {
        return SavedAnswer.fromJson({
          'id': json['id'],
          'userEmail': json['user_email'] ?? userEmail,
          'faqId': json['faq_id'],
          'savedAt': json['saved_at'] ?? DateTime.now().toIso8601String(),
        });
      }).toList();
    } on DioException catch (e) {
      _logger.e('Saved Answers Error: ${e.response?.data}');
      
      if (e.response?.statusCode == 400 || e.response?.statusCode == 404) {
        _logger.w('Saved answers table not found, returning empty list');
        return [];
      }
      
      throw _handleError(e);
    } catch (e) {
      _logger.e('Unexpected error fetching saved answers: $e');
      return [];
    }
  }

  Future<void> unsaveAnswer(int savedAnswerId) async {
    try {
      await _dio.delete('/rest/v1/saved_answers', queryParameters: {
        'id': 'eq.$savedAnswerId',
      });
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<DeliveredAnswer>> getDeliveredAnswers(String userEmail, {int limit = 200}) async {
    try {
      final response = await _dio.get('/rest/v1/delivered_answers', queryParameters: {
        'user_email': 'eq.$userEmail',
        'limit': limit.toString(),
      });
      
      _logger.d('Delivered Answers Response: ${response.data}');
      
      if (response.data == null || (response.data as List).isEmpty) {
        return [];
      }
      
      return (response.data as List).map((json) {
        try {
          // Convert snake_case to camelCase and ensure IDs are int
          final idValue = json['id'];
          final id = idValue is int 
              ? idValue 
              : (idValue is String ? int.tryParse(idValue) : (idValue is num ? idValue.toInt() : null)) ?? 0;
          
          final pendingIdValue = json['pending_id'];
          final pendingId = pendingIdValue == null 
              ? null 
              : (pendingIdValue is int 
                  ? pendingIdValue 
                  : (pendingIdValue is String 
                      ? int.tryParse(pendingIdValue) 
                      : (pendingIdValue is num ? pendingIdValue.toInt() : null)));
          
          // Handle date parsing - Supabase might return DateTime or String
          String createdAtStr;
          if (json['created_at'] is DateTime) {
            createdAtStr = (json['created_at'] as DateTime).toIso8601String();
          } else if (json['created_at'] is String) {
            createdAtStr = json['created_at'] as String;
          } else {
            createdAtStr = DateTime.now().toIso8601String();
          }
          
          String? readAtStr;
          if (json['read_at'] != null) {
            if (json['read_at'] is DateTime) {
              readAtStr = (json['read_at'] as DateTime).toIso8601String();
            } else if (json['read_at'] is String) {
              readAtStr = json['read_at'] as String;
            }
          }
          
          return DeliveredAnswer.fromJson({
            'id': id,
            'userEmail': json['user_email'] ?? '',
            'pendingId': pendingId,
            'question': json['question'] ?? '',
            'answer': json['answer'] ?? '',
            'scholarEmail': json['scholar_email'],
            'createdAt': createdAtStr,
            'readAt': readAtStr,
          });
        } catch (e, stackTrace) {
          _logger.e('Error parsing delivered answer: $e');
          _logger.e('Stack trace: $stackTrace');
          _logger.e('JSON: $json');
          // Return null and filter it out
          return null;
        }
      }).whereType<DeliveredAnswer>().toList();
    } on DioException catch (e) {
      _logger.e('Delivered Answers Error: ${e.response?.data}');
      
      if (e.response?.statusCode == 400 || e.response?.statusCode == 404) {
        _logger.w('Delivered answers table not found, returning empty list');
        return [];
      }
      
      throw _handleError(e);
    } catch (e) {
      _logger.e('Unexpected error fetching delivered answers: $e');
      return [];
    }
  }

  Future<void> markAnswerAsRead(int deliveredAnswerId) async {
    try {
      await _dio.patch('/rest/v1/delivered_answers', queryParameters: {
        'id': 'eq.$deliveredAnswerId',
      }, data: {
        'read_at': DateTime.now().toIso8601String(),
      });
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<DeliveredAnswer>> getAllDeliveredAnswers({int limit = 500}) async {
    try {
      final response = await _dio.get('/rest/v1/delivered_answers', queryParameters: {
        'limit': limit.toString(),
        'order': 'created_at.desc',
      });
      
      _logger.d('All Delivered Answers Response: ${response.data}');
      
      if (response.data == null || (response.data as List).isEmpty) {
        return [];
      }
      
      return (response.data as List).map((json) {
        try {
          // Convert snake_case to camelCase and ensure IDs are int
          final idValue = json['id'];
          final id = idValue is int 
              ? idValue 
              : (idValue is String ? int.tryParse(idValue) : (idValue is num ? idValue.toInt() : null)) ?? 0;
          
          final pendingIdValue = json['pending_id'];
          final pendingId = pendingIdValue == null 
              ? null 
              : (pendingIdValue is int 
                  ? pendingIdValue 
                  : (pendingIdValue is String 
                      ? int.tryParse(pendingIdValue) 
                      : (pendingIdValue is num ? pendingIdValue.toInt() : null)));
          
          // Handle date parsing - Supabase might return DateTime or String
          String createdAtStr;
          if (json['created_at'] is DateTime) {
            createdAtStr = (json['created_at'] as DateTime).toIso8601String();
          } else if (json['created_at'] is String) {
            createdAtStr = json['created_at'] as String;
          } else {
            createdAtStr = DateTime.now().toIso8601String();
          }
          
          String? readAtStr;
          if (json['read_at'] != null) {
            if (json['read_at'] is DateTime) {
              readAtStr = (json['read_at'] as DateTime).toIso8601String();
            } else if (json['read_at'] is String) {
              readAtStr = json['read_at'] as String;
            }
          }
          
          return DeliveredAnswer.fromJson({
            'id': id,
            'userEmail': json['user_email'] ?? '',
            'pendingId': pendingId,
            'question': json['question'] ?? '',
            'answer': json['answer'] ?? '',
            'scholarEmail': json['scholar_email'],
            'createdAt': createdAtStr,
            'readAt': readAtStr,
          });
        } catch (e, stackTrace) {
          _logger.e('Error parsing delivered answer: $e');
          _logger.e('Stack trace: $stackTrace');
          _logger.e('JSON: $json');
          // Return null and filter it out
          return null;
        }
      }).whereType<DeliveredAnswer>().toList();
    } on DioException catch (e) {
      _logger.e('All Delivered Answers Error: ${e.response?.data}');
      
      if (e.response?.statusCode == 400 || e.response?.statusCode == 404) {
        _logger.w('Delivered answers table not found, returning empty list');
        return [];
      }
      
      throw _handleError(e);
    } catch (e) {
      _logger.e('Unexpected error fetching all delivered answers: $e');
      return [];
    }
  }

  // بحث متعدد المستويات في الإجابات المسلمة:
  // 1. معالجة النص لاكتشاف اللغة وترجمته للإنجليزية
  // 2. البحث باستخدام regex (سريع) - إذا وجد نتائج كافية يتم إرجاعها
  // 3. البحث باستخدام AI للبحث الدلالي (إذا لم تكن نتائج regex كافية)
  // 4. دمج نتائج regex و AI مع إزالة التكرارات وترتيب حسب درجة الثقة
  Future<List<DeliveredAnswerSearchResult>> searchDeliveredAnswersWithAI(String query, {int topK = 3, String? language}) async {
    try {
      _logger.d('Preprocessing query for delivered answers search: $query');
      MultilingualText preprocessedQuery;
      try {
        preprocessedQuery = await _preprocessor.preprocessText(query);
        _logger.d('Query preprocessing result: ${preprocessedQuery.detectedLanguage} -> English');
      } catch (e) {
        _logger.e('Preprocessing failed, using original query: $e');
        preprocessedQuery = MultilingualText(
          detectedLanguage: 'English',
          originalText: query,
          englishText: query,
        );
      }
      
      final searchQuery = preprocessedQuery.englishText;
      
      final allDelivered = await getAllDeliveredAnswers(limit: 500);
      
      if (allDelivered.isEmpty) {
        _logger.d('No delivered answers found');
        return [];
      }
      
      _logger.d('Attempting regex search in delivered answers for: $searchQuery');
      final regexResults = searchDeliveredAnswersWithRegex(searchQuery, allDelivered);
      
      if (regexResults.isNotEmpty && regexResults.length >= topK) {
        // Filter out repetitive questions
        final filteredResults = TextFilter.filterRepetitive(
          regexResults,
          (result) => result.deliveredAnswer.question,
        );
        _logger.d('Found ${regexResults.length} delivered answers with regex search, ${filteredResults.length} after filtering, returning top $topK');
        return filteredResults.take(topK).toList();
      }
      
      _logger.d('Regex search found ${regexResults.length} results, trying AI semantic search...');
      try {
        final deliveredMaps = allDelivered.map((da) => {
          'id': da.id,
          'question': da.question,
          'answer': da.answer,
          'user_email': da.userEmail,
        }).toList();
        
        final aiResults = await _geminiAI.searchFAQsWithAI(
          searchQuery,
          deliveredMaps,
          language: language ?? 'ar',
        );
        
        final aiSearchResults = aiResults.map((result) {
          final faqData = result['faq'] as Map<String, dynamic>;
          final questionText = faqData['question'] as String? ?? '';
          final delivered = allDelivered.firstWhere(
            (da) => da.question.toLowerCase().trim() == questionText.toLowerCase().trim() ||
                    da.id == (faqData['id'] as int? ?? 0),
            orElse: () => allDelivered.first,
          );
          return DeliveredAnswerSearchResult(
            deliveredAnswer: delivered,
            confidence: result['confidence'] as double,
            matchedText: result['matched_text'] as String?,
          );
        }).toList();
        
        final combinedResults = <DeliveredAnswerSearchResult>[];
        final seenIds = <int>{};
        
        for (final result in regexResults) {
          if (!seenIds.contains(result.deliveredAnswer.id)) {
            combinedResults.add(result);
            seenIds.add(result.deliveredAnswer.id);
          }
        }
        
        for (final result in aiSearchResults) {
          if (!seenIds.contains(result.deliveredAnswer.id)) {
            combinedResults.add(result);
            seenIds.add(result.deliveredAnswer.id);
          }
        }
        
        combinedResults.sort((a, b) => b.confidence.compareTo(a.confidence));
        
        // Filter out repetitive questions
        final filteredResults = TextFilter.filterRepetitive(
          combinedResults,
          (result) => result.deliveredAnswer.question,
        );
        
        _logger.d('Combined search found ${combinedResults.length} delivered answers, ${filteredResults.length} after filtering, top 3 relevance scores: ${filteredResults.take(3).map((r) => r.confidence.toStringAsFixed(2)).join(", ")}');
        
        return filteredResults.take(topK).toList();
      } catch (aiError) {
        _logger.e('AI semantic search failed for delivered answers: $aiError');
        // Filter out repetitive questions before returning
        final filteredResults = TextFilter.filterRepetitive(
          regexResults,
          (result) => result.deliveredAnswer.question,
        );
        return filteredResults;
      }
    } catch (e) {
      _logger.e('Failed to search delivered answers: $e');
      return [];
    }
  }

  // حساب درجة الصلة لكل إجابة باستخدام regex:
  // - نقاط إضافية إذا بدأ السؤال بالكلمة المفتاحية (5 نقاط)
  // - نقاط لكل تطابق في كلمات السؤال (3 نقاط لكل تطابق)
  // - نقاط حسب موقع التطابق في السؤال (نقاط إضافية للأقرب للبداية)
  // - نقاط للتطابق في الإجابة (نقطة واحدة)
  // - يتم تحويل النقاط إلى درجة ثقة من 0.0 إلى 1.0
  List<DeliveredAnswerSearchResult> searchDeliveredAnswersWithRegex(String query, List<DeliveredAnswer> deliveredAnswers) {
    final results = <DeliveredAnswerSearchResult>[];
    final queryLower = query.toLowerCase().trim();
    final searchTerms = queryLower.split(RegExp(r'\s+')).where((term) => term.length >= 2).toList();
    
    if (searchTerms.isEmpty) {
      return results;
    }
    
    for (final delivered in deliveredAnswers) {
      double relevanceScore = 0.0;
      final questionLower = delivered.question.toLowerCase();
      final answerLower = delivered.answer.toLowerCase();
      
      for (final term in searchTerms) {
        if (questionLower.startsWith(term)) {
          relevanceScore += 5.0;
        }
        
        final questionWords = questionLower.split(RegExp(r'\s+'));
        final termMatchesInQuestion = questionWords.where((word) => word.contains(term) || word == term).length;
        relevanceScore += termMatchesInQuestion * 3.0;
        
        if (questionLower.contains(term)) {
          final position = questionLower.indexOf(term);
          final positionBonus = (questionLower.length - position) / questionLower.length;
          relevanceScore += 2.0 * positionBonus;
        }
        
        if (answerLower.contains(term)) {
          relevanceScore += 1.0;
        }
      }
      
      if (relevanceScore > 0) {
        final maxPossibleScore = searchTerms.length * 15.0;
        final confidence = (relevanceScore / maxPossibleScore).clamp(0.0, 1.0);
        
        results.add(DeliveredAnswerSearchResult(
          deliveredAnswer: delivered,
          confidence: confidence,
          matchedText: 'Relevance: ${relevanceScore.toStringAsFixed(2)}',
        ));
      }
    }
    
    results.sort((a, b) => b.confidence.compareTo(a.confidence));
    
    // Filter out repetitive questions
    final filteredResults = TextFilter.filterRepetitive(
      results,
      (result) => result.deliveredAnswer.question,
    );
    
    _logger.d('Regex search found ${results.length} delivered answers, ${filteredResults.length} after filtering, top 3 confidence scores: ${filteredResults.take(3).map((r) => r.confidence.toStringAsFixed(2)).join(", ")}');
    
    return filteredResults;
  }

  @Deprecated('AI should not be used to directly answer questions')
  Future<String> askAI(String prompt, {String language = 'ar'}) async {
    try {
      return await _geminiAI.askQuestion(prompt, language: language);
    } catch (e) {
      throw Exception('Failed to get AI response: $e');
    }
  }

  // بحث متعدد المستويات في الأسئلة الشائعة (FAQs):
  // 1. معالجة النص لاكتشاف اللغة وترجمته للإنجليزية
  // 2. البحث باستخدام regex (سريع) - إذا وجد نتائج كافية يتم إرجاعها
  // 3. البحث باستخدام AI للبحث الدلالي (إذا لم تكن نتائج regex كافية)
  // 4. دمج نتائج regex و AI مع إزالة التكرارات وترتيب حسب درجة الثقة
  Future<List<FAQSearchResult>> searchFAQsWithAI(String query, {int topK = 3, String? language}) async {
    try {
      _logger.d('Preprocessing query: $query');
      MultilingualText preprocessedQuery;
      try {
        preprocessedQuery = await _preprocessor.preprocessText(query);
        _logger.d('Query preprocessing result: ${preprocessedQuery.detectedLanguage} -> English');
      } catch (e) {
        _logger.e('Preprocessing failed, using original query: $e');
        preprocessedQuery = MultilingualText(
          detectedLanguage: 'English',
          originalText: query,
          englishText: query,
        );
      }
      
      final searchQuery = preprocessedQuery.englishText;
      
      final faqs = await getFAQs(language: language);
      final faqMaps = faqs.map((faq) => faq.toJson()).toList();
      
      _logger.d('Attempting regex search for: $searchQuery');
      final regexResults = searchFAQsWithRegex(searchQuery, faqs);
      
      if (regexResults.isNotEmpty && regexResults.length >= topK) {
        // Filter out repetitive questions
        final filteredResults = TextFilter.filterRepetitive(
          regexResults,
          (result) => result.faq.question,
        );
        _logger.d('Found ${regexResults.length} results with regex search, ${filteredResults.length} after filtering, returning top $topK');
        return filteredResults.take(topK).toList();
      }
      
      _logger.d('Regex search found ${regexResults.length} results, trying AI semantic search...');
      try {
        final aiResults = await _geminiAI.searchFAQsWithAI(
          searchQuery, 
          faqMaps, 
          language: language ?? 'ar'
        );
        
        final aiSearchResults = aiResults.map((result) {
          final faq = FAQ.fromJson(result['faq']);
          return FAQSearchResult(
            faq: faq,
            confidence: result['confidence'] as double,
            matchedText: result['matched_text'] as String?,
          );
        }).toList();
        
        final combinedResults = <FAQSearchResult>[];
        final seenIds = <int>{};
        
        for (final result in regexResults) {
          if (!seenIds.contains(result.faq.id)) {
            combinedResults.add(result);
            seenIds.add(result.faq.id);
          }
        }
        
        for (final result in aiSearchResults) {
          if (!seenIds.contains(result.faq.id)) {
            combinedResults.add(result);
            seenIds.add(result.faq.id);
          }
        }
        
        combinedResults.sort((a, b) => b.confidence.compareTo(a.confidence));
        
        // Filter out repetitive questions
        final filteredResults = TextFilter.filterRepetitive(
          combinedResults,
          (result) => result.faq.question,
        );
        
        _logger.d('Combined search found ${combinedResults.length} results, ${filteredResults.length} after filtering, top 3 relevance scores: ${filteredResults.take(3).map((r) => r.confidence.toStringAsFixed(2)).join(", ")}');
        
        return filteredResults.take(topK).toList();
      } catch (aiError) {
        _logger.e('AI semantic search failed: $aiError');
        // Filter out repetitive questions before returning
        final filteredResults = TextFilter.filterRepetitive(
          regexResults,
          (result) => result.faq.question,
        );
        return filteredResults;
      }
    } catch (e) {
      _logger.e('Failed to search FAQs: $e');
      return [];
    }
  }
  
  // حساب درجة الصلة لكل FAQ باستخدام regex:
  // - نقاط إضافية إذا بدأ السؤال أو الإجابة بالكلمة المفتاحية
  // - نقاط لكل تطابق في كلمات السؤال أو الإجابة
  // - نقاط حسب موقع التطابق (نقاط إضافية للأقرب للبداية)
  // - يتم تحويل النقاط إلى درجة ثقة من 0.0 إلى 1.0
  List<FAQSearchResult> searchFAQsWithRegex(String query, List<FAQ> faqs) {
    final searchTerms = query.toLowerCase().trim().split(' ').where((term) => term.isNotEmpty).toList();
    final results = <FAQSearchResult>[];
    
    for (final faq in faqs) {
      double relevanceScore = 0.0;
      final questionLower = faq.question.toLowerCase();
      final answerLower = faq.answer.toLowerCase();
      
      if (questionLower.contains(query.toLowerCase())) {
        relevanceScore += 10.0;
      }
      if (answerLower.contains(query.toLowerCase())) {
        relevanceScore += 5.0;
      }
      
      for (final term in searchTerms) {
        if (questionLower.startsWith(term)) {
          relevanceScore += 5.0;
        }
        
        final questionWords = questionLower.split(RegExp(r'\s+'));
        final termMatchesInQuestion = questionWords.where((word) => word.contains(term) || word == term).length;
        relevanceScore += termMatchesInQuestion * 3.0;
        
        if (questionLower.contains(term)) {
          final position = questionLower.indexOf(term);
          final positionBonus = (questionLower.length - position) / questionLower.length;
          relevanceScore += 2.0 * positionBonus;
        }
        
        if (answerLower.contains(term)) {
          relevanceScore += 1.0;
        }
        
        if (faq.tags?.toLowerCase().contains(term) ?? false) {
          relevanceScore += 2.0;
        }
      }
      
      if (relevanceScore > 0) {
        final maxPossibleScore = searchTerms.length * 15.0;
        final confidence = (relevanceScore / maxPossibleScore).clamp(0.0, 1.0);
        
        results.add(FAQSearchResult(
          faq: faq,
          confidence: confidence,
          matchedText: 'Relevance: ${relevanceScore.toStringAsFixed(2)}',
        ));
      }
    }
    
    results.sort((a, b) => b.confidence.compareTo(a.confidence));
    
    // Filter out repetitive questions
    final filteredResults = TextFilter.filterRepetitive(
      results,
      (result) => result.faq.question,
    );
    
    _logger.d('Regex search found ${results.length} results, ${filteredResults.length} after filtering, top 3 confidence scores: ${filteredResults.take(3).map((r) => r.confidence.toStringAsFixed(2)).join(", ")}');
    
    return filteredResults;
  }

  // البحث باستخدام embeddings (vectores) للبحث الدلالي:
  // 1. معالجة النص لاكتشاف اللغة وترجمته للإنجليزية
  // 2. توليد embedding للنص باستخدام Gemini Embedding API
  // 3. جلب FAQs مع embeddings من قاعدة البيانات
  // 4. حساب cosine similarity بين query embedding و embeddings المخزنة
  // 5. تحويل similarity إلى confidence (0.0 إلى 1.0) وترتيب النتائج
  // في حالة الفشل، يتم fallback إلى البحث باستخدام AI
  Future<List<FAQSearchResult>> searchFAQsWithEmbeddings(String query, {int topK = 3, String? language}) async {
    try {
      _logger.d('Starting vector embedding search for: $query');
      
      MultilingualText preprocessedQuery;
      try {
        preprocessedQuery = await _preprocessor.preprocessText(query);
        _logger.d('Query preprocessing result: ${preprocessedQuery.detectedLanguage} -> English');
      } catch (e) {
        _logger.e('Preprocessing failed, using original query: $e');
        preprocessedQuery = MultilingualText(
          detectedLanguage: 'English',
          originalText: query,
          englishText: query,
        );
      }
      
      final searchQuery = preprocessedQuery.englishText;
      
      _logger.d('Generating embedding for query...');
      final queryEmbedding = await _embeddingService.embedText(searchQuery, taskType: 'retrieval_query');
      
      _logger.d('Fetching FAQs with embeddings from database...');
      final faqsWithEmbeddings = await _getFAQsWithEmbeddings(language: language);
      
      if (faqsWithEmbeddings.isEmpty) {
        _logger.w('No FAQs with embeddings found. Falling back to semantic search.');
        return await searchFAQsWithAI(query, topK: topK, language: language);
      }
      
      _logger.d('Found ${faqsWithEmbeddings.length} FAQs with embeddings');
      
      final results = <FAQSearchResult>[];
      for (final entry in faqsWithEmbeddings.entries) {
        final faq = entry.key;
        final embedding = entry.value;
        
        final similarity = GeminiEmbeddingService.cosineSimilarity(queryEmbedding.values, embedding);
        final confidence = (similarity + 1.0) / 2.0;
        
        results.add(FAQSearchResult(
          faq: faq,
          confidence: confidence,
          matchedText: 'Similarity: ${similarity.toStringAsFixed(3)}',
        ));
      }
      
      results.sort((a, b) => b.confidence.compareTo(a.confidence));
      final topResults = results.take(topK).toList();
      
      _logger.d('Vector search found ${topResults.length} results, top similarity: ${topResults.isNotEmpty ? topResults.first.confidence.toStringAsFixed(3) : 0.0}');
      return topResults;
    } catch (e) {
      _logger.e('Vector embedding search failed: $e');
      return await searchFAQsWithAI(query, topK: topK, language: language);
    }
  }

  Future<Map<FAQ, List<double>>> _getFAQsWithEmbeddings({String? language}) async {
    try {
      final queryParams = <String, dynamic>{
        'select': 'id,question,answer,tags,lang,embedding',
      };
      
      if (language != null) {
        queryParams['lang'] = 'eq.$language';
      }
      
      final response = await _dio.get(
        '/rest/v1/faqs',
        queryParameters: queryParams,
      );
      
      if (response.data == null || (response.data as List).isEmpty) {
        return {};
      }
      
      final dataList = response.data as List;
      final faqsWithEmbeddings = <FAQ, List<double>>{};
      
      for (final json in dataList) {
        try {
          final embeddingJson = json['embedding'];
          if (embeddingJson == null || embeddingJson == '') {
            continue;
          }
          
          List<double> embedding;
          if (embeddingJson is String) {
            embedding = List<double>.from(jsonDecode(embeddingJson));
          } else if (embeddingJson is List) {
            embedding = List<double>.from(embeddingJson);
          } else {
            continue;
          }
          
          final faq = FAQ.fromJson({
            'id': json['id'],
            'question': json['question'] ?? '',
            'answer': json['answer'] ?? '',
            'tags': json['tags'] ?? '',
            'language': json['lang'] ?? 'en',
            'createdAt': DateTime.now().toIso8601String(),
            'updatedAt': null,
          });
          
          faqsWithEmbeddings[faq] = embedding;
        } catch (e) {
          _logger.w('Error parsing FAQ with embedding: $e');
        }
      }
      
      _logger.d('Loaded ${faqsWithEmbeddings.length} FAQs with embeddings');
      return faqsWithEmbeddings;
    } catch (e) {
      _logger.e('Error fetching FAQs with embeddings: $e');
      return {};
    }
  }

  // توليد embeddings لجميع FAQs وتخزينها محلياً في VectorStore:
  // 1. جلب جميع FAQs من قاعدة البيانات
  // 2. لكل FAQ: دمج السؤال والإجابة (500 حرف كحد أقصى) وإنشاء embedding
  // 3. حفظ embeddings في VectorStore المحلي
  // 4. حفظ metadata (السؤال، الإجابة، اللغة) مع كل embedding
  // يتم إضافة تأخير 100ms بين كل embedding لتجنب rate limiting
  Future<void> generateAndCacheEmbeddings({String? language}) async {
    try {
      _logger.d('Starting FAQ embedding generation...');
      
      final faqs = await getFAQs(language: language);
      _logger.d('Found ${faqs.length} FAQs to embed');
      
      final embeddings = <int, EmbeddingVector>{};
      
      for (int i = 0; i < faqs.length; i++) {
        final faq = faqs[i];
        
        try {
          final searchableText = '${faq.question}\n${faq.answer.substring(0, faq.answer.length > 500 ? 500 : faq.answer.length)}';
          
          final embedding = await _embeddingService.embedText(searchableText, taskType: 'retrieval_document');
          embeddings[faq.id] = embedding;
          
          _logger.d('Generated embedding ${i + 1}/${faqs.length}');
          
          await Future.delayed(const Duration(milliseconds: 100));
        } catch (e) {
          _logger.w('Failed to generate embedding for FAQ ${faq.id}: $e');
        }
      }
      
      await _vectorStore.saveEmbeddings(embeddings);
      
      final metadata = <int, Map<String, dynamic>>{};
      for (final faq in faqs) {
        metadata[faq.id] = {
          'question': faq.question,
          'answer': faq.answer,
          'language': faq.language,
        };
      }
      await _vectorStore.saveMetadata(metadata);
      
      _logger.i('Successfully generated and cached ${embeddings.length} embeddings');
    } catch (e) {
      _logger.e('Failed to generate embeddings: $e');
      rethrow;
    }
  }

  // تلخيص الإجابة الطويلة باستخدام Gemini AI:
  // 1. محاولة اكتشاف لغة الإجابة تلقائياً
  // 2. استخدام اللغة المكتشفة أو اللغة المحددة
  // 3. استدعاء Gemini AI لتلخيص الإجابة مع الحفاظ على المعلومات المهمة
  // النتيجة: ملخص مختصر (أقل من 100 كلمة) يركز على النقاط الأساسية
  Future<String> summarizeAnswer(String answer, {String language = 'ar'}) async {
    try {
      _logger.d('Summarizing answer in language: $language');
      
      MultilingualText? detectedLanguage;
      try {
        detectedLanguage = await _preprocessor.preprocessText(answer);
        _logger.d('Detected language for summarization: ${detectedLanguage.detectedLanguage}');
      } catch (e) {
        _logger.w('Could not detect language for summarization, using provided language: $e');
      }
      
      final finalLanguage = detectedLanguage?.languageCode ?? language;
      
      return await _geminiAI.summarizeAnswer(answer, language: finalLanguage);
    } catch (e) {
      _logger.e('Failed to summarize answer: $e');
      throw Exception('Failed to summarize answer: $e');
    }
  }

  Future<List<User>> getAllUsers({int limit = 1000}) async {
    try {
      final response = await _dio.get('/rest/v1/users', queryParameters: {
        'limit': limit.toString(),
        'order': 'created_at.desc',
      });
      
      _logger.d('Users Response: ${response.data}');
      
      if (response.data == null || (response.data as List).isEmpty) {
        return [];
      }
      
      return (response.data as List).map((json) {
        return User.fromJson({
          'id': json['id']?.toString() ?? '',
          'email': json['email'] ?? '',
          'fullName': json['full_name'] ?? '',
          'role': json['role'] ?? 'user',
          'createdAt': json['created_at'] ?? DateTime.now().toIso8601String(),
          'updatedAt': json['updated_at'],
        });
      }).toList();
    } on DioException catch (e) {
      _logger.e('Users Error: ${e.response?.data}');
      
      if (e.response?.statusCode == 400 || e.response?.statusCode == 404) {
        _logger.w('Users table not found, returning empty list');
        return [];
      }
      
      throw _handleError(e);
    } catch (e) {
      _logger.e('Unexpected error fetching users: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getAdminStatistics() async {
    try {
      final users = await getAllUsers();
      final scholars = await getScholars();
      final faqs = await getFAQs(language: null);
      final pendingQuestions = await getPendingQuestions();
      
      final answeredQuestions = await _dio.get('/rest/v1/pending_questions', queryParameters: {
        'status': 'eq.answered',
        'limit': '1000',
      });
      
      final answeredCount = (answeredQuestions.data as List?)?.length ?? 0;
      
      return {
        'totalUsers': users.length,
        'totalScholars': scholars.length,
        'totalFAQs': faqs.length,
        'pendingQuestions': pendingQuestions.length,
        'answeredQuestions': answeredCount,
      };
    } catch (e) {
      _logger.e('Error fetching admin statistics: $e');
      return {
        'totalUsers': 0,
        'totalScholars': 0,
        'totalFAQs': 0,
        'pendingQuestions': 0,
        'answeredQuestions': 0,
      };
    }
  }

  Exception _handleError(DioException error) {
    _logger.e('Handling error: ${error.type} - ${error.message}');
    _logger.e('Error response: ${error.response?.data}');
    _logger.e('Error status: ${error.response?.statusCode}');
    
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return Exception('Connection timeout. The server took too long to respond. Please check your internet connection and try again.');
      case DioExceptionType.sendTimeout:
        return Exception('Request timeout. Please check your internet connection and try again.');
      case DioExceptionType.receiveTimeout:
        return Exception('Response timeout. The server is taking too long to respond. Please try again.');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        String errorMsg = 'Server error occurred';
        
        if (data is Map) {
          errorMsg = data['message'] ?? 
                    data['msg'] ?? 
                    data['error'] ?? 
                    data['error_description'] ?? 
                    errorMsg;
        } else if (data is String) {
          errorMsg = data;
        }
        
        if (statusCode == 401) {
          return Exception('Authentication failed. Please check your credentials and try again.');
        } else if (statusCode == 403) {
          return Exception('Access denied. You do not have permission to perform this action.');
        } else if (statusCode == 404) {
          return Exception('Resource not found. Please try again.');
        } else if (statusCode == 429) {
          return Exception('Too many requests. Please wait a moment and try again.');
        } else if (statusCode != null && statusCode >= 500) {
          return Exception('Server error ($statusCode). Please try again later.');
        }
        return Exception('Server error: $errorMsg');
      case DioExceptionType.cancel:
        return Exception('Request was cancelled. Please try again.');
      case DioExceptionType.connectionError:
        return Exception('Cannot connect to server. Please check your internet connection and try again.');
      case DioExceptionType.badCertificate:
        return Exception('Security certificate error. Please check your device date and time settings.');
      case DioExceptionType.unknown:
        return Exception('Network error. Please check your internet connection and try again.');
      default:
        return Exception('An unexpected error occurred. Please try again.');
    }
  }
}
