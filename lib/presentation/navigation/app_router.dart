import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/ask/ask_question_screen.dart';
import '../screens/faq/faq_screen.dart';
import '../screens/saved/saved_answers_screen.dart';
import '../screens/replies/replies_screen.dart';
import '../screens/scholars/scholar_directory_screen.dart';
import '../screens/scholar/scholar_panel_screen.dart';
import '../screens/admin/admin_panel_screen.dart';
import '../screens/settings/settings_screen.dart';


// Router Provider
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  
  // Determine initial location based on user role
  String getInitialLocation() {
    if (!authState.isAuthenticated) return '/login';
    if (authState.isAdmin) return '/admin-panel';
    if (authState.isScholar) return '/scholar-panel';
    return '/home';
  }
  
  return GoRouter(
    initialLocation: getInitialLocation(),
    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final isLoggingIn = state.matchedLocation == '/login';
      final isSigningUp = state.matchedLocation == '/signup';
      
      // If not authenticated and not on auth screens, redirect to login
      if (!isAuthenticated && !isLoggingIn && !isSigningUp) {
        return '/login';
      }
      
      // If authenticated and on auth screens, redirect based on role
      if (isAuthenticated && (isLoggingIn || isSigningUp)) {
        if (authState.isAdmin) return '/admin-panel';
        if (authState.isScholar) return '/scholar-panel';
        return '/home';
      }
      
      // Role-based route protection
      final currentPath = state.matchedLocation;
      
      // Admin routes - only accessible by admins
      if (currentPath == '/admin-panel' && !authState.isAdmin) {
        if (authState.isScholar) return '/scholar-panel';
        return '/home';
      }
      
      // Scholar routes - only accessible by scholars
      if (currentPath == '/scholar-panel' && !authState.isScholar) {
        if (authState.isAdmin) return '/admin-panel';
        return '/home';
      }
      
      // User routes - redirect admins and scholars to their panels
      final userOnlyRoutes = ['/home', '/ask', '/faq', '/saved', '/replies', '/scholars'];
      if (userOnlyRoutes.contains(currentPath)) {
        if (authState.isAdmin) return '/admin-panel';
        if (authState.isScholar) return '/scholar-panel';
      }
      
      return null;
    },
    routes: [
      // Auth Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      
      // Main App Routes
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/ask',
        name: 'ask',
        builder: (context, state) => const AskQuestionScreen(),
      ),
      GoRoute(
        path: '/faq',
        name: 'faq',
        builder: (context, state) => const FAQScreen(),
      ),
      GoRoute(
        path: '/saved',
        name: 'saved',
        builder: (context, state) => const SavedAnswersScreen(),
      ),
      GoRoute(
        path: '/replies',
        name: 'replies',
        builder: (context, state) => const RepliesScreen(),
      ),
      GoRoute(
        path: '/scholars',
        name: 'scholars',
        builder: (context, state) => const ScholarDirectoryScreen(),
      ),
      GoRoute(
        path: '/scholar-panel',
        name: 'scholar-panel',
        builder: (context, state) => const ScholarPanelScreen(),
      ),
      GoRoute(
        path: '/admin-panel',
        name: 'admin-panel',
        builder: (context, state) => const AdminPanelScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});

// Navigation Helper
class AppNavigation {
  static void goToLogin(BuildContext context) {
    context.go('/login');
  }
  
  static void goToSignUp(BuildContext context) {
    context.go('/signup');
  }
  
  static void goToHome(BuildContext context) {
    // Get auth state from the closest ProviderScope
    final authState = riverpod.ProviderScope.containerOf(context).read(authProvider);
    
    if (authState.isAdmin) {
      context.go('/admin-panel');
    } else if (authState.isScholar) {
      context.go('/scholar-panel');
    } else {
      context.go('/home');
    }
  }
  
  static void goToAskQuestion(BuildContext context) {
    context.go('/ask');
  }
  
  static void goToFAQ(BuildContext context) {
    context.go('/faq');
  }
  
  static void goToSavedAnswers(BuildContext context) {
    context.go('/saved');
  }
  
  static void goToReplies(BuildContext context) {
    context.go('/replies');
  }
  
  static void goToScholarDirectory(BuildContext context) {
    context.go('/scholars');
  }
  
  static void goToScholarPanel(BuildContext context) {
    context.go('/scholar-panel');
  }
  
  static void goToAdminPanel(BuildContext context) {
    context.go('/admin-panel');
  }

  static void goToSettings(BuildContext context) {
    context.go('/settings');
  }
  
  static void goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      goToHome(context);
    }
  }
}


