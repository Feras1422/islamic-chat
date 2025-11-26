import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/localization/app_strings.dart';
import '../../../services/api/api_service.dart';
import '../../providers/language_provider.dart';
import '../../providers/faq_provider.dart';
import '../../providers/saved_answers_provider.dart';
import '../../navigation/app_router.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_button.dart';

class FAQScreen extends ConsumerStatefulWidget {
  const FAQScreen({super.key});

  @override
  ConsumerState<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends ConsumerState<FAQScreen> with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late AnimationController _animationController;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    // Cancel previous timer
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      ref.read(faqProvider.notifier).clearSearch();
      return;
    }

    // Debounce: Only perform search after user stops typing for 800ms
    _debounceTimer = Timer(const Duration(milliseconds: 800), () {
      final language = ref.read(localeProvider.notifier).isArabic ? 'ar' : 'en';
      ref.read(faqProvider.notifier).searchFAQs(query, language: language);
    });
  }

  void _performSearch(String query) {
    // This method is kept for backward compatibility but won't be called directly
    _onSearchChanged(query);
  }

  @override
  Widget build(BuildContext context) {
    final faqState = ref.watch(faqProvider);
    final isArabic = ref.watch(localeProvider.notifier).isArabic;
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);

    return Scaffold(
      backgroundColor: DesignSystem.frameBorder,
      body: AppTheme.withFrame(
        context: context,
        child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.only(top: 16, right: 16, left: 16),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        isArabic ? Icons.arrow_forward : Icons.arrow_back,
                        color: theme.colorScheme.onBackground,
                      ),
                      onPressed: () => AppNavigation.goBack(context),
                    ),
                    Expanded(
                      child: Text(
                        strings.faq,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: FadeTransition(
                  opacity: _animationController,
                  child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: CustomTextField(
                controller: _searchController,
                labelText: strings.search,
                hintText: strings.searchForQuestion,
                onChanged: _onSearchChanged,
                prefixIcon: const Icon(Icons.search),
                textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
              ),
            ),

            // Content
            Expanded(
              child: faqState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : faqState.error != null
                      ? Center(child: Text('Error: ${faqState.error}'))
                      : faqState.searchQuery != null
                          ? _buildSearchResults(faqState, theme, isArabic, strings)
                          : _buildAllFAQs(faqState, theme, isArabic, strings),
            ),
          ],
                  ),
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildAllFAQs(dynamic faqState, ThemeData theme, bool isArabic, AppStrings strings) {
    if (faqState.faqs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.help_outline, size: 64, color: theme.colorScheme.onSurface.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text(
              strings.noFAQs,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: faqState.faqs.length,
      itemBuilder: (context, index) {
        final faq = faqState.faqs[index];
        return TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: 300 + (index * 50)),
          builder: (context, double value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: _buildFAQCard(faq, theme, isArabic, index),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSearchResults(dynamic faqState, ThemeData theme, bool isArabic, AppStrings strings) {
    if (faqState.searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: theme.colorScheme.onSurface.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text(
              strings.noResultsFound,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: faqState.searchResults.length,
      itemBuilder: (context, index) {
        final result = faqState.searchResults[index];
        return TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: 200 + (index * 50)),
          builder: (context, double value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: _buildSearchResultCard(result, theme, isArabic, index),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFAQCard(dynamic faq, ThemeData theme, bool isArabic, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showFAQDetails(faq, theme, isArabic),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.help_outline, size: 20, color: AppTheme.primaryColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      faq.question,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(Icons.chevron_left, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                ],
              ),
              if (faq.tagList.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: faq.tagList.take(3).map<Widget>((tag) {
                    return Chip(
                      label: Text(tag),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                      labelStyle: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.primaryColor,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResultCard(dynamic result, ThemeData theme, bool isArabic, int index) {
    final faq = result.faq;
    final confidence = result.confidence;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: confidence >= 0.7
              ? Colors.green.withOpacity(0.3)
              : confidence >= 0.5
                  ? Colors.orange.withOpacity(0.3)
                  : theme.colorScheme.outline.withOpacity(0.2),
          width: 2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showFAQDetails(faq, theme, isArabic),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: confidence >= 0.7
                          ? Colors.green.withOpacity(0.1)
                          : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      confidence >= 0.7 ? Icons.check_circle : Icons.info,
                      size: 20,
                      color: confidence >= 0.7 ? Colors.green : Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      faq.question,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (faq.tagList.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: faq.tagList.take(3).map<Widget>((tag) {
                    return Chip(
                      label: Text(tag),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      backgroundColor: confidence >= 0.7
                          ? Colors.green.withOpacity(0.1)
                          : Colors.orange.withOpacity(0.1),
                      labelStyle: TextStyle(
                        fontSize: 11,
                        color: confidence >= 0.7 ? Colors.green : Colors.orange,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showFAQDetails(dynamic faq, ThemeData theme, bool isArabic) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FAQDetailSheet(faq: faq, isArabic: isArabic),
    );
  }
}

class _FAQDetailSheet extends ConsumerStatefulWidget {
  final dynamic faq;
  final bool isArabic;

  const _FAQDetailSheet({required this.faq, required this.isArabic});

  @override
  ConsumerState<_FAQDetailSheet> createState() => _FAQDetailSheetState();
}

class _FAQDetailSheetState extends ConsumerState<_FAQDetailSheet> {
  String? _summarizedAnswer;
  bool _isGeneratingSummary = false;

  Future<void> _generateSummary() async {
    setState(() {
      _isGeneratingSummary = true;
      _summarizedAnswer = null;
    });

    try {
      final apiService = ApiService();
      
      // Get current language from provider (supports ar, en, ur)
      final locale = ref.read(localeProvider);
      String language;
      
      if (locale.languageCode == 'ar') {
        language = 'ar';
      } else if (locale.languageCode == 'ur') {
        language = 'ur';
      } else {
        language = 'en';
      }
      
      final summary = await apiService.summarizeAnswer(widget.faq.answer, language: language);
      
      setState(() {
        _summarizedAnswer = summary;
        _isGeneratingSummary = false;
      });
    } catch (e) {
      setState(() {
        _isGeneratingSummary = false;
      });
      
      if (mounted) {
        final strings = AppStrings.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(strings.failedToGenerateSummary),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final savedAnswersState = ref.watch(savedAnswersProvider);
    final isSaved = savedAnswersState.savedAnswers.any((sa) => sa.faqId == widget.faq.id);

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 16),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question
                  Row(
                    children: [
                      Icon(Icons.help_outline, color: AppTheme.primaryColor, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.faq.question,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Answer
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_summarizedAnswer != null) ...[
                          Text(
                            strings.summary,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _summarizedAnswer!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.5,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Divider(color: theme.colorScheme.outline.withOpacity(0.2)),
                          const SizedBox(height: 8),
                          Text(
                            strings.fullAnswer,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Text(
                          widget.faq.answer,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Tags
                  if (widget.faq.tagList.isNotEmpty) ...[
                    Text(
                      strings.topics,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.faq.tagList.map<Widget>((tag) {
                        return Chip(
                          label: Text(tag),
                          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                          labelStyle: const TextStyle(color: AppTheme.primaryColor),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2))),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Summary and Save buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isGeneratingSummary ? null : _generateSummary,
                        icon: _isGeneratingSummary 
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(_summarizedAnswer != null ? Icons.summarize : Icons.summarize_outlined),
                        label: Text(
                          _summarizedAnswer != null ? strings.resummarize : strings.summarize
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (isSaved) {
                            final savedAnswer = savedAnswersState.savedAnswers.firstWhere((sa) => sa.faqId == widget.faq.id);
                            ref.read(savedAnswersProvider.notifier).unsaveAnswer(savedAnswer.id);
                          } else {
                            ref.read(savedAnswersProvider.notifier).saveAnswer(widget.faq.id);
                          }
                        },
                        icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border, size: 20),
                        label: Text(isSaved ? strings.savedStatus : strings.save),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSaved ? Colors.grey : AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Close button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(strings.close),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
