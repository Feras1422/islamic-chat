import 'package:json_annotation/json_annotation.dart';

part 'faq.g.dart';

@JsonSerializable()
class FAQ {
  final int id;
  final String question;
  final String answer;
  final String? tags;
  final String language;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const FAQ({
    required this.id,
    required this.question,
    required this.answer,
    this.tags,
    required this.language,
    required this.createdAt,
    this.updatedAt,
  });

  factory FAQ.fromJson(Map<String, dynamic> json) => _$FAQFromJson(json);
  Map<String, dynamic> toJson() => _$FAQToJson(this);

  FAQ copyWith({
    int? id,
    String? question,
    String? answer,
    String? tags,
    String? language,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FAQ(
      id: id ?? this.id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      tags: tags ?? this.tags,
      language: language ?? this.language,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  List<String> get tagList {
    if (tags == null || tags!.isEmpty) return [];
    return tags!.split(',').map((tag) => tag.trim()).where((tag) => tag.isNotEmpty).toList();
  }

  bool get isArabic => language == 'ar';
  bool get isEnglish => language == 'en';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FAQ &&
        other.id == id &&
        other.question == question &&
        other.answer == answer &&
        other.tags == tags &&
        other.language == language &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        question.hashCode ^
        answer.hashCode ^
        tags.hashCode ^
        language.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }

  @override
  String toString() {
    return 'FAQ(id: $id, question: $question, answer: $answer, tags: $tags, language: $language, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

@JsonSerializable()
class FAQSearchResult {
  final FAQ faq;
  final double confidence;
  final String? matchedText;

  const FAQSearchResult({
    required this.faq,
    required this.confidence,
    this.matchedText,
  });

  factory FAQSearchResult.fromJson(Map<String, dynamic> json) => _$FAQSearchResultFromJson(json);
  Map<String, dynamic> toJson() => _$FAQSearchResultToJson(this);

  FAQSearchResult copyWith({
    FAQ? faq,
    double? confidence,
    String? matchedText,
  }) {
    return FAQSearchResult(
      faq: faq ?? this.faq,
      confidence: confidence ?? this.confidence,
      matchedText: matchedText ?? this.matchedText,
    );
  }

  bool get isHighConfidence => confidence >= 0.7;
  bool get isMediumConfidence => confidence >= 0.5 && confidence < 0.7;
  bool get isLowConfidence => confidence < 0.5;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FAQSearchResult &&
        other.faq == faq &&
        other.confidence == confidence &&
        other.matchedText == matchedText;
  }

  @override
  int get hashCode {
    return faq.hashCode ^ confidence.hashCode ^ matchedText.hashCode;
  }

  @override
  String toString() {
    return 'FAQSearchResult(faq: $faq, confidence: $confidence, matchedText: $matchedText)';
  }
}





