import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'exception.dart';
import 'response_error.dart';
import 'results.dart';
import 'version.dart';

/// The default base URL of the Prawnwire API.
const String defaultBaseUrl = 'https://api.prawnwire.com/v1';

/// The default timeout for one whole exchange.
const Duration defaultTimeout = Duration(seconds: 30);

typedef _Answer = ({int status, Map<String, String> headers, Uint8List body});

/// Percent-encodes [value] as one URL component: every UTF-8 byte except `A-Z a-z 0-9 - _ . ~`
/// becomes `%XX` with uppercase hex.
String encodeComponent(String value) {
  final out = StringBuffer();
  for (final byte in utf8.encode(value)) {
    final unreserved = (byte >= 0x30 && byte <= 0x39) ||
        (byte >= 0x41 && byte <= 0x5a) ||
        (byte >= 0x61 && byte <= 0x7a) ||
        byte == 0x2d ||
        byte == 0x5f ||
        byte == 0x2e ||
        byte == 0x7e;
    if (unreserved) {
      out.writeCharCode(byte);
    } else {
      out
        ..write('%')
        ..write(byte.toRadixString(16).toUpperCase().padLeft(2, '0'));
    }
  }
  return out.toString();
}

/// A date filter as the API takes it: a [DateTime] as ISO 8601 in UTC, a [String] unchanged.
String formatDate(Object value) {
  if (value is DateTime) return value.toUtc().toIso8601String();
  if (value is String) return value;
  throw ArgumentError.value(value, 'date', 'Expected a DateTime or a String.');
}

/// Runs requests against the API. It holds the key and no per-request state.
class Transport {
  /// Creates a transport. A [timeout] of `null` waits as long as it takes.
  Transport({
    required String apiKey,
    required String baseUrl,
    required Duration? timeout,
    required http.Client client,
    required bool ownsClient,
  })  : _apiKey = apiKey,
        _baseUrl = baseUrl,
        _timeout = timeout,
        _client = client,
        _ownsClient = ownsClient;

  final String _apiKey;
  final String _baseUrl;
  final Duration? _timeout;
  final http.Client _client;
  final bool _ownsClient;

  /// Closes the HTTP client, unless the caller supplied it.
  void close() {
    if (_ownsClient) _client.close();
  }

  /// Sends a request and reads the JSON answer with [parse]. A null [body] sends no body at all.
  Future<T> send<T>(
    String method,
    String path, {
    required T Function(Object? json) parse,
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
  }) async {
    final answer = await _exchange(method, path,
        query: query, body: body, headers: headers, accept: 'application/json');
    if (answer.status < 200 || answer.status >= 300) {
      throw errorFromResponse(
          answer.status, answer.body, answer.headers['retry-after']);
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(answer.body));
    } on FormatException catch (error) {
      throw PrawnwireException(
        status: answer.status,
        code: 'invalid_response',
        message: 'The API answered with a body that is not valid JSON.',
        cause: error,
      );
    }
    try {
      return parse(decoded);
    } on TypeError catch (error) {
      throw PrawnwireException(
        status: answer.status,
        code: 'invalid_response',
        message: 'The API answered with a body of an unexpected shape.',
        cause: error,
      );
    }
  }

  /// Downloads a file: the bytes of a 2xx answer, or the API's JSON error.
  Future<AttachmentDownload> download(String path) async {
    final answer = await _exchange('GET', path, accept: '*/*');
    if (answer.status < 200 || answer.status >= 300) {
      throw errorFromResponse(
          answer.status, answer.body, answer.headers['retry-after']);
    }
    return AttachmentDownload(
      content: answer.body,
      contentType: answer.headers['content-type'],
      filename: _filenameFrom(answer.headers['content-disposition']),
    );
  }

  Uri _uri(String path, Map<String, Object?>? query) {
    final params = <String>[];
    query?.forEach((name, value) {
      if (value == null) return;
      final text = value is DateTime ? formatDate(value) : '$value';
      params.add('${encodeComponent(name)}=${encodeComponent(text)}');
    });
    return Uri.parse(
        '$_baseUrl$path${params.isEmpty ? '' : '?${params.join('&')}'}');
  }

  Future<_Answer> _exchange(
    String method,
    String path, {
    required String accept,
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
  }) {
    final abort = Completer<void>();
    final request = http.AbortableRequest(method, _uri(path, query),
        abortTrigger: abort.future)
      ..headers['authorization'] = 'Bearer $_apiKey'
      ..headers['accept'] = accept
      ..headers['user-agent'] = 'prawnwire-dart/$packageVersion'
      ..headers.addAll(headers ?? const {});
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.bodyBytes = utf8.encode(jsonEncode(body));
    }
    final exchange = _run(request);
    final limit = _timeout;
    if (limit == null) return exchange;
    return exchange.timeout(limit, onTimeout: () {
      abort.complete();
      throw PrawnwireException(
        status: 0,
        code: 'timeout',
        message: 'The request timed out after ${limit.inMilliseconds} ms.',
      );
    });
  }

  Future<_Answer> _run(http.BaseRequest request) async {
    try {
      final response = await _client.send(request);
      final bytes = await response.stream.toBytes();
      return (
        status: response.statusCode,
        headers: response.headers,
        body: bytes
      );
    } on http.ClientException catch (error) {
      throw PrawnwireException(
        status: 0,
        code: 'network_error',
        message:
            'Could not reach the Prawnwire API${error.message.isEmpty ? '' : ': ${error.message}'}',
        cause: error,
      );
    }
  }

  @override
  String toString() => 'Transport(baseUrl: $_baseUrl)';
}

final _filenameStar =
    RegExp(r"filename\*\s*=\s*UTF-8''([^;]+)", caseSensitive: false);
final _filenameQuoted =
    RegExp(r'(?<![*\w])filename\s*=\s*"([^"]*)"', caseSensitive: false);

String? _filenameFrom(String? disposition) {
  if (disposition == null) return null;
  final star = _filenameStar.firstMatch(disposition);
  if (star != null) {
    final encoded = star[1]!.trim();
    try {
      return Uri.decodeComponent(encoded);
    } on FormatException {
      return encoded;
    }
  }
  return _filenameQuoted.firstMatch(disposition)?[1];
}
