import '../../domain/entities/note.dart';
import '../exceptions/data_exceptions.dart';

class NoteApiDto {
  const NoteApiDto({
    required this.id,
    required this.title,
    required this.content,
    required this.updatedAtIso,
  });

  final String id;
  final String title;
  final String content;
  final String updatedAtIso;

  factory NoteApiDto.fromJson(Map<String, dynamic> json) {
    final dynamic id = json['id'];
    final dynamic title = json['title'];
    final dynamic content = json['content'];
    final dynamic updatedAt = json['updated_at'];

    if (id == null || id.toString().trim().isEmpty) {
      throw MissingFieldException('id');
    }
    if (title == null || title.toString().trim().isEmpty) {
      throw MissingFieldException('title');
    }
    if (content == null) {
      throw MissingFieldException('content');
    }
    if (updatedAt == null || updatedAt.toString().trim().isEmpty) {
      throw MissingFieldException('updated_at');
    }

    return NoteApiDto(
      id: id.toString(),
      title: title.toString(),
      content: content.toString(),
      updatedAtIso: updatedAt.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'updated_at': updatedAtIso,
      };

  Note toDomain() {
    final parsedDate = DateTime.tryParse(updatedAtIso);
    if (parsedDate == null) {
      throw DataParsingException('Invalid updated_at format: $updatedAtIso');
    }

    return Note(
      id: id,
      title: title,
      content: content,
      updatedAt: parsedDate,
    );
  }

  static NoteApiDto fromDomain(Note note) {
    return NoteApiDto(
      id: note.id,
      title: note.title,
      content: note.content,
      updatedAtIso: note.updatedAt.toUtc().toIso8601String(),
    );
  }
}
