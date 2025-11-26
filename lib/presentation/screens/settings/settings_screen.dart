import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/localization/app_strings.dart';
import '../../../data/models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';
import '../../navigation/app_router.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = ref.watch(localeProvider.notifier).isArabic;
    final themeMode = ref.watch(themeModeProvider);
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
                        strings.settings,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Dark Mode Setting
            Card(
              elevation: 0,
              color: theme.colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: Icon(
                  Icons.dark_mode,
                  color: theme.colorScheme.onSurface,
                ),
                title: Text(
                  strings.darkMode,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                trailing: Switch(
                  value: themeMode == ThemeMode.dark,
                  onChanged: (value) {
                    ref.read(themeModeProvider.notifier).setThemeMode(
                      value ? ThemeMode.dark : ThemeMode.light,
                    );
                  },
                  activeColor: AppTheme.primaryColor,
                ),
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Language Setting
            Card(
              elevation: 0,
              color: theme.colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: Icon(
                  Icons.language,
                  color: theme.colorScheme.onSurface,
                ),
                title: Text(
                  strings.language,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                trailing: Icon(
                  Icons.arrow_drop_down,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                onTap: () {
                  _showLanguageSelector(context, ref, isArabic, theme);
                },
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Account Setting
            _AccountCard(theme: theme, strings: strings, isArabic: isArabic),
            
            const SizedBox(height: 12),
            
            // About Setting
            Card(
              elevation: 0,
              color: theme.colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: Icon(
                  Icons.info_outline,
                  color: theme.colorScheme.onSurface,
                ),
                title: Text(
                  strings.about,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                trailing: Icon(
                  isArabic ? Icons.arrow_forward : Icons.arrow_back,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(strings.aboutApp),
                      content: Text(
                        '${strings.appName}\n${strings.appVersion}\n\n${strings.appDescription}',
                      ),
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
            ),
            
            const SizedBox(height: 24),
            
            // Logout Button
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
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
                child: Text(
                  strings.logout,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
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

  void _showLanguageSelector(BuildContext context, WidgetRef ref, bool isArabic, ThemeData theme) {
    final currentLocale = ref.read(localeProvider);
    
    // Language data with flag and native name
    final languages = [
      {'code': 'ar', 'name': 'العربية', 'flag': '🇸🇦'},
      {'code': 'en', 'name': 'English', 'flag': '🇺🇸'},
      {'code': 'ur', 'name': 'اردو', 'flag': '🇵🇰'},
      {'code': 'de', 'name': 'Deutsch', 'flag': '🇩🇪'},
      {'code': 'fr', 'name': 'Français', 'flag': '🇫🇷'},
      {'code': 'es', 'name': 'Español', 'flag': '🇪🇸'},
      {'code': 'zh', 'name': '中文', 'flag': '🇨🇳'},
    ];
    
    showDialog(
      context: context,
      builder: (context) {
        final strings = AppStrings.of(context);
        return AlertDialog(
          title: Text(strings.selectLanguage),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: languages.map((lang) {
              final isSelected = currentLocale.languageCode == lang['code'];
              return ListTile(
                leading: Text(lang['flag']!, style: const TextStyle(fontSize: 24)),
                title: Text(
                  lang['name']!,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? AppTheme.primaryColor : null,
                  ),
                ),
                trailing: isSelected
                    ? Icon(Icons.check, color: AppTheme.primaryColor)
                    : null,
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale(Locale(lang['code']!));
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
        ],
      );
      }
    );
  }
}

class _AccountCard extends StatelessWidget {
  final ThemeData theme;
  final AppStrings strings;
  final bool isArabic;

  const _AccountCard({
    required this.theme,
    required this.strings,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Consumer(
        builder: (context, ref, _) {
          final authState = ref.watch(authProvider);
          final user = authState.user;

          return ListTile(
            leading: Icon(
              Icons.account_circle_outlined,
              color: theme.colorScheme.onSurface,
            ),
            title: Text(
              strings.account,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            subtitle: user != null
                ? Text(
                    user.fullName.isNotEmpty ? user.fullName : user.email,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  )
                : null,
            trailing: Icon(
              isArabic ? Icons.arrow_forward : Icons.arrow_back,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            onTap: () {
              if (user != null) {
                _showAccountDialog(context, user, strings);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(strings.login),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }

  void _showAccountDialog(BuildContext context, User user, AppStrings strings) {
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
}

class _AccountInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _AccountInfoRow({
    required this.label,
    required this.value,
  });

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




