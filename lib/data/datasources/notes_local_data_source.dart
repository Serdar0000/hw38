import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../exceptions/data_exceptions.dart';
import '../models/note_db_entity.dart';

abstract class NotesLocalDataSource {
  Future<List<NoteDbEntity>> getCachedNotes();

  Future<void> cacheNotes(List<NoteDbEntity> notes);
}

class NotesLocalDataSourceImpl implements NotesLocalDataSource {
  NotesLocalDataSourceImpl({required SharedPreferences sharedPreferences})
      : _sharedPreferences = sharedPreferences;

  static const _notesKey = 'cached_notes';

  final SharedPreferences _sharedPreferences;

  @override
  Future<List<NoteDbEntity>> getCachedNotes() async {
    final raw = _sharedPreferences.getString(_notesKey);
    if (raw == null || raw.trim().isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw DataParsingException('Local cache has invalid JSON shape');
    }

    final result = <NoteDbEntity>[];
    for (final item in decoded) {
      if (item is! Map<String, dynamic>) {
        throw DataParsingException('Local cache item is not an object');
      }
      result.add(NoteDbEntity.fromJson(item));
    }

    return result;
  }

  @override
  Future<void> cacheNotes(List<NoteDbEntity> notes) async {
    final jsonList = notes.map((e) => e.toJson()).toList(growable: false);
    final encoded = jsonEncode(jsonList);
    final saved = await _sharedPreferences.setString(_notesKey, encoded);

    if (!saved) {
      throw DataParsingException('Unable to save cache');
    }
  }
}
