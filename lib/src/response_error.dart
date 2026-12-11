import 'dart:convert';

import 'exception.dart';

const _months = {
  'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6, //
  'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
};

final _httpDate = RegExp(
    r'^[A-Za-z]{3}, (\d{2}) ([A-Za-z]{3}) (\d{4}) (\d{2}):(\d{2}):(\d{2}) GMT$');

/// Whole seconds from a `Retry-After` header: digits, or an HTTP date (rounded up, never below
/// zero). Anything else is `null`. [now] is the clock, for tests.
int? parseRetryAfter(String? header, {DateTime? now}) {
  if (header == null) return null;
  final value = header.trim();
  if (RegExp(r'^[0-9]+$').hasMatch(value)) return int.tryParse(value);
  final match = _httpDate.firstMatch(value);
  final month = match == null ? null : _months[match[2]!.toLowerCase()];
  if (match == null || month == null) return null;
  final date = DateTime.utc(
    int.parse(match[3]!),
    month,
    int.parse(match[1]!),
    int.parse(match[4]!),
    int.parse(match[5]!),
    int.parse(match[6]!),
  );
  final milliseconds =
      date.difference((now ?? DateTime.now()).toUtc()).inMilliseconds;
  final seconds = (milliseconds / 1000).ceil();
  return seconds < 0 ? 0 : seconds;
}

/// The exception for a non-2xx answer. The body decides what is in it, not the route: an email
/// style `{"ErrorCode": 400, "Message": "..."}`, an agent style `{"error": {"code": "...",
/// "message": "..."}}`, or neither (then the code is `http_error`).
PrawnwireException errorFromResponse(
    int status, List<int> body, String? retryAfter,
    {DateTime? now}) {
  Object code = 'http_error';
  var message = 'Request failed with status $status.';
  Object? decoded;
  try {
    decoded = jsonDecode(utf8.decode(body, allowMalformed: true));
  } on FormatException {
    decoded = null;
  }
  if (decoded is Map<String, Object?>) {
    final errorCode = decoded['ErrorCode'];
    final error = decoded['error'];
    if (errorCode is num) {
      code = errorCode.toInt();
      final text = decoded['Message'];
      if (text is String) message = text;
    } else if (error is Map<String, Object?>) {
      final errorName = error['code'];
      final text = error['message'];
      if (errorName is String) code = errorName;
      if (text is String) message = text;
    }
  }
  return PrawnwireException(
    status: status,
    code: code,
    message: message,
    retryAfter: status == 429 ? parseRetryAfter(retryAfter, now: now) : null,
  );
}
