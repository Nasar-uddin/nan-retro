/// Base failure type for Clean Architecture domain/data error handling.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other.runtimeType == runtimeType &&
        other is Failure &&
        other.message == message;
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @override
  String toString() => '$runtimeType(message: $message)';
}

/// Failure representing a local storage read/write error or corrupted data.
final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

/// Failure representing a platform channel error when talking to Android.
final class PlatformFailure extends Failure {
  const PlatformFailure(super.message);
}

/// Failure representing invalid or corrupted JSON / theme configuration data.
final class ParseFailure extends Failure {
  const ParseFailure(super.message);
}

/// Fallback failure for unexpected errors.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
