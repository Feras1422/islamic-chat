import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/scholar.dart';
import '../../services/api/api_service.dart';

class ScholarState {
  final List<Scholar> scholars;
  final Scholar? selectedScholar;
  final bool isLoading;
  final String? error;

  ScholarState({
    this.scholars = const [],
    this.selectedScholar,
    this.isLoading = false,
    this.error,
  });

  ScholarState copyWith({
    List<Scholar>? scholars,
    Scholar? selectedScholar,
    bool? isLoading,
    String? error,
  }) {
    return ScholarState(
      scholars: scholars ?? this.scholars,
      selectedScholar: selectedScholar ?? this.selectedScholar,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class ScholarNotifier extends StateNotifier<ScholarState> {
  final ApiService _apiService = ApiService();

  ScholarNotifier() : super(ScholarState()) {
    _loadScholars();
  }

  Future<void> _loadScholars() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final scholars = await _apiService.getScholars();
      state = state.copyWith(scholars: scholars, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> loadScholarProfile(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final scholar = await _apiService.getScholarProfile(email);
      state = state.copyWith(selectedScholar: scholar, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final scholarProvider = StateNotifierProvider<ScholarNotifier, ScholarState>((ref) {
  return ScholarNotifier();
});




