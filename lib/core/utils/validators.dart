import 'package:email_validator/email_validator.dart';
import '../constants/app_constants.dart';

class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    if (!EmailValidator.validate(value)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < AppConstants.minPasswordLength) {
      return 'Password must be at least ${AppConstants.minPasswordLength} characters';
    }
    
    if (value.length > AppConstants.maxPasswordLength) {
      return 'Password must be less than ${AppConstants.maxPasswordLength} characters';
    }
    
    return null;
  }

  // التحقق من صحة الاسم باستخدام regex
  static String? validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Full name is required';
    }
    
    if (value.length < AppConstants.minNameLength) {
      return 'Name must be at least ${AppConstants.minNameLength} characters';
    }
    
    if (value.length > AppConstants.maxNameLength) {
      return 'Name must be less than ${AppConstants.maxNameLength} characters';
    }
    
    if (!RegExp(r'^[a-zA-Z\u0600-\u06FF\u0750-\u077F\s]+$').hasMatch(value)) {
      return 'Name should only contain letters and spaces';
    }
    
    return null;
  }

  static String? validateQuestion(String? value) {
    if (value == null || value.isEmpty) {
      return 'Question is required';
    }
    
    if (value.length < 10) {
      return 'Question must be at least 10 characters';
    }
    
    if (value.length > 1000) {
      return 'Question must be less than 1000 characters';
    }
    
    return null;
  }

  static String? validateSearchQuery(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    
    if (value.length < 3) {
      return 'Search query must be at least 3 characters';
    }
    
    return null;
  }

  static String? validateAnswer(String? value) {
    if (value == null || value.isEmpty) {
      return 'Answer is required';
    }
    
    if (value.length < 20) {
      return 'Answer must be at least 20 characters';
    }
    
    if (value.length > 5000) {
      return 'Answer must be less than 5000 characters';
    }
    
    return null;
  }

  static Map<String, String?> validateLogin({
    required String? email,
    required String? password,
  }) {
    return {
      'email': validateEmail(email),
      'password': validatePassword(password),
    };
  }

  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    
    if (value != password) {
      return 'Passwords do not match';
    }
    
    return null;
  }

  static Map<String, String?> validateSignup({
    required String? email,
    required String? password,
    required String? fullName,
  }) {
    return {
      'email': validateEmail(email),
      'password': validatePassword(password),
      'fullName': validateFullName(fullName),
    };
  }

  static bool isValid(Map<String, String?> validations) {
    return validations.values.every((error) => error == null);
  }
}

