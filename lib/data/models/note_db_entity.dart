import '../../domain/entities/note.dart';
import '../exceptions/data_exceptions.dart';

class NoteDbEntity {
  const NoteDbEntity({
    required this.id,
    required this.title,
    required this.content,
    required this.updatedAtEpochMs,
  });

  final String id;
  final String title;
  final String content;
  final int updatedAtEpochMs;

  factory NoteDbEntity.fromJson(Map<String, dynamic> json) {
    final dynamic id = json['id'];
    final dynamic title = json['title'];
    final dynamic content = json['content'];
    final dynamic updatedAtEpochMs = json['updated_at_epoch_ms'];

    if (id == null || id.toString().trim().isEmpty) {
      throw MissingFieldException('id');
    }
    if (title == null || title.toString().trim().isEmpty) {
      throw MissingFieldException('title');
    }
    if (content == null) {
      throw MissingFieldException('content');
    }
    if (updatedAtEpochMs is! int) {
      throw DataParsingException('updated_at_epoch_ms must be int');
    }

    return NoteDbEntity(
      id: id.toString(),
      title: title.toString(),
      content: content.toString(),
      updatedAtEpochMs: updatedAtEpochMs,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'updated_at_epoch_ms': updatedAtEpochMs,
      };

  Note toDomain() {
    return Note(
      id: id,
      title: title,
      content: content,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtEpochMs, isUtc: true),
    );
  }

  static NoteDbEntity fromDomain(Note note) {
    return NoteDbEntity(
      id: note.id,
      title: note.title,
      content: note.content,
      updatedAtEpochMs: note.updatedAt.toUtc().millisecondsSinceEpoch,
    );
  }
}
