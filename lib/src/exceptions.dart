/// Thrown when a dictionary file cannot be loaded, downloaded or imported.
///
/// Calling a method of `JMDict` in the wrong state, such as searching before
/// the dictionary is initialized, throws a [StateError] instead.
class JMDictException implements Exception {
  /// Creates an exception with a [message] and, optionally, the error that
  /// caused it.
  const JMDictException(this.message, [this.cause]);

  /// What went wrong.
  final String message;

  /// The underlying error, if there is one.
  ///
  /// When the failure happened while importing, this is the textual form of
  /// the original error, because the import runs on another isolate.
  final Object? cause;

  @override
  String toString() => cause == null
      ? 'JMDictException: $message'
      : 'JMDictException: $message ($cause)';
}
