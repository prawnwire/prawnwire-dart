import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:prawnwire/prawnwire.dart';
import 'package:test/test.dart';

import 'support/mock_server.dart';

typedef Input = Map<String, Object?>;

final _file = jsonDecode(File('test/cases.json').readAsStringSync())
    as Map<String, Object?>;
final _cases = [
  for (final c in _file['cases'] as List<Object?>) c as Map<String, Object?>
];
final _constants = _file['constants'] as Map<String, Object?>;

/// The shared missing-key message names the Node constructor. This SDK words it its own way.
const _ownMessages = {
  'No API key. Pass one to new Prawnwire(apiKey) or set the PRAWNWIRE_API_KEY environment variable.':
      'No API key. Pass one to Prawnwire(apiKey: ...) or set the PRAWNWIRE_API_KEY environment variable.',
};

/// A neutral input value as Dart: real bytes and date-times.
Object? toDart(Object? value) {
  if (value is Map<String, Object?>) {
    if (value.containsKey(r'$bytesBase64')) {
      return base64Decode(value[r'$bytesBase64'] as String);
    }
    if (value.containsKey(r'$datetime')) {
      return DateTime.parse(value[r'$datetime'] as String);
    }
    return value.map((key, entry) => MapEntry(key, toDart(entry)));
  }
  if (value is List<Object?>) return [for (final entry in value) toDart(entry)];
  return value;
}

String? _s(Input i, String key) => i[key] as String?;
int? _n(Input i, String key) => i[key] as int?;
bool? _b(Input i, String key) => i[key] as bool?;

List<String>? _list(Object? value) {
  if (value == null) return null;
  if (value is String) return [value];
  return [for (final entry in value as List<Object?>) entry as String];
}

List<String>? _strings(Input i, String key) => _list(i[key]);

List<AgentRecipient>? _recipients(Input i, String key) {
  final value = i[key];
  if (value == null) return null;
  final items = value is List<Object?> ? value : [value];
  return [
    for (final item in items)
      item is String
          ? AgentRecipient(item)
          : AgentRecipient.named((item as Input)['address'] as String,
              name: item['name'] as String?),
  ];
}

Input? _map(Input i, String key) => i[key] as Input?;

RuleListUpdate? _rules(Input? rules) => rules == null
    ? null
    : RuleListUpdate(
        allow: _list(rules['allow']), block: _list(rules['block']));

EmailMessage _message(Input i) => EmailMessage(
      from: _s(i, 'from')!,
      to: _strings(i, 'to')!,
      cc: _strings(i, 'cc'),
      bcc: _strings(i, 'bcc'),
      replyTo: _strings(i, 'replyTo'),
      subject: _s(i, 'subject'),
      html: _s(i, 'html'),
      text: _s(i, 'text'),
      headers: _headers(i['headers']),
      tag: _s(i, 'tag'),
      metadata: i['metadata'] == null
          ? null
          : Map<String, String>.from(i['metadata'] as Map),
      attachments: _attachments(i['attachments']),
      trackOpens: _b(i, 'trackOpens'),
      messageStream: _s(i, 'messageStream'),
    );

List<EmailHeader>? _headers(Object? value) {
  if (value == null) return null;
  if (value is Map) return EmailHeader.fromMap(Map<String, String>.from(value));
  return [
    for (final header in value as List<Object?>)
      EmailHeader(
          (header as Input)['name'] as String, header['value'] as String),
  ];
}

List<Attachment>? _attachments(Object? value) {
  if (value == null) return null;
  return [
    for (final item in value as List<Object?>)
      (item as Input)['content'] is String
          ? Attachment(
              filename: item['filename'] as String,
              contentBase64: item['content'] as String,
              contentType: item['contentType'] as String?,
              contentId: item['contentId'] as String?,
            )
          : Attachment.fromBytes(
              filename: item['filename'] as String,
              bytes: item['content'] as Uint8List,
              contentType: item['contentType'] as String?,
              contentId: item['contentId'] as String?,
            ),
  ];
}

typedef Operation = Future<Object?> Function(Prawnwire client, Input i);

/// Each neutral operation name mapped to the SDK method that runs it.
final Map<String, Operation> _operations = {
  'me': (c, i) => c.me(),
  'domains.list': (c, i) => c.domains.list(),
  'members.list': (c, i) => c.members.list(),
  'plans.list': (c, i) => c.plans.list(),
  'emails.send': (c, i) async {
    final m = _message(i);
    return c.emails.send(
      from: m.from,
      to: m.to,
      cc: m.cc,
      bcc: m.bcc,
      replyTo: m.replyTo,
      subject: m.subject,
      html: m.html,
      text: m.text,
      headers: m.headers,
      tag: m.tag,
      metadata: m.metadata,
      attachments: m.attachments,
      trackOpens: m.trackOpens,
      messageStream: m.messageStream,
    );
  },
  'emails.sendBatch': (c, i) => c.emails.sendBatch(
      [for (final m in i['messages'] as List<Object?>) _message(m as Input)]),
  'emails.list': (c, i) => c.emails.list(
        count: _n(i, 'count'),
        offset: _n(i, 'offset'),
        status: _s(i, 'status'),
        recipient: _s(i, 'recipient'),
        fromEmail: _s(i, 'fromEmail'),
        tag: _s(i, 'tag'),
        subject: _s(i, 'subject'),
        fromDate: i['fromDate'],
        toDate: i['toDate'],
        messageStream: _s(i, 'messageStream'),
      ),
  'emails.get': (c, i) => c.emails.get(_s(i, 'id')!),
  'suppressions.list': (c, i) => c.suppressions.list(
        reason: _s(i, 'reason'),
        origin: _s(i, 'origin'),
        fromDate: i['fromDate'],
        toDate: i['toDate'],
        emailAddress: _s(i, 'emailAddress'),
      ),
  'suppressions.create': (c, i) =>
      c.suppressions.create(_strings(i, 'addresses')!),
  'suppressions.delete': (c, i) =>
      c.suppressions.delete(_strings(i, 'addresses')!),
  'contacts.upsert': (c, i) => c.contacts.upsert(
        email: _s(i, 'email')!,
        name: i.containsKey('name') ? Opt<String?>(_s(i, 'name')) : null,
        fields: _map(i, 'fields'),
        tags: _strings(i, 'tags'),
        lists: _strings(i, 'lists'),
        consentStatement: _s(i, 'consentStatement'),
      ),
  'contacts.list': (c, i) => c.contacts.list(
        email: _s(i, 'email'),
        limit: _n(i, 'limit'),
        offset: _n(i, 'offset'),
        status: _s(i, 'status'),
        tag: _s(i, 'tag'),
      ),
  'contacts.recent': (c, i) =>
      c.contacts.recent(event: _s(i, 'event')!, limit: _n(i, 'limit')),
  'contacts.get': (c, i) => c.contacts.get(_s(i, 'contactId')!),
  'contacts.addTag': (c, i) =>
      c.contacts.addTag(email: _s(i, 'email')!, tag: _s(i, 'tag')!),
  'contacts.removeTag': (c, i) =>
      c.contacts.removeTag(email: _s(i, 'email')!, tag: _s(i, 'tag')!),
  'lists.list': (c, i) => c.lists.list(),
  'fields.list': (c, i) => c.fields.list(),
  'tags.list': (c, i) => c.tags.list(),
  'hooks.create': (c, i) =>
      c.hooks.create(event: _s(i, 'event')!, targetUrl: _s(i, 'targetUrl')!),
  'hooks.delete': (c, i) => c.hooks.delete(_s(i, 'hookId')!),
  'agentMailboxes.create': (c, i) {
    final key = _map(i, 'mailboxKey');
    return c.agentMailboxes.create(
      localPart: _s(i, 'localPart')!,
      domain: _s(i, 'domain')!,
      name: _s(i, 'name')!,
      kind: _s(i, 'kind')!,
      expiresIn: _n(i, 'expiresIn'),
      mailboxKey: key == null
          ? null
          : MailboxKeyOptions(
              access: key['access'] as String?,
              days: key['days'] as int?,
              name: key['name'] as String?),
    );
  },
  'agentMailboxes.list': (c, i) =>
      c.agentMailboxes.list(limit: _n(i, 'limit'), cursor: _s(i, 'cursor')),
  'agentMailboxes.get': (c, i) => c.agentMailboxes.get(_s(i, 'address')!),
  'agentMailboxes.update': (c, i) {
    final changes = _map(i, 'changes')!;
    return c.agentMailboxes.update(
      _s(i, 'address')!,
      name: changes['name'] as String?,
      expiresIn: changes['expiresIn'] as int?,
    );
  },
  'agentMailboxes.delete': (c, i) => c.agentMailboxes.delete(_s(i, 'address')!),
  'agentMailboxes.createKey': (c, i) {
    final options = _map(i, 'options') ?? {};
    return c.agentMailboxes.createKey(
      _s(i, 'address')!,
      access: options['access'] as String?,
      days: options['days'] as int?,
      name: options['name'] as String?,
    );
  },
  'agentMailboxes.getPolicy': (c, i) =>
      c.agentMailboxes.getPolicy(_s(i, 'address')!),
  'agentMailboxes.updatePolicy': (c, i) {
    final changes = _map(i, 'changes')!;
    return c.agentMailboxes.updatePolicy(
      _s(i, 'address')!,
      sendDailyCap: changes['sendDailyCap'] as int?,
      threadReplyCap: changes['threadReplyCap'] as int?,
      replyToAutomated: changes['replyToAutomated'] as bool?,
      paused: changes['paused'] as bool?,
    );
  },
  'agentMailboxes.replaceRules': (c, i) {
    final rules = _map(i, 'rules')!;
    return c.agentMailboxes.replaceRules(
      _s(i, 'address')!,
      inbound: _rules(rules['inbound'] as Input?),
      outbound: _rules(rules['outbound'] as Input?),
    );
  },
  'agentMailboxes.messages.list': (c, i) => c.agentMailboxes.messages.list(
        _s(i, 'address')!,
        since: i['since'],
        to: _s(i, 'to'),
        from: _s(i, 'from'),
        subject: _s(i, 'subject'),
        limit: _n(i, 'limit'),
        cursor: _s(i, 'cursor'),
      ),
  'agentMailboxes.messages.get': (c, i) =>
      c.agentMailboxes.messages.get(_s(i, 'address')!, _s(i, 'id')!),
  'agentMailboxes.messages.send': (c, i) => c.agentMailboxes.messages.send(
        _s(i, 'address')!,
        to: _recipients(i, 'to'),
        cc: _recipients(i, 'cc'),
        bcc: _recipients(i, 'bcc'),
        subject: _s(i, 'subject'),
        text: _s(i, 'text'),
        html: _s(i, 'html'),
        replyToMessageId: _s(i, 'replyToMessageId'),
      ),
  'agentMailboxes.messages.downloadAttachment': (c, i) =>
      c.agentMailboxes.messages.downloadAttachment(
          _s(i, 'address')!, _s(i, 'id')!, _s(i, 'attachmentId')!),
  'agentMailboxes.messages.move': (c, i) => c.agentMailboxes.messages
      .move(_s(i, 'address')!, _s(i, 'id')!, _s(i, 'folder')!),
  'agentMailboxes.messages.setLabels': (c, i) {
    final changes = _map(i, 'changes')!;
    return c.agentMailboxes.messages.setLabels(
      _s(i, 'address')!,
      _s(i, 'id')!,
      add: _list(changes['add']),
      remove: _list(changes['remove']),
    );
  },
  'agentMailboxes.threads.list': (c, i) => c.agentMailboxes.threads
      .list(_s(i, 'address')!, limit: _n(i, 'limit'), cursor: _s(i, 'cursor')),
  'agentMailboxes.threads.get': (c, i) =>
      c.agentMailboxes.threads.get(_s(i, 'address')!, _s(i, 'threadId')!),
  'agentWebhooks.create': (c, i) => c.agentWebhooks.create(
        url: _s(i, 'url')!,
        events: _strings(i, 'events')!,
        description: _s(i, 'description'),
      ),
  'agentWebhooks.list': (c, i) => c.agentWebhooks.list(),
  'agentWebhooks.get': (c, i) => c.agentWebhooks.get(_s(i, 'id')!),
  'agentWebhooks.delete': (c, i) => c.agentWebhooks.delete(_s(i, 'id')!),
  'agentWebhooks.deliveries': (c, i) => c.agentWebhooks
      .deliveries(_s(i, 'id')!, limit: _n(i, 'limit'), offset: _n(i, 'offset')),
  'agentWebhooks.test': (c, i) => c.agentWebhooks.test(_s(i, 'id')!),
  'agentWebhooks.resend': (c, i) =>
      c.agentWebhooks.resend(_s(i, 'id')!, _s(i, 'deliveryId')!),
};

/// An SDK result as neutral JSON: camelCase keys, metadata and contact fields untouched.
Object? neutral(Object? value) {
  if (value == null) return null;
  if (value is AttachmentDownload) {
    return {
      'contentBase64': base64Encode(value.content),
      'contentType': value.contentType,
      'filename': value.filename,
    };
  }
  if (value is List) return [for (final entry in value) neutral(entry)];
  return (value as dynamic).toJson();
}

Prawnwire _client(Map<String, Object?> testCase, String baseUrl) {
  final config = (testCase['client'] as Map<String, Object?>?) ?? {};
  final key = config.containsKey('apiKey')
      ? config['apiKey'] as String?
      : _constants['apiKey'] as String;
  final env =
      ((config['env'] as Map<String, Object?>?) ?? {}).cast<String, String>();
  final timeoutMs = config['timeoutMs'] as int?;
  return Prawnwire(
    apiKey: key,
    baseUrl: ((config['baseUrl'] as String?) ?? '{MOCK_BASE}')
        .replaceAll('{MOCK_BASE}', baseUrl),
    timeout:
        timeoutMs == null ? defaultTimeout : Duration(milliseconds: timeoutMs),
    environment: env,
  );
}

void main() {
  late MockServer mock;
  final executed = <String>{};

  setUpAll(() async => mock = await MockServer.start());
  tearDownAll(() => mock.close());

  for (final testCase in _cases) {
    final id = testCase['id'] as String;
    test(id, () async {
      final description = testCase['description'];
      mock.arm(testCase['request'] as Map<String, Object?>?,
          testCase['response'] as Map<String, Object?>?);
      Object? result;
      PrawnwireException? error;
      try {
        final client = _client(testCase, mock.baseUrl);
        try {
          final operation = testCase['operation'] as String;
          if (operation != 'client.construct') {
            final run = _operations[operation];
            if (run == null) {
              fail('$description: no SDK method is mapped to $operation');
            }
            result =
                neutral(await run(client, toDart(testCase['input']) as Input));
          }
        } finally {
          client.close();
        }
      } on PrawnwireException catch (caught) {
        error = caught;
      }
      final seen = mock.finish();

      expect(seen.mismatches, isEmpty, reason: description as String);
      final expectation = testCase['expect'] as Map<String, Object?>;
      final defaultCount = testCase['operation'] == 'client.construct' ? 0 : 1;
      expect(seen.count, expectation['requestCount'] ?? defaultCount,
          reason: 'requests: $description');

      if (expectation.containsKey('error')) {
        final wanted = expectation['error'] as Map<String, Object?>;
        expect(error, isNotNull,
            reason: '$description: expected an error, got $result');
        expect(error!.status, wanted['status'], reason: description);
        expect(sameValue(error.code, wanted['code']), isTrue,
            reason: 'code ${error.code} != ${wanted['code']}');
        final message =
            _ownMessages[wanted['message']] ?? wanted['message'] as String;
        if (wanted['messageExact'] == false) {
          expect(error.message, startsWith(message));
        } else {
          expect(error.message, message);
        }
        expect(error.retryAfter, wanted['retryAfter']);
      } else {
        expect(error, isNull, reason: '$description: unexpected $error');
        expect(sameValue(result, expectation['result']), isTrue,
            reason:
                '$description: ${jsonEncode(result)} != ${jsonEncode(expectation['result'])}');
        for (final key in (expectation['absentKeys'] as List<Object?>? ?? [])) {
          expect((result! as Map).containsKey(key), isFalse,
              reason: 'key $key must be absent');
        }
      }
      executed.add(id);
    });
  }

  test('every case ran', () {
    final ids = [for (final c in _cases) c['id'] as String];
    expect(ids.toSet().length, ids.length, reason: 'case ids are unique');
    expect(executed.length, ids.length,
        reason: 'ran ${executed.length} of ${ids.length} cases');
    expect(executed, ids.toSet());
    final operations = {for (final c in _cases) c['operation'] as String}
      ..remove('client.construct');
    expect(operations.difference(_operations.keys.toSet()), isEmpty);
  });
}
