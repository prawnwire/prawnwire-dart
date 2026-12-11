import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Deep equality where `true` is not `1` and a string is not a number. Key order is ignored.
bool sameValue(Object? actual, Object? expected) {
  if (actual is bool || expected is bool) {
    return actual is bool && expected is bool && actual == expected;
  }
  if (actual is num && expected is num) return actual == expected;
  if (actual is Map && expected is Map) {
    return actual.length == expected.length &&
        expected.keys.every((key) =>
            actual.containsKey(key) && sameValue(actual[key], expected[key]));
  }
  if (actual is List && expected is List) {
    if (actual.length != expected.length) return false;
    for (var i = 0; i < actual.length; i++) {
      if (!sameValue(actual[i], expected[i])) return false;
    }
    return true;
  }
  return actual.runtimeType == expected.runtimeType && actual == expected;
}

/// Why the request the server saw differs from `case.request`, or null when it matches.
String? mismatchReason(
  Map<String, Object?> expected,
  String method,
  String rawPath,
  String rawQuery,
  HttpHeaders headers,
  List<int> body,
) {
  if (method != expected['method']) {
    return 'method $method != ${expected['method']}';
  }
  if (rawPath != '/v1${expected['path']}') {
    return 'path $rawPath != /v1${expected['path']}';
  }

  final query = <String, String>{};
  if (rawQuery.isNotEmpty) {
    for (final pair in rawQuery.split('&')) {
      final at = pair.indexOf('=');
      final name =
          Uri.decodeQueryComponent(at < 0 ? pair : pair.substring(0, at));
      final value =
          at < 0 ? '' : Uri.decodeQueryComponent(pair.substring(at + 1));
      if (query.containsKey(name)) {
        return 'duplicate query parameter $name in $rawQuery';
      }
      query[name] = value;
    }
  }
  final wanted =
      (expected['query'] as Map<String, Object?>? ?? {}).cast<String, String>();
  final matches = (expected['queryMatches'] as Map<String, Object?>? ?? {})
      .cast<String, String>();
  final names = {...wanted.keys, ...matches.keys};
  if (!(query.length == names.length && query.keys.every(names.contains))) {
    return 'query keys ${query.keys.toList()..sort()} != ${names.toList()..sort()}';
  }
  for (final entry in wanted.entries) {
    if (query[entry.key] != entry.value) {
      return 'query ${entry.key}=${query[entry.key]} != ${entry.value}';
    }
  }
  for (final entry in matches.entries) {
    if (!RegExp(entry.value).hasMatch(query[entry.key]!)) {
      return 'query ${entry.key}=${query[entry.key]} does not match ${entry.value}';
    }
  }

  final wantedHeaders = (expected['headers'] as Map<String, Object?>? ?? {})
      .cast<String, String>();
  for (final entry in wantedHeaders.entries) {
    var seen = headers.value(entry.key);
    if (entry.key.toLowerCase() == 'content-type' && seen != null) {
      seen = seen.split(';').first.trim();
    }
    if (seen != entry.value) {
      return 'header ${entry.key}=$seen != ${entry.value}';
    }
  }
  final matchHeaders = (expected['headersMatch'] as Map<String, Object?>? ?? {})
      .cast<String, String>();
  for (final entry in matchHeaders.entries) {
    final seen = headers.value(entry.key);
    if (seen == null || !RegExp(entry.value).hasMatch(seen)) {
      return 'header ${entry.key}=$seen does not match ${entry.value}';
    }
  }

  if (expected.containsKey('body')) {
    final Object? parsed;
    try {
      parsed = jsonDecode(utf8.decode(body));
    } on FormatException {
      return 'body is not JSON: ${utf8.decode(body, allowMalformed: true)}';
    }
    if (!sameValue(parsed, expected['body'])) {
      return 'body ${jsonEncode(parsed)} != ${jsonEncode(expected['body'])}';
    }
  } else {
    if (body.isNotEmpty) {
      return 'unexpected body ${utf8.decode(body, allowMalformed: true)}';
    }
    if (headers.value('content-type') != null) {
      return 'a request without a body sent a content-type';
    }
  }
  return null;
}

/// The conformance mock server (section 3 of the conformance README): a real HTTP server on 127.0.0.1.
///
/// One case at a time: arm it, let the SDK call it, then read how many requests it saw and why any failed.
class MockServer {
  MockServer._(this._server);

  /// Starts a server on a free port.
  static Future<MockServer> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final mock = MockServer._(server);
    server.listen(mock._handle);
    return mock;
  }

  final HttpServer _server;
  Map<String, Object?>? _request;
  Map<String, Object?>? _response;
  bool _armed = false;
  int _count = 0;
  final List<String> _mismatches = [];
  Completer<void> _release = Completer<void>();

  /// The base URL of the mock, including `/v1`.
  String get baseUrl => 'http://127.0.0.1:${_server.port}/v1';

  /// Gets ready for one case.
  void arm(Map<String, Object?>? request, Map<String, Object?>? response) {
    _request = request;
    _response = response;
    _armed = true;
    _count = 0;
    _mismatches.clear();
    _release = Completer<void>();
  }

  /// Ends the case: frees any held connection and returns how many requests came and why any failed.
  ({int count, List<String> mismatches}) finish() {
    if (!_release.isCompleted) _release.complete();
    return (count: _count, mismatches: List.of(_mismatches));
  }

  /// Stops the server.
  Future<void> close() {
    if (!_release.isCompleted) _release.complete();
    return _server.close(force: true);
  }

  Future<void> _handle(HttpRequest request) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in request) {
      builder.add(chunk);
    }
    _count++;
    final String? reason;
    if (!_armed) {
      reason = 'no case is armed';
    } else if (_request == null) {
      reason = 'this case expects no request';
    } else {
      reason = mismatchReason(
        _request!,
        request.method,
        request.uri.path,
        request.uri.query,
        request.headers,
        builder.takeBytes(),
      );
    }
    final response = request.response;
    if (reason != null) {
      _mismatches.add(reason);
      await _send(
          response, 599, {}, utf8.encode(jsonEncode({'mismatch': reason})));
      return;
    }
    final answer = _response!;
    switch (answer['behavior']) {
      case 'hang':
        final socket = await response.detachSocket(writeHeaders: false);
        await _release.future;
        socket.destroy();
      case 'closeConnection':
        final socket = await response.detachSocket(writeHeaders: false);
        socket.destroy();
      default:
        final List<int> payload;
        if (answer.containsKey('body')) {
          payload = utf8.encode(jsonEncode(answer['body']));
        } else if (answer.containsKey('bodyText')) {
          payload = utf8.encode(answer['bodyText'] as String);
        } else {
          payload = base64Decode(answer['bodyBase64'] as String);
        }
        final headers = (answer['headers'] as Map<String, Object?>? ?? {})
            .cast<String, String>();
        await _send(response, answer['status'] as int, headers, payload);
    }
  }

  /// Writes the answer byte for byte, so the HTTP library adds no header the case did not ask for.
  Future<void> _send(HttpResponse response, int status,
      Map<String, String> headers, List<int> payload) async {
    final socket = await response.detachSocket(writeHeaders: false);
    final head = StringBuffer('HTTP/1.1 $status Answer\r\n');
    headers.forEach((name, value) => head.write('$name: $value\r\n'));
    head.write(
        'content-length: ${payload.length}\r\nconnection: close\r\n\r\n');
    socket
      ..add(ascii.encode(head.toString()))
      ..add(payload);
    await socket.flush();
    await socket.close();
  }
}
