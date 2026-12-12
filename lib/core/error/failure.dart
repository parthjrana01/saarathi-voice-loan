/// Every repository and service returns [Result]: a value or an [AppFailure].
sealed class AppFailure {
  const AppFailure(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class StorageFailure extends AppFailure {
  const StorageFailure(super.message);
}

class NotAllowedFailure extends AppFailure {
  const NotAllowedFailure(super.message);
}

class MissingKeyFailure extends AppFailure {
  const MissingKeyFailure() : super('No Sarvam key entered');
}

class InvalidKeyFailure extends AppFailure {
  const InvalidKeyFailure() : super('Sarvam rejected the key (403)');
}

class RateLimitedFailure extends AppFailure {
  const RateLimitedFailure() : super('Too many requests (429)');
}

class BadAudioFailure extends AppFailure {
  const BadAudioFailure(super.message);
}

class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message);
}

class NoSpeechFailure extends AppFailure {
  const NoSpeechFailure() : super('No speech in the recording');
}

class PermissionFailure extends AppFailure {
  const PermissionFailure(super.message);
}

sealed class Result<T> {
  const Result();

  R fold<R>(R Function(AppFailure failure) onErr, R Function(T value) onOk) =>
      switch (this) {
        Ok<T>(:final value) => onOk(value),
        Err<T>(:final failure) => onErr(failure),
      };

  bool get isOk => this is Ok<T>;
  T? get valueOrNull => switch (this) {
    Ok<T>(:final value) => value,
    Err<T>() => null,
  };
  AppFailure? get failureOrNull => switch (this) {
    Ok<T>() => null,
    Err<T>(:final failure) => failure,
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final AppFailure failure;
}

/// Runs [body] and turns any thrown error into a [StorageFailure].
Future<Result<T>> guardStorage<T>(Future<T> Function() body) async {
  try {
    return Ok(await body());
  } on AppFailure catch (f) {
    return Err(f);
  } catch (e) {
    return Err(StorageFailure(e.toString()));
  }
}
