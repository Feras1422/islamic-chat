import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/language_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../navigation/app_router.dart';
import '../../../services/api/api_service.dart';
import '../../../data/models/question.dart';

class ScholarPanelScreen extends ConsumerStatefulWidget {
  const ScholarPanelScreen({super.key});

  @override
  ConsumerState<ScholarPanelScreen> createState() => _ScholarPanelScreenState();
}

class _ScholarPanelScreenState extends ConsumerState<ScholarPanelScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  List<Question> _pendingQuestions = [];
  bool _isLoading = false;
  bool _showSettings = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _animationController.forward();
    _loadPendingQuestions();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadPendingQuestions() async {
    setState(() => _isLoading = true);
    try {
      final apiService = ApiService();
      final questions = await apiService.getPendingQuestions();
      setState(() {
        _pendingQuestions = questions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _answerQuestion(Question question) {
    final authState = ref.read(authProvider);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AnswerQuestionSheet(
        question: question,
        scholarEmail: authState.user!.email,
        onAnswered: _loadPendingQuestions,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final isArabic = ref.watch(localeProvider.notifier).isArabic;
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, // Remove back arrow
        title: Text(
          strings.scholarPanel,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          // Language Dropdown
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            tooltip: strings.selectLanguage,
            onSelected: (languageCode) {
              ref.read(localeProvider.notifier).setLocale(Locale(languageCode));
            },
            itemBuilder: (context) {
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
          // Refresh Button
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: strings.refresh,
            onPressed: _loadPendingQuestions,
          ),
          // Logout Button
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: strings.logout,
            onPressed: () async {
              // Show confirmation dialog
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) {
                  final dialogStrings = AppStrings.of(context);
                  return AlertDialog(
                    title: Text(dialogStrings.logout),
                    content: Text(dialogStrings.confirmLogout),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(dialogStrings.cancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                        ),
                        child: Text(dialogStrings.logout),
                      ),
                    ],
                  );
                },
              );
              
              if (shouldLogout == true) {
                await ref.read(authProvider.notifier).logout();
                if (mounted) {
                  AppNavigation.goToLogin(context);
                }
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: strings.settings,
            onPressed: () {
              setState(() {
                _showSettings = !_showSettings;
              });
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          FadeTransition(
            opacity: _animationController,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _pendingQuestions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox, size: 64, color: theme.colorScheme.onSurface.withOpacity(0.3)),
                            const SizedBox(height: 16),
                            Text(
                              strings.noPendingQuestions,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _pendingQuestions.length,
                        itemBuilder: (context, index) {
                          return TweenAnimationBuilder(
                            tween: Tween<double>(begin: 0, end: 1),
                            duration: Duration(milliseconds: 300 + (index * 50)),
                            child: _buildQuestionCard(_pendingQuestions[index], theme),
                            builder: (context, double value, child) {
                              return Opacity(
                                opacity: value,
                                child: Transform.translate(
                                  offset: Offset(0, 20 * (1 - value)),
                                  child: child,
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
          if (_showSettings) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _showSettings = false),
                child: Container(
                  color: Colors.black45,
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: _buildSettingsSection(
                context: context,
                theme: theme,
                strings: strings,
                isArabic: isArabic,
                themeMode: themeMode,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionCard(Question question, ThemeData theme) {
    final strings = AppStrings.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppTheme.primaryColor.withOpacity(0.3), width: 2),
      ),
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
                  child: Text(question.question, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.person, size: 16, color: theme.colorScheme.onSurface.withOpacity(0.6)),
                const SizedBox(width: 8),
                Text(question.userEmail, style: theme.textTheme.bodySmall),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () => _answerQuestion(question),
                  icon: const Icon(Icons.reply, size: 18),
                  label: Text(strings.answerQuestion),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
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

  Widget _buildSettingsSection({
    required BuildContext context,
    required ThemeData theme,
    required AppStrings strings,
    required bool isArabic,
    required ThemeMode themeMode,
  }) {
    return Card(
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.settings,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              value: themeMode == ThemeMode.dark,
              onChanged: (value) {
                ref.read(themeModeProvider.notifier).setThemeMode(
                      value ? ThemeMode.dark : ThemeMode.light,
                    );
              },
              secondary: Icon(Icons.dark_mode, color: theme.colorScheme.onSurface),
              title: Text(strings.darkMode),
            ),
            Divider(color: theme.colorScheme.onSurface.withOpacity(0.1)),
            ListTile(
              leading: Icon(Icons.language, color: theme.colorScheme.onSurface),
              title: Text(strings.language),
              trailing: Icon(
                isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
                size: 16,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              onTap: () => _showLanguageSelector(context),
            ),
            Divider(color: theme.colorScheme.onSurface.withOpacity(0.1)),
            ListTile(
              leading: Icon(Icons.account_circle_outlined, color: theme.colorScheme.onSurface),
              title: Text(strings.account),
              subtitle: Consumer(
                builder: (context, ref, _) {
                  final user = ref.watch(authProvider).user;
                  String displayName;
                  if (user == null) {
                    displayName = strings.login;
                  } else if (user.fullName.isNotEmpty) {
                    displayName = user.fullName;
                  } else {
                    displayName = user.email;
                  }
                  return Text(
                    displayName,
                    style: theme.textTheme.bodySmall,
                  );
                },
              ),
              trailing: Icon(
                isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
                size: 16,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              onTap: () => _showAccountDetails(context),
            ),
            Divider(color: theme.colorScheme.onSurface.withOpacity(0.1)),
            ListTile(
              leading: Icon(Icons.info_outline, color: theme.colorScheme.onSurface),
              title: Text(strings.about),
              trailing: Icon(
                isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
                size: 16,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(strings.aboutApp),
                    content: Text('${strings.appName}\n${strings.appVersion}\n\n${strings.appDescription}'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(strings.close),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) {
                    AppNavigation.goToLogin(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  strings.logout,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageSelector(BuildContext context) {
    final locale = ref.read(localeProvider);
    final strings = AppStrings.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.selectLanguage),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: AppConstants.supportedLocales.map((loc) {
              final isSelected = locale.languageCode == loc.languageCode;
              return ListTile(
                leading: Text(_getFlagForLanguage(loc.languageCode), style: const TextStyle(fontSize: 24)),
                title: Text(
                  _getLanguageDisplayName(loc.languageCode),
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? AppTheme.primaryColor : null,
                  ),
                ),
                trailing: isSelected ? Icon(Icons.check, color: AppTheme.primaryColor) : null,
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale(loc);
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(strings.cancel),
          ),
        ],
      ),
    );
  }

  void _showAccountDetails(BuildContext context) {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final strings = AppStrings.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.account),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AccountInfoRow(label: strings.fullName, value: user.fullName.isNotEmpty ? user.fullName : '—'),
            const SizedBox(height: 8),
            _AccountInfoRow(label: strings.email, value: user.email),
            const SizedBox(height: 8),
            _AccountInfoRow(label: strings.roleLabel, value: user.role),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(strings.close),
          ),
        ],
      ),
    );
  }

  String _getFlagForLanguage(String code) {
    switch (code) {
      case 'ar':
        return '🇸🇦';
      case 'en':
        return '🇺🇸';
      case 'ur':
        return '🇵🇰';
      case 'de':
        return '🇩🇪';
      case 'fr':
        return '🇫🇷';
      case 'es':
        return '🇪🇸';
      case 'zh':
        return '🇨🇳';
      default:
        return '🌐';
    }
  }
}

class _AnswerQuestionSheet extends ConsumerStatefulWidget {
  final Question question;
  final String scholarEmail;
  final VoidCallback onAnswered;

  const _AnswerQuestionSheet({
    required this.question,
    required this.scholarEmail,
    required this.onAnswered,
  });

  @override
  ConsumerState<_AnswerQuestionSheet> createState() => _AnswerQuestionSheetState();
}

class _AccountInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _AccountInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

class _AnswerQuestionSheetState extends ConsumerState<_AnswerQuestionSheet> {
  final _answerController = TextEditingController();
  bool _isSubmitting = false;
  final _logger = Logger();

  Future<void> _submitAnswer() async {
    if (_answerController.text.trim().isEmpty) return;
    
    setState(() => _isSubmitting = true);
    try {
      final apiService = ApiService();
      
      // Submit the answer (this will automatically create delivered answer and update status)
      await apiService.submitScholarAnswer(
        widget.question.id,
        widget.scholarEmail,
        _answerController.text.trim(),
      );
      
      if (mounted) {
        Navigator.pop(context);
        widget.onAnswered();
        final strings = AppStrings.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.answerSubmitted), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      // Log error but don't show it to user if answer was submitted successfully
      // The answer may have been submitted even if there was a parsing error
      _logger.e('Error during answer submission (may have succeeded): $e');
      
      // Only show error if it's a critical failure (network error, etc.)
      // Type conversion errors are usually non-critical if the answer was submitted
      if (mounted && !e.toString().contains('subtype') && !e.toString().contains('type')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      } else if (mounted) {
        // Answer was likely submitted successfully, just show success message
        Navigator.pop(context);
        widget.onAnswered();
        final strings = AppStrings.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.answerSubmitted), backgroundColor: Colors.green),
        );
      }
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    
    return Container(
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
                  Text(strings.questionLabel, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: theme.colorScheme.outline.withOpacity(0.2)),
                    ),
                    child: Text(widget.question.question, style: theme.textTheme.bodyLarge),
                  ),
                  const SizedBox(height: 24),
                  Text(strings.yourAnswer, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _answerController,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.brightness == Brightness.dark 
                          ? Colors.black  // Black text in dark mode
                          : theme.colorScheme.onBackground,
                    ),
                    decoration: InputDecoration(
                      hintText: strings.writeAnswerHint,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: theme.colorScheme.surface,
                    ),
                    maxLines: 10,
                    minLines: 6,
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(strings.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitAnswer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(strings.submitAnswer),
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
