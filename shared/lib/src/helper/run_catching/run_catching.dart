import '../../../shared.dart';

Result<O> runCatching<O>({
  required O Function() action,
}) {
  try {
    return Result.success(action.call());
  } on AppException catch (e) {
    return Result.failure(e);
  }
}

Future<Result<O>> runAsyncCatching<O>({
  required Future<O> Function() action,
}) async {
  try {
    final output = await action.call();

    return Result.success(output);
  } on AppException catch (e) {
    return Result.failure(e);
  }
}


Future<void> runBlocCatching<O>({
  required Future<void> Function() action,
  Future<void> Function()? doOnRetry,
  Future<void> Function(AppException)? doOnError,
}) async {
  try {
    await action.call();
  } on AppException catch (e) {
    await doOnError?.call(e);
  }
}