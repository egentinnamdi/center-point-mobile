import '../result/result.dart';

/// Base contract for every single-responsibility Domain UseCase.
abstract interface class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

/// Sentinel parameter class for UseCases that take no input arguments.
final class NoParams {
  const NoParams();
}
