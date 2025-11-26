import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_strings.dart';
import '../../providers/language_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../services/api/api_service.dart';
import '../../../services/ai/multilingual_preprocessor_service.dart';
import '../../../data/models/faq.dart';
import '../../../data/models/faq.dart' show FAQSearchResult;
import '../../../data/models/question.dart' show DeliveredAnswerSearchResult;
import '../../navigation/app_router.dart';

class AskQuestionScreen extends ConsumerStatefulWidget {
  const AskQuestionScreen({super.key});

  @override
  ConsumerState<AskQuestionScreen> createState() => _AskQuestionScreenState();
}

class _AskQuestionScreenState extends ConsumerState<AskQuestionScreen> with SingleTickerProviderStateMixin {
  final _questionController = TextEditingController();
  final _translatedQuestionController = TextEditingController();
  late AnimationController _animationController;
  bool _isLoading = false;
  bool _isSearching = false;
  bool _isTranslating = false;
  bool _enableSummary = false;
  String? _selectedTranslationLanguage;
  String? _selectedAnswerLanguage; // Language for fetching answers/summaries
  final Logger _logger = Logger();
  final MultilingualPreprocessorService _translationService = MultilingualPreprocessorService();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _animationController.forward();
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_selectedAnswerLanguage == null) {
      final locale = ref.read(localeProvider);
      _selectedAnswerLanguage = locale.languageCode;
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _translatedQuestionController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _translateQuestion() async {
    if (_questionController.text.trim().isEmpty || _selectedTranslationLanguage == null) return;
    
    setState(() => _isTranslating = true);
    
    try {
      final questionText = _questionController.text.trim();
      final translated = await _translationService.translateToLanguage(
        questionText,
        _selectedTranslationLanguage!,
      );
      
      if (mounted) {
        setState(() {
          _translatedQuestionController.text = translated;
          _isTranslating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isTranslating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Translation error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getAnswerLanguage() {
    if (_selectedAnswerLanguage != null) {
      return _selectedAnswerLanguage!;
    }
    if (_selectedTranslationLanguage != null) {
      return _selectedTranslationLanguage!;
    }
    final locale = ref.read(localeProvider);
    return locale.languageCode;
  }

  // البحث في الأسئلة والإجابات الموجودة باستخدام خوارزمية متعددة المستويات:
  // 1. البحث في الإجابات المسلمة (delivered_answers) باستخدام AI، مع fallback إلى regex
  // 2. البحث في الأسئلة الشائعة (FAQs) باستخدام AI، مع fallback إلى regex
  // 3. عرض النتائج للمستخدم مع إمكانية إرسال السؤال للعالم رغم وجود نتائج مشابهة
  Future<void> _checkExistingQuestions() async {
    final questionText = _translatedQuestionController.text.trim().isNotEmpty 
        ? _translatedQuestionController.text.trim()
        : _questionController.text.trim();
    
    if (questionText.isEmpty) return;
    
    setState(() => _isSearching = true);
    
    try {
      final apiService = ApiService();
      final query = questionText;
      final answerLanguage = _getAnswerLanguage();
      
      List<DeliveredAnswerSearchResult> deliveredResults = [];
      List<FAQSearchResult> faqResults = [];
      
      _logger.d('STEP 1: Searching delivered answers with AI search...');
      try {
        deliveredResults = await apiService.searchDeliveredAnswersWithAI(
          query,
          topK: 5,
          language: answerLanguage,
        );
        deliveredResults = _dedupeDeliveredResults(deliveredResults);
        _logger.d('Delivered answers search completed: ${deliveredResults.length} results');
      } catch (e) {
        _logger.e('AI search failed for delivered answers, falling back to regex: $e');
        try {
          final allDelivered = await apiService.getAllDeliveredAnswers(limit: 500);
          deliveredResults = _dedupeDeliveredResults(
            apiService.searchDeliveredAnswersWithRegex(query, allDelivered),
          );
          _logger.d('Regex fallback found ${deliveredResults.length} delivered answers (deduped)');
        } catch (regexError) {
          _logger.e('Regex fallback also failed: $regexError');
        }
      }
      
      _logger.d('STEP 2: Searching FAQs with AI search...');
      try {
        faqResults = await apiService.searchFAQsWithAI(
          query,
          topK: 5,
          language: answerLanguage,
        );
        faqResults = _dedupeFAQResults(faqResults);
        _logger.d('FAQs search completed: ${faqResults.length} results (after deduplication)');
      } catch (e) {
        _logger.e('AI search failed for FAQs, falling back to regex: $e');
        try {
          final faqs = await apiService.getFAQs(language: answerLanguage);
          faqResults = apiService.searchFAQsWithRegex(query, faqs);
          faqResults = _dedupeFAQResults(faqResults);
          _logger.d('Regex fallback found ${faqResults.length} FAQs (after deduplication)');
        } catch (regexError) {
          _logger.e('Regex fallback also failed: $regexError');
        }
      }
      
      if (mounted) {
        setState(() => _isSearching = false);
        
        final hasGoodDeliveredMatch = deliveredResults.isNotEmpty && deliveredResults[0].confidence > 0.6;
        final hasGoodFaqMatch = faqResults.isNotEmpty && faqResults[0].confidence > 0.6;
        
        if (deliveredResults.isNotEmpty && faqResults.isNotEmpty) {
          _showCombinedResultsModal(deliveredResults, faqResults, canSubmitAnyway: !hasGoodDeliveredMatch && !hasGoodFaqMatch);
        } else if (deliveredResults.isNotEmpty) {
          _showDeliveredAnswersModal(deliveredResults, canSubmitAnyway: !hasGoodDeliveredMatch);
        } else if (faqResults.isNotEmpty) {
          _showSearchResultsModal(faqResults, canSubmitAnyway: !hasGoodFaqMatch);
        } else {
          _submitQuestion();
        }
      }
    } catch (e) {
      setState(() => _isSearching = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  /// Normalizes a question text using regex patterns to remove duplicates
  /// Removes punctuation, normalizes whitespace, removes diacritics (for Arabic), etc.
  String _normalizeQuestion(String text) {
    if (text.isEmpty) return '';
    
    // Convert to lowercase
    String normalized = text.toLowerCase();
    
    // Remove Arabic diacritics (tashkeel) using regex
    normalized = normalized.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');
    
    // Remove all punctuation marks (including Arabic and English)
    normalized = normalized.replaceAll(RegExp('[؟?!،,.\-_:;()\\[\\]{}"\'`~@#\$%^&*+=|\\\\/<>]'), ' ');
    
    // Remove Arabic tatweel (elongation character)
    normalized = normalized.replaceAll(RegExp(r'\u0640'), '');
    
    // Normalize multiple spaces/tabs/newlines to single space
    normalized = normalized.replaceAll(RegExp(r'[\s\n\r\t]+'), ' ');
    
    // Remove leading/trailing whitespace
    normalized = normalized.trim();
    
    // Remove common Arabic question prefixes if present
    normalized = normalized.replaceAll(RegExp(r'^(ما|ماذا|من|أين|متى|كيف|لماذا|هل|أ)\s+'), '');
    
    // Remove common English question prefixes if present
    normalized = normalized.replaceAll(RegExp(r'^(what|who|where|when|why|how|is|are|do|does|did|can|could|will|would)\s+', caseSensitive: false), '');
    
    return normalized;
  }

  /// Deduplicates delivered answer results using regex-based normalization
  List<DeliveredAnswerSearchResult> _dedupeDeliveredResults(List<DeliveredAnswerSearchResult> results) {
    if (results.length <= 1) return results;

    final Map<String, DeliveredAnswerSearchResult> uniqueResults = {};

    for (final result in results) {
      final key = _normalizeQuestion(result.deliveredAnswer.question);
      if (key.isEmpty) continue; // Skip empty questions
      
      if (!uniqueResults.containsKey(key) || result.confidence > uniqueResults[key]!.confidence) {
        uniqueResults[key] = result;
      }
    }

    final deduped = uniqueResults.values.toList()
      ..sort((a, b) => b.confidence.compareTo(a.confidence));

    return deduped;
  }

  /// Deduplicates FAQ results using regex-based normalization
  List<FAQSearchResult> _dedupeFAQResults(List<FAQSearchResult> results) {
    if (results.length <= 1) return results;

    final Map<String, FAQSearchResult> uniqueResults = {};

    for (final result in results) {
      final key = _normalizeQuestion(result.faq.question);
      if (key.isEmpty) continue; // Skip empty questions
      
      if (!uniqueResults.containsKey(key) || result.confidence > uniqueResults[key]!.confidence) {
        uniqueResults[key] = result;
      }
    }

    final deduped = uniqueResults.values.toList()
      ..sort((a, b) => b.confidence.compareTo(a.confidence));

    return deduped;
  }

  void _showDeliveredAnswersModal(List<DeliveredAnswerSearchResult> results, {bool canSubmitAnyway = false}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _DeliveredAnswersSheet(
        results: results,
        userQuestion: _questionController.text.trim(),
        answerLanguage: _getAnswerLanguage(),
        canSubmitAnyway: canSubmitAnyway,
        onAskNewQuestion: () {
          Navigator.pop(context);
          _questionController.clear();
        },
        onSubmitToScholar: () {
          Navigator.pop(context);
          _submitQuestion();
        },
      ),
    );
  }

  void _showSearchResultsModal(List<FAQSearchResult> results, {bool canSubmitAnyway = false}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SearchResultsSheet(
        results: results,
        userQuestion: _questionController.text.trim(),
        answerLanguage: _getAnswerLanguage(),
        canSubmitAnyway: canSubmitAnyway,
        onAskNewQuestion: () {
          Navigator.pop(context);
          _questionController.clear();
        },
        onSubmitToScholar: () {
          Navigator.pop(context);
          _submitQuestion();
        },
      ),
    );
  }

  void _showCombinedResultsModal(
    List<DeliveredAnswerSearchResult> deliveredResults,
    List<FAQSearchResult> faqResults,
    {bool canSubmitAnyway = false}
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CombinedResultsSheet(
        deliveredResults: deliveredResults,
        faqResults: faqResults,
        userQuestion: _questionController.text.trim(),
        answerLanguage: _getAnswerLanguage(),
        canSubmitAnyway: canSubmitAnyway,
        onAskNewQuestion: () {
          Navigator.pop(context);
          _questionController.clear();
        },
        onSubmitToScholar: () {
          Navigator.pop(context);
          _submitQuestion();
        },
      ),
    );
  }

  Future<void> _submitQuestion() async {
    if (_questionController.text.trim().isEmpty) return;
    
    setState(() => _isLoading = true);
    
    try {
      final authState = ref.read(authProvider);
      final apiService = ApiService();
      
      await apiService.submitQuestion(authState.user!.email, _questionController.text.trim());
      
      if (mounted) {
        _questionController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ref.read(localeProvider.notifier).isArabic 
              ? 'تم إرسال السؤال بنجاح' 
              : 'Question submitted successfully'),
            backgroundColor: Colors.green,
          ),
        );
        AppNavigation.goBack(context);
      }
    } catch (e) {
      if (mounted) {
        final isArabic = ref.read(localeProvider.notifier).isArabic;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic
                ? 'حدث خطأ أثناء إرسال السؤال: $e'
                : 'Error submitting question: $e'
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(localeProvider.notifier).isArabic;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: DesignSystem.frameBorder,
      body: AppTheme.withFrame(
        context: context,
        child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 16, right: 16, left: 16),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        isArabic ? Icons.arrow_forward : Icons.arrow_back,
                        color: DesignSystem.iconStroke,
                      ),
                      onPressed: () => AppNavigation.goBack(context),
                    ),
                    Expanded(
                      child: Text(
                        AppStrings.of(context).askQuestion,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: DesignSystem.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: DesignSystem.neutralWarmWhite,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: DesignSystem.functionalDivider,
                          width: 1,
                        ),
                        boxShadow: DesignSystem.shadowSM,
                      ),
                      child: PopupMenuButton<String>(
                        icon: Icon(
                          Icons.language,
                          color: DesignSystem.iconStroke,
                          size: 20,
                        ),
                        padding: EdgeInsets.zero,
                        onSelected: (languageCode) {
                          setState(() {
                            _selectedAnswerLanguage = languageCode;
                          });
                          ref.read(localeProvider.notifier).setLocale(Locale(languageCode));
                        },
                        itemBuilder: (context) {
                          final locale = ref.read(localeProvider);
                          return AppConstants.supportedLocales.map((loc) {
                            final isSelected = locale.languageCode == loc.languageCode;
                            return PopupMenuItem(
                              value: loc.languageCode,
                              child: Row(
                                children: [
                                  Text(_getLanguageDisplayName(loc.languageCode)),
                                  if (isSelected) ...[
                                    const Spacer(),
                                    Icon(Icons.check, color: AppTheme.primaryColor, size: 20),
                                  ],
                                ],
                              ),
                            );
                          }).toList();
                        },
                      ),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: Container(
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _enableSummary,
                          onChanged: (value) {
                            setState(() {
                              _enableSummary = value ?? false;
                              if (!_enableSummary) {
                                _selectedTranslationLanguage = null;
                                _translatedQuestionController.clear();
                              }
                            });
                          },
                          activeColor: DesignSystem.primaryDarkGreen,
                        ),
                        Text(
                          AppStrings.of(context).summarize,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: DesignSystem.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    
                    if (_enableSummary) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: DesignSystem.neutralWarmWhite,
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: DesignSystem.functionalDivider,
                                  width: 1.5,
                                ),
                                boxShadow: DesignSystem.shadowSM,
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedTranslationLanguage,
                                  hint: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20),
                                    child: Text(
                                      isArabic ? 'اختر اللغة للترجمة' : 'Select translation language',
                                      style: TextStyle(
                                        color: DesignSystem.textPlaceholder,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  items: AppConstants.supportedLocales.map((locale) {
                                    return DropdownMenuItem(
                                      value: locale.languageCode,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 20),
                                        child: Text(_getLanguageDisplayName(locale.languageCode)),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedTranslationLanguage = value;
                                      _translatedQuestionController.clear();
                                    });
                                  },
                                  isExpanded: true,
                                  icon: Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: Icon(
                                      Icons.arrow_drop_down,
                                      color: DesignSystem.iconStroke,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_selectedTranslationLanguage != null && _questionController.text.trim().isNotEmpty)
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: DesignSystem.primaryMediumGreen,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppTheme.islamicGold,
                                  width: 2,
                                ),
                                boxShadow: DesignSystem.shadowSM,
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: _isTranslating ? null : _translateQuestion,
                                  borderRadius: BorderRadius.circular(24),
                                  child: Center(
                                    child: _isTranslating
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                        : Icon(
                                            Icons.translate,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      
                      if (_translatedQuestionController.text.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: DesignSystem.neutralBeigeLight,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: DesignSystem.primaryMediumGreen,
                              width: 1.5,
                            ),
                            boxShadow: DesignSystem.shadowSM,
                          ),
                          child: TextField(
                            controller: _translatedQuestionController,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.brightness == Brightness.dark 
                                  ? Colors.black  // Black text in dark mode
                                  : theme.colorScheme.onBackground,
                            ),
                            decoration: InputDecoration(
                              hintText: isArabic ? 'السؤال المترجم (يمكنك تعديله)' : 'Translated question (you can edit)',
                              hintStyle: TextStyle(
                                color: DesignSystem.textPlaceholder,
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              prefixIcon: Icon(
                                Icons.translate,
                                color: DesignSystem.primaryMediumGreen,
                                size: 20,
                              ),
                            ),
                            textDirection: _selectedTranslationLanguage == 'ar' || _selectedTranslationLanguage == 'ur'
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            maxLines: null,
                          ),
                        ),
                      ],
                    ],
                    
                    const SizedBox(height: 12),
                    
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: DesignSystem.neutralWarmWhite,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: DesignSystem.functionalDivider,
                                width: 1.5,
                              ),
                              boxShadow: DesignSystem.shadowSM,
                            ),
                            child: TextField(
                              controller: _questionController,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.brightness == Brightness.dark 
                                    ? Colors.black  // Black text in dark mode
                                    : theme.colorScheme.onBackground,
                              ),
                              decoration: InputDecoration(
                                hintText: AppStrings.of(context).typeYourQuestion,
                                hintStyle: TextStyle(
                                  color: DesignSystem.textPlaceholder,
                                  fontSize: 16,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 14,
                                ),
                              ),
                              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                              maxLines: null,
                              onChanged: (value) {
                                if (_translatedQuestionController.text.isNotEmpty) {
                                  setState(() {
                                    _translatedQuestionController.clear();
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: DesignSystem.primaryDarkGreen,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.islamicGold,
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: DesignSystem.primaryDarkGreen.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: (_isLoading || _isSearching) ? null : _checkExistingQuestions,
                              borderRadius: BorderRadius.circular(28),
                              child: Center(
                                child: _isLoading || _isSearching
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : Icon(
                                        Icons.send,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }

  String _getLanguageDisplayName(String langCode) {
    switch (langCode) {
      case 'ar':
        return 'العربية';
      case 'ur':
        return 'اردو';
      case 'de':
        return 'Deutsch';
      case 'fr':
        return 'Français';
      case 'es':
        return 'Español';
      case 'zh':
        return '中文';
      default:
        return 'English';
    }
  }
}

class _SearchResultsSheet extends ConsumerStatefulWidget {
  final List<FAQSearchResult> results;
  final String userQuestion;
  final String answerLanguage; // Language for answers/summaries
  final bool canSubmitAnyway; // Show submit option if confidence ≤ 60%
  final VoidCallback onAskNewQuestion;
  final VoidCallback onSubmitToScholar;

  const _SearchResultsSheet({
    required this.results,
    required this.userQuestion,
    required this.answerLanguage,
    this.canSubmitAnyway = false,
    required this.onAskNewQuestion,
    required this.onSubmitToScholar,
  });

  @override
  ConsumerState<_SearchResultsSheet> createState() => _SearchResultsSheetState();
}

class _SearchResultsSheetState extends ConsumerState<_SearchResultsSheet> {
  final Map<int, String?> _summarizedAnswers = {};
  final Map<int, bool> _isSummarizing = {};

  Future<void> _summarizeAnswer(FAQ faq, int index) async {
    setState(() {
      _isSummarizing[index] = true;
      _summarizedAnswers[index] = null;
    });

    try {
      final apiService = ApiService();
      final language = widget.answerLanguage;
      
      final summary = await apiService.summarizeAnswer(faq.answer, language: language);
      
      if (mounted) {
        setState(() {
          _summarizedAnswers[index] = summary;
          _isSummarizing[index] = false;
        });
      }
    } catch (e) {
      setState(() {
        _isSummarizing[index] = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isArabic ? 'فشل إنشاء الملخص' : 'Failed to generate summary'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.read(localeProvider.notifier).isArabic;
    final theme = Theme.of(context);
    
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic ? 'أسئلة مشابهة موجودة' : 'Similar Questions Found',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.results.length == 1
                              ? (isArabic ? 'سؤال مشابه واحد' : '1 similar question')
                              : (isArabic 
                                ? '${widget.results.length} أسئلة مشابهة' 
                                : '${widget.results.length} similar questions'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                          if (widget.canSubmitAnyway && widget.results.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              isArabic 
                                ? 'مطابقة ${(widget.results[0].confidence * 100).toStringAsFixed(0)}% - يمكنك إرسال السؤال للعالم'
                                : '${(widget.results[0].confidence * 100).toStringAsFixed(0)}% match - You can submit to scholar',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.orange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: widget.onAskNewQuestion,
                      icon: Icon(Icons.add_circle_outline),
                      label: Text(isArabic ? 'اسأل جديد' : 'Ask New'),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: widget.results.length,
                  itemBuilder: (context, index) {
                    final result = widget.results[index];
                    final faq = result.faq;
                    final hasSummary = _summarizedAnswers[index] != null;
                    final isSummarizing = _isSummarizing[index] ?? false;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ExpansionTile(
                        leading: Icon(
                          Icons.help_outline,
                          color: AppTheme.primaryColor,
                        ),
                        title: Text(
                          faq.question,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Row(
                          children: [
                            Icon(Icons.check_circle, size: 14, color: Colors.green),
                            const SizedBox(width: 4),
                            Text(
                              '${(result.confidence * 100).toStringAsFixed(0)}% ${isArabic ? 'مطابقة' : 'match'}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (hasSummary)
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isArabic ? 'ملخص' : 'Summary',
                                        style: theme.textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        _summarizedAnswers[index]!,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                      const SizedBox(height: 16),
                                      Divider(),
                                    ],
                                  ),
                                
                                Text(
                                  isArabic ? 'الإجابة الكاملة' : 'Full Answer',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  faq.answer,
                                  style: theme.textTheme.bodyMedium,
                                ),
                                
                                const SizedBox(height: 16),
                                
                                // Summarize button
                                if (!hasSummary)
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: isSummarizing 
                                        ? null 
                                        : () => _summarizeAnswer(faq, index),
                                      icon: isSummarizing
                                        ? SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          )
                                        : Icon(Icons.summarize),
                                      label: Text(
                                        isArabic ? 'تلخيص الإجابة' : 'Summarize Answer',
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (widget.canSubmitAnyway)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: theme.colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: widget.onSubmitToScholar,
                      icon: const Icon(Icons.send),
                      label: Text(
                        isArabic ? 'إرسال السؤال للعالم' : 'Submit to Scholar',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  bool get isArabic => ref.watch(localeProvider.notifier).isArabic;
}

// Delivered Answers Modal Sheet
class _DeliveredAnswersSheet extends ConsumerStatefulWidget {
  final List<DeliveredAnswerSearchResult> results;
  final String userQuestion;
  final String answerLanguage; // Language for answers
  final bool canSubmitAnyway; // Show submit option if confidence ≤ 60%
  final VoidCallback onAskNewQuestion;
  final VoidCallback onSubmitToScholar;

  const _DeliveredAnswersSheet({
    required this.results,
    required this.userQuestion,
    required this.answerLanguage,
    this.canSubmitAnyway = false,
    required this.onAskNewQuestion,
    required this.onSubmitToScholar,
  });

  @override
  ConsumerState<_DeliveredAnswersSheet> createState() => _DeliveredAnswersSheetState();
}

class _DeliveredAnswersSheetState extends ConsumerState<_DeliveredAnswersSheet> {
  @override
  Widget build(BuildContext context) {
    final isArabic = ref.read(localeProvider.notifier).isArabic;
    final theme = Theme.of(context);
    
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic ? 'سؤال مشابه تم الإجابة عليه' : 'Similar Question Already Answered',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.results.length == 1
                              ? (isArabic ? 'إجابة واحدة موجودة' : '1 answer found')
                              : (isArabic 
                                ? '${widget.results.length} إجابات موجودة' 
                                : '${widget.results.length} answers found'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                          if (widget.canSubmitAnyway && widget.results.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              isArabic 
                                ? 'مطابقة ${(widget.results[0].confidence * 100).toStringAsFixed(0)}% - يمكنك إرسال السؤال للعالم'
                                : '${(widget.results[0].confidence * 100).toStringAsFixed(0)}% match - You can submit to scholar',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.orange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: widget.onAskNewQuestion,
                      icon: Icon(Icons.add_circle_outline),
                      label: Text(isArabic ? 'اسأل جديد' : 'Ask New'),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: widget.results.length,
                  itemBuilder: (context, index) {
                    final result = widget.results[index];
                    final delivered = result.deliveredAnswer;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ExpansionTile(
                        leading: Icon(
                          Icons.question_answer,
                          color: Colors.green,
                        ),
                        title: Text(
                          delivered.question,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Row(
                          children: [
                            Icon(Icons.check_circle, size: 14, color: Colors.green),
                            const SizedBox(width: 4),
                            Text(
                              '${(result.confidence * 100).toStringAsFixed(0)}% ${isArabic ? 'مطابقة' : 'match'}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isArabic ? 'الإجابة' : 'Answer',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  delivered.answer,
                                  style: theme.textTheme.bodyMedium,
                                ),
                                if (delivered.scholarEmail != null) ...[
                                  const SizedBox(height: 16),
                                  Divider(),
                                  Row(
                                    children: [
                                      Icon(Icons.school, size: 16, color: AppTheme.islamicGold),
                                      const SizedBox(width: 8),
                                      Text(
                                        isArabic ? 'من: ${delivered.scholarEmail}' : 'From: ${delivered.scholarEmail}',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (widget.canSubmitAnyway)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: theme.colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: widget.onSubmitToScholar,
                      icon: const Icon(Icons.send),
                      label: Text(
                        isArabic ? 'إرسال السؤال للعالم' : 'Submit to Scholar',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CombinedResultsSheet extends ConsumerStatefulWidget {
  final List<DeliveredAnswerSearchResult> deliveredResults;
  final List<FAQSearchResult> faqResults;
  final String userQuestion;
  final String answerLanguage;
  final bool canSubmitAnyway;
  final VoidCallback onAskNewQuestion;
  final VoidCallback onSubmitToScholar;

  const _CombinedResultsSheet({
    required this.deliveredResults,
    required this.faqResults,
    required this.userQuestion,
    required this.answerLanguage,
    this.canSubmitAnyway = false,
    required this.onAskNewQuestion,
    required this.onSubmitToScholar,
  });

  @override
  ConsumerState<_CombinedResultsSheet> createState() => _CombinedResultsSheetState();
}

class _CombinedResultsSheetState extends ConsumerState<_CombinedResultsSheet> {
  final Map<int, String?> _summarizedAnswers = {};
  final Map<int, bool> _isSummarizing = {};

  Future<void> _summarizeAnswer(FAQ faq, int index) async {
    setState(() {
      _isSummarizing[index] = true;
      _summarizedAnswers[index] = null;
    });

    try {
      final apiService = ApiService();
      final summary = await apiService.summarizeAnswer(faq.answer, language: widget.answerLanguage);
      
      if (mounted) {
        setState(() {
          _summarizedAnswers[index] = summary;
          _isSummarizing[index] = false;
        });
      }
    } catch (e) {
      setState(() {
        _isSummarizing[index] = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isArabic ? 'فشل إنشاء الملخص' : 'Failed to generate summary'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.read(localeProvider.notifier).isArabic;
    final theme = Theme.of(context);
    final totalResults = widget.deliveredResults.length + widget.faqResults.length;
    
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic ? 'نتائج البحث' : 'Search Results',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isArabic 
                              ? '${widget.deliveredResults.length} إجابة + ${widget.faqResults.length} سؤال متكرر'
                              : '${widget.deliveredResults.length} answers + ${widget.faqResults.length} FAQs',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                          if (widget.canSubmitAnyway && totalResults > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              isArabic 
                                ? 'مطابقة منخفضة - يمكنك إرسال السؤال للعالم'
                                : 'Low match - You can submit to scholar',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.orange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: widget.onAskNewQuestion,
                      icon: Icon(Icons.add_circle_outline),
                      label: Text(isArabic ? 'اسأل جديد' : 'Ask New'),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    if (widget.deliveredResults.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Icon(Icons.question_answer, color: Colors.green, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              isArabic ? 'إجابات من العلماء' : 'Scholar Answers',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...widget.deliveredResults.map((result) {
                        final delivered = result.deliveredAnswer;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ExpansionTile(
                            leading: Icon(Icons.question_answer, color: Colors.green),
                            title: Text(
                              delivered.question,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Row(
                              children: [
                                Icon(Icons.check_circle, size: 14, color: Colors.green),
                                const SizedBox(width: 4),
                                Text(
                                  '${(result.confidence * 100).toStringAsFixed(0)}% ${isArabic ? 'مطابقة' : 'match'}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isArabic ? 'الإجابة' : 'Answer',
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      delivered.answer,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    if (delivered.scholarEmail != null) ...[
                                      const SizedBox(height: 16),
                                      Divider(),
                                      Row(
                                        children: [
                                          Icon(Icons.school, size: 16, color: AppTheme.islamicGold),
                                          const SizedBox(width: 8),
                                          Text(
                                            isArabic ? 'من: ${delivered.scholarEmail}' : 'From: ${delivered.scholarEmail}',
                                            style: theme.textTheme.bodySmall?.copyWith(
                                              color: theme.colorScheme.onSurface.withOpacity(0.7),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                    ],
                    
                    if (widget.faqResults.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12, top: 8),
                        child: Row(
                          children: [
                            Icon(Icons.help_outline, color: AppTheme.primaryColor, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              isArabic ? 'أسئلة متكررة' : 'Frequently Asked Questions',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...widget.faqResults.asMap().entries.map((entry) {
                        final index = entry.key;
                        final result = entry.value;
                        final faq = result.faq;
                        final hasSummary = _summarizedAnswers[index] != null;
                        final isSummarizing = _isSummarizing[index] ?? false;
                        
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ExpansionTile(
                            leading: Icon(Icons.help_outline, color: AppTheme.primaryColor),
                            title: Text(
                              faq.question,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Row(
                              children: [
                                Icon(Icons.check_circle, size: 14, color: Colors.green),
                                const SizedBox(width: 4),
                                Text(
                                  '${(result.confidence * 100).toStringAsFixed(0)}% ${isArabic ? 'مطابقة' : 'match'}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (hasSummary)
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isArabic ? 'ملخص' : 'Summary',
                                            style: theme.textTheme.titleSmall?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.primaryColor,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            _summarizedAnswers[index]!,
                                            style: theme.textTheme.bodyMedium,
                                          ),
                                          const SizedBox(height: 16),
                                          Divider(),
                                        ],
                                      ),
                                    
                                    Text(
                                      isArabic ? 'الإجابة الكاملة' : 'Full Answer',
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      faq.answer,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    // Summarize button
                                    if (!hasSummary)
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          onPressed: isSummarizing 
                                            ? null 
                                            : () => _summarizeAnswer(faq, index),
                                          icon: isSummarizing
                                            ? SizedBox(
                                                width: 16,
                                                height: 16,
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              )
                                            : Icon(Icons.summarize),
                                          label: Text(
                                            isArabic ? 'تلخيص الإجابة' : 'Summarize Answer',
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
              
              // Submit to Scholar button (when confidence ≤ 60%)
              if (widget.canSubmitAnyway)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: theme.colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: widget.onSubmitToScholar,
                      icon: const Icon(Icons.send),
                      label: Text(
                        isArabic ? 'إرسال السؤال للعالم' : 'Submit to Scholar',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  bool get isArabic => ref.watch(localeProvider.notifier).isArabic;
}

