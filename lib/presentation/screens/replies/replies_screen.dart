import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/localization/app_strings.dart';
import '../../providers/language_provider.dart';
import '../../providers/replies_provider.dart';
import '../../navigation/app_router.dart';

class RepliesScreen extends ConsumerStatefulWidget {
  const RepliesScreen({super.key});

  @override
  ConsumerState<RepliesScreen> createState() => _RepliesScreenState();
}

class _RepliesScreenState extends ConsumerState<RepliesScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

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
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repliesState = ref.watch(repliesProvider);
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
                        strings.questionsAwaitingAnswer,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      tooltip: strings.refresh,
                      onPressed: () => ref.read(repliesProvider.notifier).refreshReplies(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FadeTransition(
                  opacity: _animationController,
                  child: repliesState.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : repliesState.error != null
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.error_outline, size: 64, color: Colors.red.withOpacity(0.5)),
                                  const SizedBox(height: 16),
                                  Text(
                                    repliesState.error!,
                                    style: theme.textTheme.bodyLarge?.copyWith(color: Colors.red),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () => ref.read(repliesProvider.notifier).refreshReplies(),
                                    icon: const Icon(Icons.refresh),
                                    label: Text(strings.refresh),
                                  ),
                                ],
                              ),
                            )
                          : repliesState.replies.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.inbox, size: 64, color: theme.colorScheme.onSurface.withOpacity(0.3)),
                                      const SizedBox(height: 16),
                                      Text(strings.noRepliesYet, style: theme.textTheme.bodyLarge),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: repliesState.replies.length,
                    itemBuilder: (context, index) {
                      final reply = repliesState.replies[index];
                      return TweenAnimationBuilder(
                        tween: Tween<double>(begin: 0, end: 1),
                        duration: Duration(milliseconds: 300 + (index * 50)),
                        builder: (context, double value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, 20 * (1 - value)),
                              child: _buildReplyCard(reply, theme, isArabic, index, strings),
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

  Widget _buildReplyCard(reply, ThemeData theme, bool isArabic, int index, AppStrings strings) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: reply.isUnread ? AppTheme.primaryColor.withOpacity(0.3) : theme.colorScheme.outline.withOpacity(0.2),
          width: reply.isUnread ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          ref.read(repliesProvider.notifier).setSelectedReply(reply);
          ref.read(repliesProvider.notifier).markAsRead(reply.id);
          _showReplyDetails(reply, theme, isArabic);
        },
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
                      color: reply.isUnread
                          ? AppTheme.primaryColor.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      reply.isUnread ? Icons.mail : Icons.mark_email_read,
                      size: 20,
                      color: reply.isUnread ? AppTheme.primaryColor : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      reply.question,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.account_circle, size: 16, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      reply.scholarEmail ?? strings.unknownScholar,
                      style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.primaryColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReplyDetails(reply, ThemeData theme, bool isArabic) {
    final strings = AppStrings.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.help_outline, color: AppTheme.primaryColor, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(reply.question, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
                      ),
                      child: Text(reply.answer, style: theme.textTheme.bodyLarge?.copyWith(height: 1.6)),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(strings.close),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
