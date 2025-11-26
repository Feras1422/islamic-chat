import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/question.dart';
import '../../services/api/api_service.dart';
import 'auth_provider.dart';

class RepliesState {
  final List<DeliveredAnswer> replies;
  final DeliveredAnswer? selectedReply;
  final bool isLoading;
  final String? error;

  RepliesState({
    this.replies = const [],
    this.selectedReply,
    this.isLoading = false,
    this.error,
  });

  RepliesState copyWith({
    List<DeliveredAnswer>? replies,
    DeliveredAnswer? selectedReply,
    bool? isLoading,
    String? error,
  }) {
    return RepliesState(
      replies: replies ?? this.replies,
      selectedReply: selectedReply ?? this.selectedReply,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class RepliesNotifier extends StateNotifier<RepliesState> {
  final ApiService _apiService = ApiService();
  final Ref _ref;

  RepliesNotifier(this._ref) : super(RepliesState()) {
    _loadReplies();
  }

  Future<void> _loadReplies() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final authState = _ref.read(authProvider);
      if (authState.user == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      final replies = await _apiService.getDeliveredAnswers(authState.user!.email);
      state = state.copyWith(replies: replies, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> refreshReplies() async {
    await _loadReplies();
  }

  Future<void> markAsRead(int deliveredAnswerId) async {
    try {
      await _apiService.markAnswerAsRead(deliveredAnswerId);
      await _loadReplies();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void setSelectedReply(DeliveredAnswer reply) {
    state = state.copyWith(selectedReply: reply);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final repliesProvider = StateNotifierProvider<RepliesNotifier, RepliesState>((ref) {
  return RepliesNotifier(ref);
});




