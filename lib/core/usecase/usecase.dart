/// Base contract for Clean Architecture use cases.
abstract interface class UseCase<T, Params> {
  Future<T> call(Params params);
}

/// Base contract for synchronous use cases.
abstract interface class SyncUseCase<T, Params> {
  T call(Params params);
}

/// Marker parameter class for use cases that take no arguments.
final class NoParams {
  const NoParams();

  @override
  bool operator ==(Object other) => other is NoParams;

  @override
  int get hashCode => runtimeType.hashCode;
}
