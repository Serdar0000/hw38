import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../datasources/notes_local_data_source.dart';
import '../datasources/notes_remote_data_source.dart';
import '../exceptions/data_exceptions.dart';
import '../mappers/note_mapper.dart';

class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl({
    required NotesRemoteDataSource remoteDataSource,
    required NotesLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  final NotesRemoteDataSource _remoteDataSource;
  final NotesLocalDataSource _localDataSource;

  @override
  Stream<Either<Failure, List<Note>>> getNotes() async* {
    // 1) Emit cached data first so UI has immediate state offline.
    try {
      final localEntities = await _localDataSource.getCachedNotes();
      final cachedDomain = NoteMapper.dbToDomainList(localEntities);
      yield Right(cachedDomain);
    } on DataParsingException catch (e) {
      yield Left(CacheFailure('Cache parsing error: ${e.message}'));
    } on MissingFieldException catch (e) {
      yield Left(CacheFailure('Cache missing required field: ${e.fieldName}'));
    } catch (e) {
      yield Left(CacheFailure('Unexpected cache error: $e'));
    }

    // 2) Fetch remote, refresh local cache, emit fresh state.
    try {
      final remoteDtos = await _remoteDataSource.fetchNotes();

      // Empty payload is a valid scenario: clear/overwrite cache with empty list.
      if (remoteDtos.isEmpty) {
        await _localDataSource.cacheNotes(const []);
        yield const Right([]);
        return;
      }

      final domainNotes = NoteMapper.apiToDomainList(remoteDtos);
      final dbEntities = NoteMapper.domainToDbList(domainNotes);

      await _localDataSource.cacheNotes(dbEntities);
      yield Right(domainNotes);
    } on NetworkException catch (e) {
      yield Left(NetworkFailure(e.message));
    } on MissingFieldException catch (e) {
      yield Left(ValidationFailure('Remote missing required field: ${e.fieldName}'));
    } on DataParsingException catch (e) {
      yield Left(ParsingFailure('Remote parsing error: ${e.message}'));
    } catch (e) {
      yield Left(ParsingFailure('Unexpected remote error: $e'));
    }
  }
}
