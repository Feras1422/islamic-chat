// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'question.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Question _$QuestionFromJson(Map<String, dynamic> json) => Question(
      id: (json['id'] as num).toInt(),
      userEmail: json['userEmail'] as String,
      question: json['question'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$QuestionToJson(Question instance) => <String, dynamic>{
      'id': instance.id,
      'userEmail': instance.userEmail,
      'question': instance.question,
      'status': instance.status,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

ScholarAnswer _$ScholarAnswerFromJson(Map<String, dynamic> json) =>
    ScholarAnswer(
      id: (json['id'] as num).toInt(),
      pendingId: (json['pendingId'] as num).toInt(),
      scholarEmail: json['scholarEmail'] as String,
      answer: json['answer'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ScholarAnswerToJson(ScholarAnswer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'pendingId': instance.pendingId,
      'scholarEmail': instance.scholarEmail,
      'answer': instance.answer,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

DeliveredAnswer _$DeliveredAnswerFromJson(Map<String, dynamic> json) =>
    DeliveredAnswer(
      id: (json['id'] as num).toInt(),
      userEmail: json['userEmail'] as String,
      pendingId: (json['pendingId'] as num?)?.toInt(),
      question: json['question'] as String,
      answer: json['answer'] as String,
      scholarEmail: json['scholarEmail'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      readAt: json['readAt'] == null
          ? null
          : DateTime.parse(json['readAt'] as String),
    );

Map<String, dynamic> _$DeliveredAnswerToJson(DeliveredAnswer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userEmail': instance.userEmail,
      'pendingId': instance.pendingId,
      'question': instance.question,
      'answer': instance.answer,
      'scholarEmail': instance.scholarEmail,
      'createdAt': instance.createdAt.toIso8601String(),
      'readAt': instance.readAt?.toIso8601String(),
    };
