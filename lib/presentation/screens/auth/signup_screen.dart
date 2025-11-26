import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/design_system/design_system.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../navigation/app_router.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/language_selector.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isScholar = false;
  bool _acceptTerms = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptTerms) {
      final locale = ref.read(localeProvider);
      _showErrorSnackBar(
        locale.languageCode == 'ar' 
          ? 'يجب الموافقة على الشروط' 
          : locale.languageCode == 'ur'
          ? 'شروط سے اتفاق کرنا ضروری ہے'
          : 'You must accept the terms'
      );
      return;
    }

    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final role = _isScholar ? 'scholar' : 'user';

    final success = await ref.read(authProvider.notifier).signup(
      email, 
      password, 
      fullName, 
      role: role,
    );
    
    if (success && mounted) {
      if (_isScholar) {
        AppNavigation.goToScholarPanel(context);
      } else {
        AppNavigation.goToHome(context);
      }
    } else if (mounted) {
      _showErrorSnackBar(ref.read(authProvider).error ?? 'Sign up failed');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final locale = ref.watch(localeProvider);
    final isArabic = locale.languageCode == 'ar';
    final isRTL = isArabic || locale.languageCode == 'ur';
    final appStrings = AppStrings.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: DesignSystem.frameBorder,
      body: AppTheme.withFrame(
        context: context,
        child: Column(
            children: [
              // Top bar with back button and language selector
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
                        appStrings.signup,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const LanguageSelector(isCompact: true),
                  ],
                ),
              ),
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo - Banner Image
                Center(
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.islamicGold,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Builder(
                        builder: (context) {
                          final isDark = Theme.of(context).brightness == Brightness.dark;
                          return Image.asset(
                            'assets/images/banner-homepage.jpg',
                            fit: BoxFit.cover,
                            width: 88,
                            height: 88,
                            opacity: isDark ? const AlwaysStoppedAnimation(0.9) : null,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  color: DesignSystem.neutralBeige,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    size: 36,
                                    color: isDark ? Colors.white70 : DesignSystem.textSecondary,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Welcome Text - Simplified
                const SizedBox(),
                
                const SizedBox(height: 32),
                
                // Account Type
                Text(
                  locale.languageCode == 'ar' ? 'نوع الحساب' : locale.languageCode == 'ur' ? 'حساب کی قسم' : 'Account Type',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onBackground,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Account Type Selection
                Row(
                  children: [
                    Expanded(
                      child: _buildAccountTypeCard(
                        title: locale.languageCode == 'ar' ? 'مستخدم' : locale.languageCode == 'ur' ? 'صارف' : 'User',
                        isSelected: !_isScholar,
                        onTap: () => setState(() => _isScholar = false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildAccountTypeCard(
                        title: locale.languageCode == 'ar' ? 'شيخ' : locale.languageCode == 'ur' ? 'عالم' : 'Scholar',
                        isSelected: _isScholar,
                        onTap: () => setState(() => _isScholar = true),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Full Name Field
                CustomTextField(
                  controller: _fullNameController,
                  labelText: appStrings.fullName,
                  hintText: appStrings.fullName,
                  textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                  validator: Validators.validateFullName,
                ),
                
                const SizedBox(height: 16),
                
                // Email Field
                CustomTextField(
                  controller: _emailController,
                  labelText: appStrings.email,
                  hintText: appStrings.email,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  validator: Validators.validateEmail,
                ),
                
                const SizedBox(height: 16),
                
                // Password Field
                CustomTextField(
                  controller: _passwordController,
                  labelText: appStrings.password,
                  hintText: appStrings.password,
                  obscureText: _obscurePassword,
                  textDirection: TextDirection.ltr,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  validator: Validators.validatePassword,
                ),
                
                const SizedBox(height: 16),
                
                // Confirm Password Field
                CustomTextField(
                  controller: _confirmPasswordController,
                  labelText: locale.languageCode == 'ar' ? 'تأكيد كلمة المرور' : locale.languageCode == 'ur' ? 'پاس ورڈ تصدیق کریں' : 'Confirm password',
                  hintText: locale.languageCode == 'ar' ? 'تأكيد كلمة المرور' : locale.languageCode == 'ur' ? 'پاس ورڈ تصدیق کریں' : 'Confirm password',
                  obscureText: _obscureConfirmPassword,
                  textDirection: TextDirection.ltr,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                  validator: (value) => Validators.validateConfirmPassword(value, _passwordController.text),
                ),
                
                const SizedBox(height: 24),
                
                // Terms and Conditions
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _acceptTerms,
                      onChanged: (value) {
                        setState(() {
                          _acceptTerms = value ?? false;
                        });
                      },
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _acceptTerms = !_acceptTerms;
                          });
                        },
                        child: Text(
                          locale.languageCode == 'ar' ? 'أوافق على الشروط وسياسة الخصوصية' : locale.languageCode == 'ur' ? 'میں شرائط اور پرائیویسی پالیسی سے اتفاق کرتا ہوں' : 'I agree to the Terms and Privacy Policy',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onBackground.withOpacity(0.8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // Sign Up Button
                LoadingButton(
                  onPressed: _handleSignUp,
                  isLoading: authState.isLoading,
                  backgroundColor: DesignSystem.primaryAccentGreen,
                  child: Text(
                    locale.languageCode == 'ar' ? 'متابعة' : locale.languageCode == 'ur' ? 'جاری رکھیں' : 'Continue',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildAccountTypeCard({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? DesignSystem.primaryAccentGreen.withOpacity(0.1) : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? DesignSystem.primaryAccentGreen : theme.colorScheme.outline.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              title == 'مستخدم' || title == 'User' ? Icons.person : Icons.school,
              color: isSelected ? DesignSystem.primaryAccentGreen : theme.colorScheme.onSurface.withOpacity(0.6),
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: isSelected ? DesignSystem.primaryAccentGreen : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}





