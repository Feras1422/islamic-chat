import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/faq.dart';
import '../../services/api/api_service.dart';

class FAQState {
  final List<FAQ> faqs;
  final List<FAQSearchResult> searchResults;
  final bool isLoading;
  final String? error;
  final String? searchQuery;

  FAQState({
    this.faqs = const [],
    this.searchResults = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery,
  });

  FAQState copyWith({
    List<FAQ>? faqs,
    List<FAQSearchResult>? searchResults,
    bool? isLoading,
    String? error,
    String? searchQuery,
  }) {
    return FAQState(
      faqs: faqs ?? this.faqs,
      searchResults: searchResults ?? this.searchResults,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class FAQNotifier extends StateNotifier<FAQState> {
  final ApiService _apiService = ApiService();

  FAQNotifier() : super(FAQState()) {
    _loadFAQs();
  }

  Future<void> _loadFAQs() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Load all FAQs without language filter to show both Arabic and English
      final faqs = await _apiService.getFAQs(language: null, limit: 1000);
      state = state.copyWith(faqs: faqs, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> searchFAQs(String query, {String? language}) async {
    if (query.isEmpty) {
      state = state.copyWith(searchResults: [], searchQuery: null);
      return;
    }

    state = state.copyWith(isLoading: true, error: null, searchQuery: query);
    try {
      final results = await _apiService.searchFAQsWithAI(
        query,
        topK: 10,
        language: language,
      );
      state = state.copyWith(searchResults: results, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false, searchResults: []);
    }
  }

  void clearSearch() {
    state = state.copyWith(searchResults: [], searchQuery: null);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final faqProvider = StateNotifierProvider<FAQNotifier, FAQState>((ref) {
  return FAQNotifier();
});

