/// A small success/data/error wrapper for read operations.
class LoadResult<T> {
  const LoadResult._(this._success, this.data, this.errorMessage);

  factory LoadResult.success(T data) => LoadResult<T>._(true, data, null);

  factory LoadResult.error(String? message) =>
      LoadResult<T>._(false, null, message);

  final bool _success;
  final T? data;
  final String? errorMessage;

  bool get isSuccess => _success;
}

/// Small result object returned by repository write operations.
class OperationResult {
  const OperationResult._(this._success, this.message);

  factory OperationResult.ok([String? message]) =>
      OperationResult._(true, message);

  factory OperationResult.error(String? message) =>
      OperationResult._(false, message);

  final bool _success;
  final String? message;

  bool get isSuccess => _success;
}
