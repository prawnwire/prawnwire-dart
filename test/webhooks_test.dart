import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:prawnwire/prawnwire.dart';
import 'package:test/test.dart';

void main() {
  final file = jsonDecode(File('test/cases.json').readAsStringSync())
      as Map<String, Object?>;
  final vectors = [
    for (final v in file['webhookSignatureCases'] as List<Object?>)
      v as Map<String, Object?>
  ];
  var executed = 0;

  for (final vector in vectors) {
    test(vector['id'] as String, () {
      final valid = vector['valid'] as bool;
      final text = Webhooks.verifySignature(
        payload: vector['payload'] as String,
        header: vector['header'] as String,
        secret: vector['secret'] as String,
        toleranceSeconds: vector['toleranceSeconds'] as int,
        now: vector['now'] as int,
      );
      final bytes = Webhooks.verifySignatureBytes(
        payload: utf8.encode(vector['payload'] as String),
        header: vector['header'] as String,
        secret: vector['secret'] as String,
        toleranceSeconds: vector['toleranceSeconds'] as int,
        now: vector['now'] as int,
      );
      expect(text, valid, reason: vector['description'] as String);
      expect(bytes, valid, reason: vector['description'] as String);
      executed++;
    });
  }

  test('every vector ran', () {
    expect(executed, vectors.length);
  });

  test('the clock is the default for now', () {
    const secret = 'whsec_clock';
    final t = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final signature = Hmac(sha256, utf8.encode(secret))
        .convert(utf8.encode('$t.{}'))
        .toString();
    expect(
        Webhooks.verifySignature(
            payload: '{}', header: 't=$t,v1=$signature', secret: secret),
        isTrue);
    expect(
        Webhooks.verifySignature(
            payload: '{}',
            header: 't=${t - 400},v1=$signature',
            secret: secret),
        isFalse);
  });
}
