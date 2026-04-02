import '../../domain/entities/note.dart';
import '../exceptions/data_exceptions.dart';
import '../models/note_api_dto.dart';
import '../models/note_db_entity.dart';

class NoteMapper {
  static List<Note> apiToDomainList(List<NoteApiDto> source) {
    if (source.isEmpty) {
      return const [];
    }

    return source.map((dto) => dto.toDomain()).toList(growable: false);
  }

  static List<Note> dbToDomainList(List<NoteDbEntity> source) {
    if (source.isEmpty) {
      return const [];
    }

    return source.map((entity) => entity.toDomain()).toList(growable: false);
  }

  static List<NoteDbEntity> domainToDbList(List<Note> source) {
    if (source.isEmpty) {
      return const [];
    }

    return source
        .map((note) {
          if (note.id.trim().isEmpty) {
            throw DataParsingException('Note.id must not be empty');
          }
          return NoteDbEntity.fromDomain(note);
        })
        .toList(growable: false);
  }
}
