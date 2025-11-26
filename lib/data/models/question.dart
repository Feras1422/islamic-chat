import 'package:json_annotation/json_annotation.dart';

part 'question.g.dart';

@JsonSerializable()
class Question {
  final int id;
  final String userEmail;
  final String question;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Question({
    required this.id,
    required this.userEmail,
    required this.question,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  factory Question.fromJson(Map<String, dynamic> json) => _$QuestionFromJson(json);
  Map<String, dynamic> toJson() => _$QuestionToJson(this);

  Question copyWith({
    int? id,
    String? userEmail,
    String? question,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Question(
      id: id ?? this.id,
      userEmail: userEmail ?? this.userEmail,
      question: question ?? this.question,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isPending => status == 'queued';
  bool get isAnswered => status == 'answered';
  bool get isDelivered => status == 'delivered';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Question &&
        other.id == id &&
        other.userEmail == userEmail &&
        other.question == question &&
        other.status == status &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userEmail.hashCode ^
        question.hashCode ^
        status.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }

  @override
  String toString() {
    return 'Question(id: $id, userEmail: $userEmail, question: $question, status: $status, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

@JsonSerializable()
class ScholarAnswer {
  final int id;
  final int pendingId;
  final String scholarEmail;
  final String answer;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const ScholarAnswer({
    required this.id,
    required this.pendingId,
    required this.scholarEmail,
    required this.answer,
    required this.createdAt,
    this.updatedAt,
  });

  factory ScholarAnswer.fromJson(Map<String, dynamic> json) => _$ScholarAnswerFromJson(json);
  Map<String, dynamic> toJson() => _$ScholarAnswerToJson(this);

  ScholarAnswer copyWith({
    int? id,
    int? pendingId,
    String? scholarEmail,
    String? answer,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ScholarAnswer(
      id: id ?? this.id,
      pendingId: pendingId ?? this.pendingId,
      scholarEmail: scholarEmail ?? this.scholarEmail,
      answer: answer ?? this.answer,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScholarAnswer &&
        other.id == id &&
        other.pendingId == pendingId &&
        other.scholarEmail == scholarEmail &&
        other.answer == answer &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        pendingId.hashCode ^
        scholarEmail.hashCode ^
        answer.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }

  @override
  String toString() {
    return 'ScholarAnswer(id: $id, pendingId: $pendingId, scholarEmail: $scholarEmail, answer: $answer, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

@JsonSerializable()
class DeliveredAnswer {
  final int id;
  final String userEmail;
  final int? pendingId;
  final String question;
  final String answer;
  final String? scholarEmail;
  final DateTime createdAt;
  final DateTime? readAt;

  const DeliveredAnswer({
    required this.id,
    required this.userEmail,
    this.pendingId,
    required this.question,
    required this.answer,
    this.scholarEmail,
    required this.createdAt,
    this.readAt,
  });

  factory DeliveredAnswer.fromJson(Map<String, dynamic> json) => _$DeliveredAnswerFromJson(json);
  Map<String, dynamic> toJson() => _$DeliveredAnswerToJson(this);

  DeliveredAnswer copyWith({
    int? id,
    String? userEmail,
    int? pendingId,
    String? question,
    String? answer,
    String? scholarEmail,
    DateTime? createdAt,
    DateTime? readAt,
  }) {
    return DeliveredAnswer(
      id: id ?? this.id,
      userEmail: userEmail ?? this.userEmail,
      pendingId: pendingId ?? this.pendingId,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      scholarEmail: scholarEmail ?? this.scholarEmail,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
    );
  }

  bool get isRead => readAt != null;
  bool get isUnread => readAt == null;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeliveredAnswer &&
        other.id == id &&
        other.userEmail == userEmail &&
        other.pendingId == pendingId &&
        other.question == question &&
        other.answer == answer &&
        other.scholarEmail == scholarEmail &&
        other.createdAt == createdAt &&
        other.readAt == readAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userEmail.hashCode ^
        pendingId.hashCode ^
        question.hashCode ^
        answer.hashCode ^
        scholarEmail.hashCode ^
        createdAt.hashCode ^
        readAt.hashCode;
  }

  @override
  String toString() {
    return 'DeliveredAnswer(id: $id, userEmail: $userEmail, pendingId: $pendingId, question: $question, answer: $answer, scholarEmail: $scholarEmail, createdAt: $createdAt, readAt: $readAt)';
  }
}

class DeliveredAnswerSearchResult {
  final DeliveredAnswer deliveredAnswer;
  final double confidence;
  final String? matchedText;

  const DeliveredAnswerSearchResult({
    required this.deliveredAnswer,
    required this.confidence,
    this.matchedText,
  });

  @override
  String toString() {
    return 'DeliveredAnswerSearchResult(deliveredAnswer: $deliveredAnswer, confidence: $confidence, matchedText: $matchedText)';
  }
}





