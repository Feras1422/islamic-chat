import 'package:json_annotation/json_annotation.dart';

part 'saved_answer.g.dart';

@JsonSerializable()
class SavedAnswer {
  final int id;
  final String userEmail;
  final int faqId;
  final DateTime savedAt;

  const SavedAnswer({
    required this.id,
    required this.userEmail,
    required this.faqId,
    required this.savedAt,
  });

  factory SavedAnswer.fromJson(Map<String, dynamic> json) => _$SavedAnswerFromJson(json);
  Map<String, dynamic> toJson() => _$SavedAnswerToJson(this);

  SavedAnswer copyWith({
    int? id,
    String? userEmail,
    int? faqId,
    DateTime? savedAt,
  }) {
    return SavedAnswer(
      id: id ?? this.id,
      userEmail: userEmail ?? this.userEmail,
      faqId: faqId ?? this.faqId,
      savedAt: savedAt ?? this.savedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SavedAnswer &&
        other.id == id &&
        other.userEmail == userEmail &&
        other.faqId == faqId &&
        other.savedAt == savedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userEmail.hashCode ^
        faqId.hashCode ^
        savedAt.hashCode;
  }

  @override
  String toString() {
    return 'SavedAnswer(id: $id, userEmail: $userEmail, faqId: $faqId, savedAt: $savedAt)';
  }
}





