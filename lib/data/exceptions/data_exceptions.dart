class DataParsingException implements Exception {
  DataParsingException(this.message);

  final String message;

  @override
  String toString() => 'DataParsingException(message: $message)';
}

class MissingFieldException implements Exception {
  MissingFieldException(this.fieldName);

  final String fieldName;

  @override
  String toString() => 'MissingFieldException(fieldName: $fieldName)';
}

class NetworkException implements Exception {
  NetworkException(this.message);

  final String message;

  @override
  String toString() => 'NetworkException(message: $message)';
}
