// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Notice _$NoticeFromJson(Map<String, dynamic> json) => _Notice(
  id: json['id'] as String,
  category: $enumDecode(_$CategoryEnumMap, json['category']),
  titleEn: json['title_en'] as String,
  titleBn: json['title_bn'] as String,
  bodyEn: json['body_en'] as String,
  bodyBn: json['body_bn'] as String,
  publishedAt: json['published_at'] as String,
  isRead: json['is_read'] as bool,
  attachment: json['attachment'] as String?,
);

Map<String, dynamic> _$NoticeToJson(_Notice instance) => <String, dynamic>{
  'id': instance.id,
  'category': _$CategoryEnumMap[instance.category]!,
  'title_en': instance.titleEn,
  'title_bn': instance.titleBn,
  'body_en': instance.bodyEn,
  'body_bn': instance.bodyBn,
  'published_at': instance.publishedAt,
  'is_read': instance.isRead,
  'attachment': instance.attachment,
};

const _$CategoryEnumMap = {
  Category.classes: 'classes',
  Category.exams: 'exams',
  Category.general: 'general',
};
