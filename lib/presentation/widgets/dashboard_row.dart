import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class DashboardRow extends StatelessWidget {
  final IconData icon;
  final String titleAr;
  final String titleEn;
  final VoidCallback? onTap;
  final Color? color;

  const DashboardRow({
    super.key,
    required this.icon,
    required this.titleAr,
    required this.titleEn,
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';
    final isUrdu = locale.languageCode == 'ur';
    
    return Card(
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Icon Container
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor.withOpacity(0.8),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: color ?? AppTheme.primaryColor,
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Title
              Expanded(
                child: Text(
                  isArabic || isUrdu ? titleAr : titleEn,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              
              // Arrow Icon
              Icon(
                isArabic || isUrdu ? Icons.arrow_forward : Icons.arrow_back,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


