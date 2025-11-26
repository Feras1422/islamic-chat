import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../providers/language_provider.dart';

class LanguageSelector extends ConsumerWidget {
  final bool isCompact;
  
  const LanguageSelector({super.key, this.isCompact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);
    final theme = Theme.of(context);

    if (isCompact) {
      return PopupMenuButton<String>(
        icon: const Icon(Icons.language),
        onSelected: (languageCode) {
          ref.read(localeProvider.notifier).setLocale(Locale(languageCode));
        },
        itemBuilder: (context) => _buildLanguageMenuItems(ref, currentLocale),
      );
    }

    return DropdownButton<Locale>(
      value: currentLocale,
      items: AppConstants.supportedLocales.map((locale) {
        return DropdownMenuItem<Locale>(
          value: locale,
          child: Row(
            children: [
              _getLanguageFlag(locale.languageCode),
              const SizedBox(width: 8),
              Text(_getLanguageName(locale.languageCode)),
            ],
          ),
        );
      }).toList(),
      onChanged: (Locale? newLocale) {
        if (newLocale != null) {
          ref.read(localeProvider.notifier).setLocale(newLocale);
        }
      },
    );
  }

  List<PopupMenuEntry<String>> _buildLanguageMenuItems(WidgetRef ref, Locale currentLocale) {
    return AppConstants.supportedLocales.map((locale) {
      final isSelected = locale.languageCode == currentLocale.languageCode;
      
      return PopupMenuItem<String>(
        value: locale.languageCode,
        child: Row(
          children: [
            _getLanguageFlag(locale.languageCode),
            const SizedBox(width: 8),
            Text(_getLanguageName(locale.languageCode)),
            if (isSelected) ...[
              const Spacer(),
              Icon(Icons.check, size: 20, color: AppTheme.primaryColor),
            ],
          ],
        ),
      );
    }).toList();
  }

  Widget _getLanguageFlag(String languageCode) {
    const flagMap = {
      'ar': '🇸🇦',
      'en': '🇺🇸',
      'ur': '🇵🇰',
      'de': '🇩🇪',
      'fr': '🇫🇷',
      'es': '🇪🇸',
      'zh': '🇨🇳',
    };
    
    return Text(flagMap[languageCode] ?? '🌐', style: const TextStyle(fontSize: 20));
  }

  String _getLanguageName(String languageCode) {
    const nameMap = {
      'ar': 'العربية',
      'en': 'English',
      'ur': 'اردو',
      'de': 'Deutsch',
      'fr': 'Français',
      'es': 'Español',
      'zh': '中文',
    };
    
    return nameMap[languageCode] ?? languageCode.toUpperCase();
  }
}

