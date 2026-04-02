import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/note.dart';

abstract class NotesRepository {
  Stream<Either<Failure, List<Note>>> getNotes();
}
