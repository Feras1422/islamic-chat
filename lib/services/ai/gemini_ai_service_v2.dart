import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:logger/logger.dart';
import '../../core/constants/app_constants.dart';

class GeminiAIServiceV2 {
  static final GeminiAIServiceV2 _instance = GeminiAIServiceV2._internal();
  factory GeminiAIServiceV2() => _instance;
  GeminiAIServiceV2._internal();

  final Logger _logger = Logger();
  GenerativeModel? _model;

  /// تهيئة خدمة Gemini AI
  /// 
  /// هذه الدالة تقوم بتهيئة نموذج Gemini AI مع الإعدادات المطلوبة:
  /// - نوع النموذج: gemini-2.0-flash-lite (نموذج سريع وخفيف)
  /// - مفتاح API: من AppConstants
  /// - إعدادات التوليد:
  ///   * temperature: درجة الإبداع في الإجابات
  ///   * maxOutputTokens: الحد الأقصى لطول الإجابة
  ///   * topP و topK: معاملات التحكم في جودة الإجابة
  /// - إعدادات الأمان: فلاتر للحماية من المحتوى غير المناسب
  /// 
  /// يجب استدعاء هذه الدالة قبل استخدام أي وظيفة أخرى في الخدمة
  /// 
  /// الاستثناءات:
  /// - إذا فشلت التهيئة (مثلاً: مفتاح API غير صحيح)
  void initialize() {
    try {
      _model = GenerativeModel(
        model: 'gemini-2.0-flash-lite',
        apiKey: AppConstants.geminiApiKey,
        generationConfig: GenerationConfig(
          temperature: AppConstants.temperature,
          maxOutputTokens: AppConstants.maxTokens,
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
      _logger.i('Gemini AI service initialized successfully');
    } catch (e) {
      _logger.e('Failed to initialize Gemini AI service: $e');
      rethrow;
    }
  }

  /// طرح سؤال على نموذج Gemini AI والحصول على إجابة
  /// 
  /// هذه الدالة تقوم بإرسال سؤال إلى نموذج Gemini AI للحصول على إجابة إسلامية
  /// متخصصة. الدالة تقوم بـ:
  /// 
  /// 1. بناء سؤال موجه (prompt) يحتوي على:
  ///    - تعليمات النظام (system prompt) التي تحدد دور AI كمساعد إسلامي
  ///    - السؤال المطلوب من المستخدم
  /// 
  /// 2. إرسال السؤال إلى نموذج Gemini AI
  /// 
  /// 3. التحقق من صحة الاستجابة وإرجاعها
  /// 
  /// المعاملات:
  /// - question: السؤال الذي يريد المستخدم طرحه
  /// - language: اللغة المستخدمة (ar/ur/en) لتحديد لغة الإجابة
  /// 
  /// القيمة المُرجعة:
  /// نص الإجابة من AI
  /// 
  /// الاستثناءات:
  /// - إذا لم يتم تهيئة خدمة Gemini AI
  /// - إذا فشل الاتصال بنموذج AI
  /// - إذا كانت الاستجابة فارغة أو غير صالحة
  Future<String> askQuestion(String question, {String language = 'ar'}) async {
    if (_model == null) {
      throw Exception('Gemini AI service not initialized');
    }

    try {
      // بناء سؤال موجه يحتوي على تعليمات النظام والسؤال المطلوب
      final systemPrompt = _buildSystemPrompt(language);
      final prompt = '$systemPrompt\n\n$question';
      
      // إرسال السؤال إلى نموذج Gemini AI
      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);
      
      // التحقق من وجود استجابة صحيحة
      if (response.text != null && response.text!.isNotEmpty) {
        return response.text!;
      } else {
        _logger.e('Empty response from AI. Finish reason: ${response.candidates.firstOrNull?.finishReason}');
        throw Exception('No valid response from Gemini AI');
      }
    } catch (e) {
      _logger.e('Error asking Gemini AI: $e');
      throw Exception('Failed to get AI response: $e');
    }
  }

  /// البحث الدلالي في الأسئلة الشائعة باستخدام AI
  /// 
  /// هذه الدالة تقوم بالبحث الدلالي الذكي في قاعدة بيانات الأسئلة الشائعة باستخدام
  /// نموذج Gemini AI. تعمل الدالة على فهم معنى السؤال وليس فقط البحث النصي التقليدي.
  /// 
  /// آلية العمل:
  /// 1. بناء سؤال موجه (prompt) يحتوي على السؤال المطلوب وقائمة بجميع الأسئلة الشائعة
  /// 2. إرسال السؤال إلى نموذج Gemini AI للحصول على أفضل 3 نتائج متطابقة
  /// 3. تحليل الاستجابة واستخراج معرفات الأسئلة ودرجات الثقة
  /// 4. إرجاع النتائج مرتبة حسب درجة الثقة من الأعلى للأقل
  /// 
  /// المعاملات:
  /// - query: السؤال الذي يريد المستخدم البحث عنه
  /// - faqs: قائمة بجميع الأسئلة الشائعة المتاحة للبحث فيها
  /// - language: اللغة المستخدمة في بناء السؤال الموجه (ar/ur/en)
  /// 
  /// القيمة المُرجعة:
  /// قائمة من الخرائط تحتوي على:
  /// - 'faq': السؤال الشائع المطابق
  /// - 'confidence': درجة الثقة في التطابق (من 0.0 إلى 1.0)
  /// - 'matched_text': النص الأصلي من استجابة AI
  /// 
  /// الاستثناءات:
  /// - إذا لم يتم تهيئة خدمة Gemini AI
  /// - إذا فشل الاتصال بنموذج AI
  /// - إذا تم حظر الاستجابة بواسطة فلاتر الأمان
  /// - إذا لم يتم العثور على نتائج مناسبة
  Future<List<Map<String, dynamic>>> searchFAQsWithAI(
    String query, 
    List<Map<String, dynamic>> faqs,
    {String language = 'ar'}
  ) async {
    if (_model == null) {
      throw Exception('Gemini AI service not initialized');
    }

    try {
      _logger.d('Searching FAQs with AI, query: $query, faqs count: ${faqs.length}');
      
      // بناء السؤال الموجه الذي سيتم إرساله إلى AI
      // يحتوي على السؤال المطلوب وقائمة بجميع الأسئلة الشائعة المتاحة
      final prompt = _buildFAQSearchPrompt(query, faqs, language);
      _logger.d('Using all FAQs: ${faqs.length}, prompt length: ${prompt.length}');
      
      // إرسال السؤال إلى نموذج Gemini AI
      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);
      
      _logger.d('Response received: candidates=${response.candidates.length}, finishReason=${response.candidates.firstOrNull?.finishReason}, text=non-null=${response.text != null}');
      
      // التحقق من وجود استجابة صحيحة من AI
      if (response.text != null && response.text!.isNotEmpty) {
        _logger.d('AI returned response, length: ${response.text!.length}');
        // تحليل الاستجابة واستخراج النتائج
        return _parseFAQSearchResults(response.text!, faqs);
      } else {
        // في حالة عدم وجود استجابة، تحليل سبب الفشل
        final finishReason = response.candidates.firstOrNull?.finishReason;
        _logger.e('Empty response from AI. Finish reason: $finishReason');
        if (finishReason == FinishReason.safety) {
          _logger.e('Response was blocked by safety filters');
        } else if (finishReason == FinishReason.recitation) {
          _logger.e('Response was blocked due to recitation detection');
        } else if (finishReason == FinishReason.maxTokens) {
          _logger.e('Max tokens reached');
        }
        throw Exception('No valid response from Gemini AI');
      }
    } catch (e) {
      _logger.e('Error searching FAQs with Gemini AI: $e');
      throw Exception('Failed to search FAQs with AI: $e');
    }
  }

  /// تلخيص إجابة طويلة باستخدام نموذج Gemini AI
  /// 
  /// هذه الدالة تقوم بتلخيص الإجابات الطويلة إلى نسخة مختصرة تحافظ على
  /// النقاط الأساسية. مفيدة عندما تكون الإجابة طويلة جداً ويحتاج المستخدم
  /// إلى ملخص سريع.
  /// 
  /// آلية العمل:
  /// 1. بناء سؤال موجه (prompt) يحتوي على:
  ///    - تعليمات التلخيص
  ///    - الحد الأقصى للطول المطلوب (نصف طول النص الأصلي)
  ///    - الإجابة الأصلية المراد تلخيصها
  /// 
  /// 2. إرسال السؤال إلى نموذج Gemini AI
  /// 
  /// 3. التحقق من صحة الاستجابة وإرجاع الملخص
  /// 
  /// المعاملات:
  /// - answer: الإجابة الأصلية الطويلة التي تحتاج إلى تلخيص
  /// - language: اللغة المستخدمة (ar/ur/en) لتحديد لغة الملخص
  /// 
  /// القيمة المُرجعة:
  /// نص الملخص المختصر للإجابة الأصلية
  /// 
  /// الاستثناءات:
  /// - إذا لم يتم تهيئة خدمة Gemini AI
  /// - إذا فشل الاتصال بنموذج AI
  /// - إذا كانت الاستجابة فارغة أو غير صالحة
  Future<String> summarizeAnswer(String answer, {String language = 'ar'}) async {
    if (_model == null) {
      throw Exception('Gemini AI service not initialized');
    }

    try {
      // بناء سؤال موجه للتلخيص
      final summarizePrompt = _buildSummarizePrompt(answer, language);
      final content = [Content.text(summarizePrompt)];
      
      // إرسال السؤال إلى نموذج Gemini AI
      final response = await _model!.generateContent(content);
      
      // التحقق من وجود استجابة صحيحة
      if (response.text != null && response.text!.isNotEmpty) {
        return response.text!;
      } else {
        _logger.e('Empty response from AI. Finish reason: ${response.candidates.firstOrNull?.finishReason}');
        throw Exception('No valid response from Gemini AI');
      }
    } catch (e) {
      _logger.e('Error summarizing with Gemini AI: $e');
      throw Exception('Failed to summarize answer: $e');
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
''';
    }
  }

  /// بناء السؤال الموجه (Prompt) للبحث في الأسئلة الشائعة
  /// 
  /// هذه الدالة تقوم ببناء سؤال موجه متخصص لإرساله إلى نموذج Gemini AI
  /// للبحث الدلالي في الأسئلة الشائعة. السؤال الموجه يحتوي على:
  /// 
  /// 1. تعليمات واضحة للـ AI حول كيفية البحث:
  ///    - البحث فقط في الأسئلة الشائعة الموجودة
  ///    - عدم إنشاء إجابات جديدة
  ///    - إرجاع NO_MATCH إذا لم يجد نتائج مناسبة
  /// 
  /// 2. السؤال المطلوب البحث عنه
  /// 
  /// 3. قائمة بجميع الأسئلة الشائعة المتاحة مع:
  ///    - معرف السؤال (ID)
  ///    - نص السؤال (Q)
  ///    - جزء من الإجابة (A) - محدود إلى 200 حرف لتوفير المساحة
  /// 
  /// 4. تنسيق الاستجابة المطلوب:
  ///    - معرف السؤال
  ///    - درجة الثقة (من 0.0 إلى 1.0)
  ///    - سبب التطابق
  /// 
  /// المعاملات:
  /// - query: السؤال الذي يريد المستخدم البحث عنه
  /// - faqs: قائمة بجميع الأسئلة الشائعة المتاحة
  /// - language: اللغة المستخدمة (ar/ur/en) لتحديد لغة السؤال الموجه
  /// 
  /// القيمة المُرجعة:
  /// نص السؤال الموجه الكامل جاهز للإرسال إلى AI
  String _buildFAQSearchPrompt(String query, List<Map<String, dynamic>> faqs, String language) {
    // تحويل قائمة الأسئلة الشائعة إلى نص منسق
    // كل سؤال يحتوي على: المعرف، السؤال، وجزء من الإجابة (محدود إلى 200 حرف)
    final faqList = faqs.map((faq) {
      final q = (faq['question'] as String?) ?? '';
      final a = (faq['answer'] as String?) ?? '';
      // تقليل طول الإجابة لتوفير المساحة في السؤال الموجه
      final truncatedAnswer = a.length > 200 ? '${a.substring(0, 200)}...' : a;
      return 'ID: ${faq['id']}\nQ: $q\nA: $truncatedAnswer';
    }).join('\n\n');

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

  /// بناء السؤال الموجه (Prompt) لتلخيص الإجابات الطويلة
  /// 
  /// هذه الدالة تقوم ببناء سؤال موجه متخصص لإرساله إلى نموذج Gemini AI
  /// لتلخيص الإجابات الطويلة بشكل مختصر. الدالة تقوم بـ:
  /// 
  /// 1. حساب عدد الكلمات في الإجابة الأصلية
  /// 2. تحديد الهدف: تقليل النص إلى نصف طوله تقريباً
  /// 3. بناء سؤال موجه يحتوي على:
  ///    - تعليمات واضحة حول كيفية التلخيص
  ///    - الحد الأقصى للطول المطلوب
  ///    - الإجابة الأصلية المراد تلخيصها
  /// 
  /// المعاملات:
  /// - answer: الإجابة الأصلية الطويلة التي تحتاج إلى تلخيص
  /// - language: اللغة المستخدمة (ar/ur/en) لتحديد لغة السؤال الموجه
  /// 
  /// القيمة المُرجعة:
  /// نص السؤال الموجه الكامل جاهز للإرسال إلى AI
  String _buildSummarizePrompt(String answer, String language) {
    // حساب عدد الكلمات في الإجابة الأصلية
    final wordCount = answer.split(' ').length;
    // تحديد الهدف: تقليل النص إلى نصف طوله تقريباً (مقرب للأعلى)
    final targetWords = (wordCount / 2).ceil(); // Half of original words
    
    if (language == 'ar') {
      return '''
أنت مساعد لتلخيص الإجابات. مهمتك هي تلخيص الإجابة التالية بشكل مختصر جداً.

المهم جداً:
- الملخص يجب أن يكون على الأكثر نصف طول النص الأصلي
- إذا كان النص الأصلي $wordCount كلمة، فالمطلوب تقريباً $targetWords كلمة كحد أقصى
- احذف التفاصيل غير الضرورية
- احتفظ فقط بالعناصر الأساسية والمهمة

الإجابة الأصلية:
$answer

أعطني ملخصاً مختصراً جداً يلخص النقاط الأساسية فقط:
''';
    } else if (language == 'ur') {
      return '''
آپ مختصر کرنے والے معاون ہیں۔ آپ کا کام نیچے دی گئی جواب کا بہت مختصر خلاصہ بنانا ہے۔

بہت ضروری:
- خلاصہ اصل متن کی زیادہ سے زیادہ نصف لمبائی کا ہونا چاہیے
- اگر اصل متن میں $wordCount الفاظ ہیں، تو تقریباً $targetWords الفاظ کا خلاصہ چاہیے
- غیر ضروری تفصیلات حذف کریں
- صرف بنیادی اور اہم عناصر رکھیں

اصل جواب:
$answer

بہت مختصر خلاصہ دیں جو صرف بنیادی نکات کو واضح کرے:
''';
    } else {
      return '''
You are an assistant for summarizing long answers. Your task is to create a very brief summary of the following answer.

Critical requirements:
- The summary must be at most half the length of the original text
- If the original text has $wordCount words, the summary should have approximately $targetWords words maximum
- Remove unnecessary details
- Keep only the essential and important points

Original answer:
$answer

Give me a very brief summary that covers only the key points:
''';
    }
  }

  /// تحليل استجابة AI واستخراج نتائج البحث في الأسئلة الشائعة
  /// 
  /// هذه الدالة تقوم بتحليل النص المُعاد من نموذج Gemini AI بعد البحث
  /// واستخراج المعلومات المطلوبة (معرفات الأسئلة ودرجات الثقة).
  /// 
  /// آلية العمل:
  /// 1. التحقق من وجود NO_MATCH (عدم وجود نتائج)
  /// 2. تقسيم النص إلى أسطر منفصلة
  /// 3. لكل سطر يحتوي على ID: و CONFIDENCE::
  ///    - استخدام التعبيرات النمطية (Regex) لاستخراج المعرف ودرجة الثقة
  ///    - البحث عن السؤال الشائع المقابل في القائمة الأصلية
  ///    - إضافة النتيجة إلى القائمة
  /// 4. ترتيب النتائج حسب درجة الثقة من الأعلى للأقل
  /// 5. إرجاع أفضل 3 نتائج فقط
  /// 
  /// تنسيق الاستجابة المتوقع من AI:
  /// ID: [رقم] | CONFIDENCE: [رقم عشري] | MATCH: [سبب التطابق]
  /// 
  /// مثال:
  /// ID: 123 | CONFIDENCE: 0.85 | MATCH: السؤال يتعلق بنفس الموضوع
  /// 
  /// المعاملات:
  /// - resultText: النص المُعاد من نموذج AI
  /// - faqs: قائمة بجميع الأسئلة الشائعة للبحث عن المعرفات فيها
  /// 
  /// القيمة المُرجعة:
  /// قائمة من الخرائط تحتوي على أفضل 3 نتائج مرتبة حسب الثقة
  /// كل نتيجة تحتوي على: faq, confidence, matched_text
  /// 
  /// ملاحظات:
  /// - إذا كان النص يحتوي على NO_MATCH، تُرجع قائمة فارغة
  /// - إذا فشل تحليل سطر معين، يتم تخطيه وتسجيل تحذير
  /// - يتم تجاهل أي نتائج لا تحتوي على معرفات صحيحة
  List<Map<String, dynamic>> _parseFAQSearchResults(String resultText, List<Map<String, dynamic>> faqs) {
    final results = <Map<String, dynamic>>[];
    
    // التحقق من عدم وجود نتائج مناسبة
    if (resultText.contains('NO_MATCH')) {
      return results;
    }

    // تقسيم النص إلى أسطر منفصلة للتحليل
    final lines = resultText.split('\n');
    for (final line in lines) {
      // البحث عن الأسطر التي تحتوي على معرف ودرجة ثقة
      if (line.contains('ID:') && line.contains('CONFIDENCE:')) {
        try {
          // استخدام التعبيرات النمطية لاستخراج المعرف ودرجة الثقة
          // النمط: ID: [رقم] و CONFIDENCE: [رقم عشري]
          final idMatch = RegExp(r'ID:\s*(\d+)').firstMatch(line);
          final confidenceMatch = RegExp(r'CONFIDENCE:\s*([\d.]+)').firstMatch(line);
          
          // التحقق من نجاح استخراج كلا القيمتين
          if (idMatch != null && confidenceMatch != null) {
            // تحويل المعرف ودرجة الثقة إلى أرقام
            final id = int.parse(idMatch.group(1)!);
            final confidence = double.parse(confidenceMatch.group(1)!);
            
            // البحث عن السؤال الشائع المقابل في القائمة الأصلية
            final faq = faqs.firstWhere(
              (f) => f['id'] == id,
              orElse: () => <String, dynamic>{},
            );
            
            // إضافة النتيجة إذا تم العثور على السؤال الشائع
            if (faq.isNotEmpty) {
              results.add({
                'faq': faq,
                'confidence': confidence,
                'matched_text': line,
              });
            }
          }
        } catch (e) {
          // في حالة فشل تحليل سطر معين، تسجيل تحذير والمتابعة
          _logger.w('Error parsing FAQ search result: $e');
        }
      }
    }

    // ترتيب النتائج حسب درجة الثقة من الأعلى للأقل
    results.sort((a, b) => (b['confidence'] as double).compareTo(a['confidence'] as double));
    
    // إرجاع أفضل 3 نتائج فقط
    return results.take(3).toList();
  }
}


