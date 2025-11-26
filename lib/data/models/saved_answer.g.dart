// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_answer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SavedAnswer _$SavedAnswerFromJson(Map<String, dynamic> json) => SavedAnswer(
      id: (json['id'] as num).toInt(),
      userEmail: json['userEmail'] as String,
      faqId: (json['faqId'] as num).toInt(),
      savedAt: DateTime.parse(json['savedAt'] as String),
    );

Map<String, dynamic> _$SavedAnswerToJson(SavedAnswer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userEmail': instance.userEmail,
      'faqId': instance.faqId,
      'savedAt': instance.savedAt.toIso8601String(),
    };
