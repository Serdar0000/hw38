import 'dart:convert';

import 'package:http/http.dart' as http;

import '../exceptions/data_exceptions.dart';
import '../models/note_api_dto.dart';

abstract class NotesRemoteDataSource {
  Future<List<NoteApiDto>> fetchNotes();
}

class NotesRemoteDataSourceImpl implements NotesRemoteDataSource {
  NotesRemoteDataSourceImpl({
    http.Client? client,
    this.mockResponseBody,
  }) : _client = client ?? http.Client();

  final http.Client _client;

  // Optional mock payload to simulate API behavior in tests/demo.
  final String? mockResponseBody;

  @override
  Future<List<NoteApiDto>> fetchNotes() async {
    final response = await _simulateRequest();

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw NetworkException('Request failed with status: ${response.statusCode}');
    }

    final body = response.body;
    if (body.trim().isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(body);
    if (decoded is! List) {
      throw DataParsingException('Remote payload must be a list');
    }

    final result = <NoteApiDto>[];
    for (final item in decoded) {
      if (item is! Map<String, dynamic>) {
        throw DataParsingException('Remote note item is not an object');
      }
      result.add(NoteApiDto.fromJson(item));
    }

    return result;
  }

  Future<http.Response> _simulateRequest() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final payload =
        mockResponseBody ??
        '[{"id":"1","title":"First","content":"Offline-first note","updated_at":"2026-04-02T07:00:00Z"}]';

    return http.Response(payload, 200);
  }

  void dispose() {
    _client.close();
  }
}
