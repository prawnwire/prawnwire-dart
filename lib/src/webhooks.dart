import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Verifies the `Prawnwire-Signature` header of a webhook delivery.
///
/// The header is `t=<unix seconds>,v1=<hex>`. The signature is the HMAC SHA-256 of `<t>.<body>`,
/// keyed with the whole endpoint secret, `whsec_` prefix included. Pass the body exactly as it
/// arrived, before any JSON parsing. These functions never throw on bad input: they return false.
abstract final class Webhooks {
  /// Whether [header] is a valid, fresh signature of [payload] made with [secret].
  ///
  /// A timestamp further than [toleranceSeconds] from [now] (a Unix time in seconds, the clock by
  /// default) is refused, in the past or the future. An age of exactly the tolerance is accepted.
  static bool verifySignature({
    required String payload,
    required String header,
    required String secret,
    int toleranceSeconds = 300,
    int? now,
  }) =>
      verifySignatureBytes(
        payload: utf8.encode(payload),
        header: header,
        secret: secret,
        toleranceSeconds: toleranceSeconds,
        now: now,
      );

  /// Like [verifySignature], for a body held as bytes.
  static bool verifySignatureBytes({
    required List<int> payload,
    required String header,
    required String secret,
    int toleranceSeconds = 300,
    int? now,
  }) {
    String? timestamp;
    String? signature;
    for (final part in header.split(',')) {
      final at = part.indexOf('=');
      if (at < 0) continue;
      final name = part.substring(0, at).trim();
      final value = part.substring(at + 1).trim();
      if (name == 't') timestamp ??= value;
      if (name == 'v1') signature ??= value;
    }
    if (timestamp == null || signature == null) return false;
    if (!RegExp(r'^[0-9]+$').hasMatch(timestamp)) return false;
    final signedAt = int.tryParse(timestamp);
    final given = _hexDecode(signature);
    if (signedAt == null || given == null) return false;

    final current = now ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if ((current - signedAt).abs() > toleranceSeconds) return false;

    final expected = Hmac(sha256, utf8.encode(secret))
        .convert([...utf8.encode('$timestamp.'), ...payload]).bytes;
    return _sameBytes(expected, given);
  }
}

List<int>? _hexDecode(String hex) {
  if (hex.length.isOdd || !RegExp(r'^[0-9a-fA-F]*$').hasMatch(hex)) return null;
  return [
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16)
  ];
}

/// Compares in time that does not depend on where the bytes differ.
bool _sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var difference = 0;
  for (var i = 0; i < a.length; i++) {
    difference |= a[i] ^ b[i];
  }
  return difference == 0;
}
