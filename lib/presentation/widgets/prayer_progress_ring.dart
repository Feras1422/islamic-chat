import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../core/theme/app_theme.dart';

class PrayerProgressRing extends StatelessWidget {
  final String prayerName;
  final String prayerTime;
  final double progress;
  final bool isCurrent;
  final IconData? icon;

  const PrayerProgressRing({
    super.key,
    required this.prayerName,
    required this.prayerTime,
    required this.progress,
    this.isCurrent = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isCurrent
            ? AppTheme.islamicGreen.withOpacity(0.1)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: isCurrent
            ? Border.all(
                color: AppTheme.islamicGreen,
                width: 2,
              )
            : null,
        boxShadow: isCurrent
            ? [
                BoxShadow(
                  color: AppTheme.islamicGreen.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Background circle
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (isDark 
                        ? AppTheme.darkCard 
                        : AppTheme.islamicBeige)
                        .withOpacity(0.5),
                  ),
                ),
                // Progress circle
                Transform.rotate(
                  angle: -math.pi / 2,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 6,
                    backgroundColor: theme.colorScheme.surface,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isCurrent
                          ? AppTheme.islamicGreen
                          : AppTheme.islamicGold,
                    ),
                  ),
                ),
                // Content
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null)
                      Icon(
                        icon,
                        size: 20,
                        color: isCurrent
                            ? AppTheme.islamicGreen
                            : AppTheme.islamicGold,
                      ),
                    if (icon != null) const SizedBox(height: 4),
                    Text(
                      prayerTime.split(' ')[0], // Just hour:minute
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isCurrent
                            ? AppTheme.islamicGreen
                            : AppTheme.islamicGold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            prayerName,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}






















