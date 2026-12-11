import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:prawnwire/prawnwire.dart';
import 'package:prawnwire/src/response_error.dart';
import 'package:prawnwire/src/transport.dart';
import 'package:prawnwire/src/version.dart';
import 'package:test/test.dart';

const _key = 'pw_live_abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQ';

class _SpyClient extends http.BaseClient {
  final requests = <http.BaseRequest>[];
  var closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    final body = utf8.encode(jsonEncode({
      'org': {'id': 'o', 'name': 'n', 'slug': 's'},
      'key': {
        'id': 'k',
        'name': 'n',
        'prefix': 'pw_live_abc',
        'scopes': <String>[],
        'test': false,
        'allowed_ips': <String>[],
        'allowed_domains': <String>[],
      },
    }));
    return http.StreamedResponse(Stream.value(body), 200,
        headers: {'content-type': 'application/json'});
  }

  @override
  void close() => closed = true;
}

Future<String> _probe(Map<String, String> environment) async {
  final result = await Process.run(
    Platform.resolvedExecutable,
    ['test/support/env_probe.dart'],
    environment: environment,
    includeParentEnvironment: false,
  );
  expect(result.exitCode, 0, reason: '${result.stderr}');
  return (result.stdout as String).trim();
}

void main() {
  test('neither the client nor an exception shows the API key', () {
    final client = Prawnwire(apiKey: _key, environment: {});
    expect(client.toString(), isNot(contains(_key)));
    expect(client.toString(), isNot(contains('pw_live')));
    client.close();
    const error =
        PrawnwireException(status: 401, code: 'unauthorized', message: 'No.');
    expect(error.toString(),
        'PrawnwireException(status: 401, code: unauthorized): No.');
  });

  test('the version in the User-Agent is the version in pubspec.yaml',
      () async {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(RegExp(r'^version: (\S+)$', multiLine: true).firstMatch(pubspec)![1],
        packageVersion);
    final spy = _SpyClient();
    final client = Prawnwire(apiKey: _key, httpClient: spy, environment: {});
    await client.me();
    expect(spy.requests.single.headers['user-agent'],
        'prawnwire-dart/$packageVersion');
    expect(spy.requests.single.headers['authorization'], 'Bearer $_key');
  });

  test('a supplied HTTP client is used and left open', () async {
    final spy = _SpyClient();
    final client = Prawnwire(apiKey: _key, httpClient: spy, environment: {});
    await client.me();
    client.close();
    expect(spy.requests, hasLength(1));
    expect(spy.closed, isFalse);
  });

  test(
      'the key is read from the process environment, through the conditional import',
      () async {
    expect(await _probe({'PRAWNWIRE_API_KEY': _key}), 'ok');
    expect(await _probe({'PRAWNWIRE_API_KEY': '   '}), 'missing_api_key');
    expect(await _probe({}), 'missing_api_key');
  });

  test('only the conditionally imported file uses dart:io', () {
    final users = [
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File &&
            entity.readAsStringSync().contains("import 'dart:io'"))
          entity.uri.pathSegments.last,
    ];
    expect(users, ['environment_io.dart']);
  });

  group('Retry-After', () {
    final now = DateTime.utc(1994, 11, 6, 8, 49, 7, 400);
    test('digits', () => expect(parseRetryAfter(' 120 '), 120));
    test('a date in the future rounds up to whole seconds', () {
      expect(parseRetryAfter('Sun, 06 Nov 1994 08:49:37 GMT', now: now), 30);
    });
    test('a date in the past is zero', () {
      expect(parseRetryAfter('Sun, 06 Nov 1994 08:00:00 GMT', now: now), 0);
    });
    test('anything else is null', () {
      expect(parseRetryAfter('soon'), isNull);
      expect(parseRetryAfter(null), isNull);
      expect(parseRetryAfter('-5'), isNull);
    });
  });

  group('error bodies are read by shape', () {
    List<int> body(Object value) => utf8.encode(jsonEncode(value));

    test('an email style body on any route', () {
      final error = errorFromResponse(
          422, body({'ErrorCode': 405, 'Message': 'Over the limit.'}), null);
      expect((error.status, error.code, error.message),
          (422, 405, 'Over the limit.'));
    });
    test('an agent style body on any route', () {
      final error = errorFromResponse(
          403,
          body({
            'error': {'code': 'daily_cap', 'message': 'Capped.'}
          }),
          null);
      expect((error.code, error.message), ('daily_cap', 'Capped.'));
    });
    test('a JSON body of neither shape', () {
      final error = errorFromResponse(
          413, body({'code': 'PAYLOAD_TOO_LARGE', 'message': 'Big.'}), null);
      expect((error.code, error.message),
          ('http_error', 'Request failed with status 413.'));
    });
    test('a body that is not JSON', () {
      final error =
          errorFromResponse(502, utf8.encode('<html>Bad gateway</html>'), null);
      expect(error.code, 'http_error');
    });
    test('retryAfter only on 429', () {
      expect(errorFromResponse(429, body({}), '60').retryAfter, 60);
      expect(errorFromResponse(503, body({}), '60').retryAfter, isNull);
    });
  });

  test('path segments and query values are percent-encoded byte by byte', () {
    expect(encodeComponent('a/b c+d@e~f-g_h.i'), 'a%2Fb%20c%2Bd%40e~f-g_h.i');
    expect(encodeComponent('\u00e9'), '%C3%A9');
  });

  test('a date filter is a DateTime or a string', () {
    expect(formatDate(DateTime.utc(2026, 12, 1, 9, 30)),
        '2026-12-01T09:30:00.000Z');
    expect(formatDate('2026-12-01'), '2026-12-01');
    expect(() => formatDate(5), throwsArgumentError);
  });
}
