import 'package:freezed_annotation/freezed_annotation.dart';
part 'notice.freezed.dart';
part 'notice.g.dart';

enum Category { classes, exams, general }

@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required Category category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    required bool isRead,
    String? attachment,
  }) = _Notice;
  factory Notice.fromJson(Map<String, dynamic> json) => _$NoticeFromJson(json);
}

enum Fault { load, save, empty, offline }

abstract interface class Repository {
  Set<Fault> get switches;
  Future<List<Notice>> fetch({bool unread = false});
  Future<bool> read(String? id, {bool value = true});
  Future<bool> persist();
  Future<void> reset();
}
