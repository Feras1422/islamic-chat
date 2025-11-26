// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'faq.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FAQ _$FAQFromJson(Map<String, dynamic> json) => FAQ(
      id: (json['id'] as num).toInt(),
      question: json['question'] as String,
      answer: json['answer'] as String,
      tags: json['tags'] as String?,
      language: json['language'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$FAQToJson(FAQ instance) => <String, dynamic>{
      'id': instance.id,
      'question': instance.question,
      'answer': instance.answer,
      'tags': instance.tags,
      'language': instance.language,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

FAQSearchResult _$FAQSearchResultFromJson(Map<String, dynamic> json) =>
    FAQSearchResult(
      faq: FAQ.fromJson(json['faq'] as Map<String, dynamic>),
      confidence: (json['confidence'] as num).toDouble(),
      matchedText: json['matchedText'] as String?,
    );

Map<String, dynamic> _$FAQSearchResultToJson(FAQSearchResult instance) =>
    <String, dynamic>{
      'faq': instance.faq,
      'confidence': instance.confidence,
      'matchedText': instance.matchedText,
    };
