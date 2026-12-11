/// The one error type of this package. Every failure is a [PrawnwireException].
class PrawnwireException implements Exception {
  /// Creates an exception. Applications catch it; they rarely build one.
  const PrawnwireException({
    required this.status,
    required this.code,
    required this.message,
    this.retryAfter,
    this.cause,
  });

  /// The HTTP status, or `0` when no response arrived or the request was never sent.
  final int status;

  /// The API's error code: an `int` for the email style errors (`400`, `405`, `701`...), a `String`
  /// for the agent style ones (`not_found`, `daily_cap`...), or one of the client's own strings:
  /// `missing_api_key`, `network_error`, `timeout`, `invalid_response` and `http_error`.
  final Object code;

  /// A human readable message.
  final String message;

  /// Seconds to wait before trying again, from the `Retry-After` header of an HTTP 429, else `null`.
  final int? retryAfter;

  /// The underlying exception of a `network_error` or `timeout`, when there is one.
  final Object? cause;

  @override
  String toString() =>
      'PrawnwireException(status: $status, code: $code): $message';
}
