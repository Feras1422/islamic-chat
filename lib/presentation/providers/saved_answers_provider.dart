import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/saved_answer.dart';
import '../../services/api/api_service.dart';
import 'auth_provider.dart';

class SavedAnswersState {
  final List<SavedAnswer> savedAnswers;
  final bool isLoading;
  final String? error;

  SavedAnswersState({
    this.savedAnswers = const [],
    this.isLoading = false,
    this.error,
  });

  SavedAnswersState copyWith({
    List<SavedAnswer>? savedAnswers,
    bool? isLoading,
    String? error,
  }) {
    return SavedAnswersState(
      savedAnswers: savedAnswers ?? this.savedAnswers,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class SavedAnswersNotifier extends StateNotifier<SavedAnswersState> {
  final ApiService _apiService = ApiService();
  final Ref _ref;

  SavedAnswersNotifier(this._ref) : super(SavedAnswersState()) {
    _loadSavedAnswers();
  }

  Future<void> _loadSavedAnswers() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final authState = _ref.read(authProvider);
      if (authState.user == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      final savedAnswers = await _apiService.getSavedAnswers(authState.user!.email);
      state = state.copyWith(savedAnswers: savedAnswers, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> saveAnswer(int faqId) async {
    try {
      final authState = _ref.read(authProvider);
      if (authState.user == null) return;

      await _apiService.saveAnswer(authState.user!.email, faqId);
      await _loadSavedAnswers();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> unsaveAnswer(int savedAnswerId) async {
    try {
      await _apiService.unsaveAnswer(savedAnswerId);
      await _loadSavedAnswers();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final savedAnswersProvider = StateNotifierProvider<SavedAnswersNotifier, SavedAnswersState>((ref) {
  return SavedAnswersNotifier(ref);
});




