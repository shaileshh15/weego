class RetryOnErrorConstants {
  const RetryOnErrorConstants._();

  static int maxRetries = 0;
  static Duration retryInterval = const Duration(seconds: 3);
}
