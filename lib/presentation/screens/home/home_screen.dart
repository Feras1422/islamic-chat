import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/utils/responsive.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../navigation/app_router.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/animated_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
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
    final authState = ref.watch(authProvider);
    final locale = ref.watch(localeProvider);
    final isArabic = ref.watch(localeProvider.notifier).isArabic;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final strings = AppStrings.of(context);
    final responsive = Responsive(context);

    return Scaffold(
      backgroundColor: DesignSystem.frameBorder,
      body: AppTheme.withFrame(
        context: context,
        child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.isMobile ? 20 : responsive.isTablet ? 32 : 48,
                    vertical: responsive.isMobile ? 16 : 24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: responsive.maxContentWidth,
                      ),
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: SlideTransition(
                          position: _slideAnimation,
                          child: Column(
                            children: [
                              _buildTopBar(context, isArabic, theme, responsive),
                              
                              SizedBox(height: responsive.getResponsiveSpacing(24, tablet: 32)),
                              
                              Text(
                                strings.howCanWeHelp,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isDark 
                                      ? Colors.white.withOpacity(0.95)
                                      : DesignSystem.textPrimary,
                                  fontSize: responsive.getResponsiveFontSize(22, tablet: 26, desktop: 28),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              
                              SizedBox(height: responsive.getResponsiveSpacing(24, tablet: 32)),
                              
                              Container(
                                padding: EdgeInsets.all(responsive.isMobile ? 14 : 16),
                                decoration: BoxDecoration(
                                  color: isDark 
                                      ? theme.colorScheme.surface.withOpacity(0.5)
                                      : DesignSystem.neutralBeigeLight,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: GradientButton(
                                    text: strings.askNow,
                                    onPressed: () => AppNavigation.goToAskQuestion(context),
                                    icon: Icons.send,
                                    gradientColors: AppTheme.greenGradient,
                                  ),
                                ),
                              ),
                              
                              SizedBox(height: responsive.getResponsiveSpacing(24, tablet: 32)),
                              
                              Align(
                                alignment: isArabic ? Alignment.centerRight : Alignment.centerLeft,
                                child: Text(
                                  strings.quickLinks,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: isDark 
                                        ? Colors.white.withOpacity(0.9)
                                        : DesignSystem.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              
                              SizedBox(height: responsive.getResponsiveSpacing(12, tablet: 16)),
                          
                          _buildQuickLinkCard(
                            context: context,
                            isArabic: isArabic,
                            icon: Icons.help_outline,
                            title: strings.faq,
                            subtitle: strings.faqSubtitle,
                            onTap: () => AppNavigation.goToFAQ(context),
                            theme: theme,
                            isDark: isDark,
                            responsive: responsive,
                          ),
                          
                          SizedBox(height: responsive.getResponsiveSpacing(10, tablet: 12)),
                          
                          _buildQuickLinkCard(
                            context: context,
                            isArabic: isArabic,
                            icon: Icons.bookmark_outline,
                            title: strings.savedAnswers,
                            subtitle: strings.savedAnswersSubtitle,
                            onTap: () => AppNavigation.goToSavedAnswers(context),
                            theme: theme,
                            isDark: isDark,
                            responsive: responsive,
                          ),
                          
                          SizedBox(height: responsive.getResponsiveSpacing(10, tablet: 12)),
                          
                          _buildQuickLinkCard(
                            context: context,
                            isArabic: isArabic,
                            icon: Icons.chat_bubble_outline,
                            title: strings.questionsAwaitingAnswer,
                            subtitle: null,
                            onTap: () => AppNavigation.goToReplies(context),
                            theme: theme,
                            isDark: isDark,
                            responsive: responsive,
                          ),
                          
                          SizedBox(height: responsive.getResponsiveSpacing(10, tablet: 12)),
                          
                          _buildQuickLinkCard(
                            context: context,
                            isArabic: isArabic,
                            icon: Icons.groups,
                            title: strings.scholarDirectory,
                            subtitle: null,
                            onTap: () => AppNavigation.goToScholarDirectory(context),
                            theme: theme,
                            isDark: isDark,
                            responsive: responsive,
                          ),
                          
                          SizedBox(height: responsive.getResponsiveSpacing(20, tablet: 24)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
                ),
              ),
              _buildBottomNav(context, theme),
            ],
          ),
        ),
    );
  }

  Widget _buildBannerImage(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final responsive = Responsive(context);
    final size = responsive.isMobile ? 80.0 : responsive.isTablet ? 96.0 : 104.0;
    
    return Image.asset(
      'assets/images/banner-homepage.jpg',
      fit: BoxFit.cover,
      width: size,
      height: size,
      opacity: isDark ? const AlwaysStoppedAnimation(0.9) : null,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: DesignSystem.neutralBeige,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              Icons.image_not_supported,
              size: 30,
              color: isDark ? Colors.white70 : DesignSystem.textSecondary,
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context, bool isArabic, ThemeData theme, Responsive responsive) {
    final iconSize = responsive.isMobile ? 44.0 : responsive.isTablet ? 52.0 : 56.0;
    final logoSize = responsive.isMobile ? 80.0 : responsive.isTablet ? 96.0 : 104.0;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: DesignSystem.neutralWarmWhite,
            shape: BoxShape.circle,
            border: Border.all(
              color: DesignSystem.functionalDivider,
              width: 1,
            ),
            boxShadow: DesignSystem.shadowSM,
          ),
          child: IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color: DesignSystem.iconStroke,
              size: responsive.isMobile ? 20 : 24,
            ),
            onPressed: () => AppNavigation.goToSettings(context),
            padding: EdgeInsets.zero,
          ),
        ),
        
        Container(
          width: logoSize,
          height: logoSize,
          decoration: BoxDecoration(
            color: DesignSystem.neutralWarmWhite,
            shape: BoxShape.circle,
            border: Border.all(
              color: DesignSystem.iconStroke,
              width: 2,
            ),
          ),
          child: ClipOval(
            child: _buildBannerImage(context),
          ),
        ),
        
        Container(
          width: iconSize,
          height: iconSize,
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
              size: responsive.isMobile ? 20 : 24,
            ),
            padding: EdgeInsets.zero,
            onSelected: (languageCode) {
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
    );
  }

  Widget _buildQuickLinkCard({
    required BuildContext context,
    required bool isArabic,
    required IconData icon,
    required String title,
    required String? subtitle,
    required VoidCallback onTap,
    required ThemeData theme,
    required bool isDark,
    required Responsive responsive,
  }) {
    final iconSize = responsive.isMobile ? 48.0 : 56.0;
    final iconInnerSize = responsive.isMobile ? 24.0 : 28.0;
    
    return AnimatedCard(
      onTap: onTap,
      color: isDark 
          ? theme.colorScheme.surface.withOpacity(0.5)
          : DesignSystem.neutralBeigeLight,
      padding: EdgeInsets.all(responsive.isMobile ? 16 : 20),
      child: Row(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        children: [
          Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark 
                    ? Colors.white.withOpacity(0.3)
                    : DesignSystem.neutralBrownMedium,
                width: 1.5,
              ),
            ),
            child: Icon(
              icon,
              color: isDark 
                  ? Colors.white.withOpacity(0.9)
                  : DesignSystem.iconStroke,
              size: iconInnerSize,
            ),
          ),
          SizedBox(width: responsive.getResponsiveSpacing(14, tablet: 16)),
          Expanded(
            child: Column(
              crossAxisAlignment: isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark 
                        ? Colors.white.withOpacity(0.95)
                        : DesignSystem.textPrimary,
                  ),
                  textAlign: isArabic ? TextAlign.right : TextAlign.left,
                ),
                if (subtitle != null) ...[
                  SizedBox(height: responsive.getResponsiveSpacing(3, tablet: 4)),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark 
                          ? Colors.white.withOpacity(0.85)
                          : DesignSystem.textSecondary,
                    ),
                    textAlign: isArabic ? TextAlign.right : TextAlign.left,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardRow({
    required BuildContext context,
    required bool isArabic,
    required IconData icon,
    required String titleAr,
    required String titleEn,
    required VoidCallback onTap,
    required ThemeData theme,
    bool isAccent = false,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    
    return AnimatedCard(
      onTap: onTap,
      color: isDark ? theme.colorScheme.surface : Colors.white,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isAccent
                    ? AppTheme.goldGradient
                    : isDark
                        ? AppTheme.goldGradient
                        : AppTheme.greenGradient,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: (isAccent ? AppTheme.islamicGold : AppTheme.islamicGreen)
                      .withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              isArabic ? titleAr : titleEn,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          Icon(
            isArabic ? Icons.arrow_back_ios : Icons.arrow_forward_ios,
            size: 18,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelector(bool isArabic) {
    final locale = ref.read(localeProvider);
    final currentLang = locale.languageCode;
    
    return Align(
      alignment: isArabic ? Alignment.centerLeft : Alignment.centerRight,
      child: PopupMenuButton<String>(
        icon: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.language, size: 18, color: Theme.of(context).colorScheme.onSurface),
              const SizedBox(width: 6),
              Text(
                _getLanguageDisplayName(currentLang),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.arrow_drop_down, size: 18, color: Theme.of(context).colorScheme.onSurface),
            ],
          ),
        ),
        onSelected: (String value) {
          ref.read(localeProvider.notifier).setLocale(Locale(value));
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'ar',
            child: Row(
              children: [
                Text('🇸🇦 العربية'),
                if (currentLang == 'ar') ...[
                  const Spacer(),
                  Icon(Icons.check, color: AppTheme.primaryColor, size: 20),
                ],
              ],
            ),
          ),
          PopupMenuItem(
            value: 'en',
            child: Row(
              children: [
                Text('🇺🇸 English'),
                if (currentLang == 'en') ...[
                  const Spacer(),
                  Icon(Icons.check, color: AppTheme.primaryColor, size: 20),
                ],
              ],
            ),
          ),
          PopupMenuItem(
            value: 'ur',
            child: Row(
              children: [
                Text('🇵🇰 اردو'),
                if (currentLang == 'ur') ...[
                  const Spacer(),
                  Icon(Icons.check, color: AppTheme.primaryColor, size: 20),
                ],
              ],
            ),
          ),
          PopupMenuItem(
            value: 'de',
            child: Row(
              children: [
                Text('🇩🇪 Deutsch'),
                if (currentLang == 'de') ...[
                  const Spacer(),
                  Icon(Icons.check, color: AppTheme.primaryColor, size: 20),
                ],
              ],
            ),
          ),
          PopupMenuItem(
            value: 'fr',
            child: Row(
              children: [
                Text('🇫🇷 Français'),
                if (currentLang == 'fr') ...[
                  const Spacer(),
                  Icon(Icons.check, color: AppTheme.primaryColor, size: 20),
                ],
              ],
            ),
          ),
          PopupMenuItem(
            value: 'es',
            child: Row(
              children: [
                Text('🇪🇸 Español'),
                if (currentLang == 'es') ...[
                  const Spacer(),
                  Icon(Icons.check, color: AppTheme.primaryColor, size: 20),
                ],
              ],
            ),
          ),
          PopupMenuItem(
            value: 'zh',
            child: Row(
              children: [
                Text('🇨🇳 中文'),
                if (currentLang == 'zh') ...[
                  const Spacer(),
                  Icon(Icons.check, color: AppTheme.primaryColor, size: 20),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, ThemeData theme) {
    final strings = AppStrings.of(context);
    final locale = ref.watch(localeProvider);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavButton(
                context: context,
                locale: locale,
                theme: theme,
                icon: Icons.home,
                label: strings.home,
                isSelected: true,
                onTap: () => AppNavigation.goToHome(context),
              ),
              _buildNavButton(
                context: context,
                locale: locale,
                theme: theme,
                icon: Icons.settings,
                label: strings.settings,
                isSelected: false,
                onTap: () => AppNavigation.goToSettings(context),
              ),
            ],
          ),
      ),
    );
  }

  Widget _buildNavButton({
    required BuildContext context,
    required Locale locale,
    required ThemeData theme,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isArabic = locale.languageCode == 'ar' || locale.languageCode == 'ur';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Icon(
              icon,
              color: isSelected 
                  ? AppTheme.islamicGreen 
                  : theme.colorScheme.onSurface.withOpacity(0.6),
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: isSelected 
                    ? AppTheme.islamicGreen 
                    : theme.colorScheme.onSurface.withOpacity(0.6),
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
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
