import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/utils/validators.dart';
import '../../../core/design_system/design_system.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../navigation/app_router.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/language_selector.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showErrorSnackBar('Please enter your email and password');
      return;
    }

    final success = await ref.read(authProvider.notifier).login(email, password);
    
    if (success && mounted) {
      AppNavigation.goToHome(context);
    } else if (mounted) {
      final error = ref.read(authProvider).error;
      String errorMessage = 'Login failed';
      
      if (error != null && error.isNotEmpty) {
        // Extract user-friendly error message
        if (error.contains('Exception: ')) {
          errorMessage = error.replaceFirst('Exception: ', '');
        } else {
          errorMessage = error;
        }
        
        // Clean up common error prefixes
        errorMessage = errorMessage
            .replaceAll('Exception: ', '')
            .replaceAll('Error: ', '')
            .trim();
        
        // If still empty or generic, use default
        if (errorMessage.isEmpty || errorMessage == 'null') {
          errorMessage = 'Login failed. Please check your credentials and try again.';
        }
      } else {
        errorMessage = 'Login failed. Please check your internet connection and try again.';
      }
      
      _showErrorSnackBar(errorMessage);
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 14),
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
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
              // Language selector at top right
              Padding(
                padding: const EdgeInsets.only(top: 16, right: 16, left: 16),
                child: Align(
                  alignment: isArabic ? Alignment.centerLeft : Alignment.centerRight,
                  child: const LanguageSelector(isCompact: true),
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
                const SizedBox(height: 20),
                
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
                
                // App Title
                Text(
                  appStrings.appName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onBackground,
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Login Title
                Text(
                  appStrings.login,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onBackground,
                  ),
                ),
                
                const SizedBox(height: 24),
                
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
                
                const SizedBox(height: 8),
                
                // Forgot Password - coming soon
                const SizedBox(),
                
                const SizedBox(height: 24),
                
                // Login Button
                LoadingButton(
                  onPressed: _handleLogin,
                  isLoading: authState.isLoading,
                  backgroundColor: DesignSystem.primaryAccentGreen,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        appStrings.login,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Sign Up Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      locale.languageCode == 'ar' ? 'ليس لديك حساب؟' : locale.languageCode == 'ur' ? 'اکاؤنٹ نہیں ہے؟' : "Don't have an account?",
                      style: TextStyle(
                        color: theme.colorScheme.onBackground.withOpacity(0.7),
                      ),
                    ),
                    TextButton(
                      onPressed: () => AppNavigation.goToSignUp(context),
                      child: Text(
                        appStrings.signup,
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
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
}





