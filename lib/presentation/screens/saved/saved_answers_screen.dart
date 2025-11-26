import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/localization/app_strings.dart';
import '../../providers/language_provider.dart';
import '../../providers/saved_answers_provider.dart';
import '../../providers/faq_provider.dart';
import '../../navigation/app_router.dart';

class SavedAnswersScreen extends ConsumerStatefulWidget {
  const SavedAnswersScreen({super.key});

  @override
  ConsumerState<SavedAnswersScreen> createState() => _SavedAnswersScreenState();
}

class _SavedAnswersScreenState extends ConsumerState<SavedAnswersScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final savedState = ref.watch(savedAnswersProvider);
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
                        strings.savedAnswers,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: FadeTransition(
                  opacity: _animationController,
                  child: savedState.isLoading
            ? const Center(child: CircularProgressIndicator())
            : savedState.savedAnswers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.bookmark_border, size: 64, color: theme.colorScheme.onSurface.withOpacity(0.3)),
                        const SizedBox(height: 16),
                        Text(strings.noSavedAnswers, style: theme.textTheme.bodyLarge),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: savedState.savedAnswers.length,
                    itemBuilder: (context, index) {
                      final saved = savedState.savedAnswers[index];
                      final faq = faqState.faqs.where((f) => f.id == saved.faqId).firstOrNull;
                      if (faq == null) {
                        return const SizedBox.shrink();
                      }
                      return TweenAnimationBuilder(
                        tween: Tween<double>(begin: 0, end: 1),
                        duration: Duration(milliseconds: 300 + (index * 50)),
                        builder: (context, double value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, 20 * (1 - value)),
                              child: _buildSavedCard(faq, saved, theme, isArabic),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildSavedCard(faq, saved, ThemeData theme, bool isArabic) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.bookmark, size: 24, color: AppTheme.primaryColor),
        ),
        title: Text(faq.question, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(
          faq.answer.length > 100 ? '${faq.answer.substring(0, 100)}...' : faq.answer,
          style: theme.textTheme.bodySmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Icon(Icons.chevron_left, color: theme.colorScheme.onSurface.withOpacity(0.5)),
        onTap: () {
          ref.read(savedAnswersProvider.notifier).unsaveAnswer(saved.id);
        },
      ),
    );
  }
}





