// lib/models/result.dart

class Result<T> {
  final T? data;
  final String? error;

  const Result({
    this.data,
    this.error,
  });

  bool get isSuccess => data != null;
}