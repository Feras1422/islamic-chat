import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/api/api_service.dart';
import '../../data/models/user.dart';
import '../../data/models/scholar.dart';
import '../../data/models/faq.dart';
import '../../data/models/question.dart';

// Admin State
class AdminState {
  final List<User> users;
  final List<Scholar> scholars;
  final List<FAQ> faqs;
  final List<Question> pendingQuestions;
  final Map<String, dynamic> statistics;
  final bool isLoading;
  final String? error;

  const AdminState({
    this.users = const [],
    this.scholars = const [],
    this.faqs = const [],
    this.pendingQuestions = const [],
    this.statistics = const {},
    this.isLoading = false,
    this.error,
  });

  AdminState copyWith({
    List<User>? users,
    List<Scholar>? scholars,
    List<FAQ>? faqs,
    List<Question>? pendingQuestions,
    Map<String, dynamic>? statistics,
    bool? isLoading,
    String? error,
  }) {
    return AdminState(
      users: users ?? this.users,
      scholars: scholars ?? this.scholars,
      faqs: faqs ?? this.faqs,
      pendingQuestions: pendingQuestions ?? this.pendingQuestions,
      statistics: statistics ?? this.statistics,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Admin Notifier
class AdminNotifier extends StateNotifier<AdminState> {
  final ApiService _apiService = ApiService();

  AdminNotifier() : super(const AdminState()) {
    loadAdminData();
  }

  Future<void> loadAdminData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final stats = await _apiService.getAdminStatistics();
      final users = await _apiService.getAllUsers();
      final scholars = await _apiService.getScholars();
      final faqs = await _apiService.getFAQs(language: null);
      final pendingQuestions = await _apiService.getPendingQuestions();

      state = state.copyWith(
        users: users,
        scholars: scholars,
        faqs: faqs,
        pendingQuestions: pendingQuestions,
        statistics: stats,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  void refresh() {
    loadAdminData();
  }

  List<User> searchUsers(String query) {
    if (query.isEmpty) return state.users;
    final lowerQuery = query.toLowerCase();
    return state.users.where((user) {
      return user.email.toLowerCase().contains(lowerQuery) ||
          user.fullName.toLowerCase().contains(lowerQuery) ||
          user.role.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  List<Scholar> searchScholars(String query) {
    if (query.isEmpty) return state.scholars;
    final lowerQuery = query.toLowerCase();
    return state.scholars.where((scholar) {
      return scholar.name.toLowerCase().contains(lowerQuery) ||
          scholar.email.toLowerCase().contains(lowerQuery) ||
          (scholar.bio?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  List<FAQ> searchFAQs(String query) {
    if (query.isEmpty) return state.faqs;
    final lowerQuery = query.toLowerCase();
    return state.faqs.where((faq) {
      return faq.question.toLowerCase().contains(lowerQuery) ||
          faq.answer.toLowerCase().contains(lowerQuery) ||
          (faq.tags?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  List<Question> filterQuestionsByStatus(String status) {
    if (status.isEmpty) return state.pendingQuestions;
    return state.pendingQuestions.where((q) => q.status == status).toList();
  }
}

// Provider
final adminProvider = StateNotifierProvider<AdminNotifier, AdminState>((ref) {
  return AdminNotifier();
});



















