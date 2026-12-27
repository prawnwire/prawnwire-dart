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

TemplateMessage _templateMessage(Input i) => TemplateMessage(
      from: _s(i, 'from')!,
      to: _strings(i, 'to')!,
      templateModel: i['templateModel'] as Map<String, Object?>,
      templateId: _n(i, 'templateId'),
      templateAlias: _s(i, 'templateAlias'),
      cc: _strings(i, 'cc'),
      bcc: _strings(i, 'bcc'),
      replyTo: _strings(i, 'replyTo'),
      headers: _headers(i['headers']),
      tag: _s(i, 'tag'),
      metadata: i['metadata'] == null
          ? null
          : Map<String, String>.from(i['metadata'] as Map),
      attachments: _attachments(i['attachments']),
      messageStream: _s(i, 'messageStream'),
      inlineCss: _b(i, 'inlineCss'),
      addToContacts: _b(i, 'addToContacts'),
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
        email: _s(i, 'email'),
        userId: _s(i, 'userId'),
        name: i.containsKey('name') ? Opt<String?>(_s(i, 'name')) : null,
        language:
            i.containsKey('language') ? Opt<String?>(_s(i, 'language')) : null,
        subscribed: _b(i, 'subscribed'),
        fields: _map(i, 'fields'),
        tags: _strings(i, 'tags'),
        lists: _strings(i, 'lists'),
        consentStatement: _s(i, 'consentStatement'),
      ),
  'contacts.list': (c, i) => c.contacts.list(
        email: _s(i, 'email'),
        userId: _s(i, 'userId'),
        limit: _n(i, 'limit'),
        offset: _n(i, 'offset'),
        status: _s(i, 'status'),
        tag: _s(i, 'tag'),
      ),
  'contacts.recent': (c, i) =>
      c.contacts.recent(event: _s(i, 'event')!, limit: _n(i, 'limit')),
  'contacts.get': (c, i) => c.contacts.get(_s(i, 'contactId')!),
  'contacts.addTag': (c, i) => c.contacts.addTag(
      email: _s(i, 'email'), userId: _s(i, 'userId'), tag: _s(i, 'tag')!),
  'contacts.removeTag': (c, i) => c.contacts.removeTag(
      email: _s(i, 'email'), userId: _s(i, 'userId'), tag: _s(i, 'tag')!),
  'emails.sendWithTemplate': (c, i) =>
      c.emails.sendWithTemplate(_templateMessage(i)),
  'emails.sendBatchWithTemplates': (c, i) => c.emails.sendBatchWithTemplates([
        for (final message in i['messages'] as List<Object?>)
          _templateMessage(message as Input),
      ]),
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
  'templates.list': (c, i) => c.templates.list(
      count: i['count'] as int?,
      offset: i['offset'] as int?,
      templateType: i['templateType'] as String?),
  'templates.create': (c, i) => c.templates.create(
      name: i['name'] as String?,
      alias:
          i.containsKey('alias') ? Opt<String?>(i['alias'] as String?) : null,
      subject: i['subject'] as String?,
      htmlBody: i['htmlBody'] as String?,
      textBody: i['textBody'] as String?),
  'templates.validate': (c, i) => c.templates.validate(
      subject: i['subject'] as String?,
      htmlBody: i['htmlBody'] as String?,
      textBody: i['textBody'] as String?,
      testRenderModel: i['testRenderModel'] as Map<String, Object?>?),
  'templates.stats': (c, i) =>
      c.templates.stats(i['templateIdOrAlias'] as String),
  'templates.get': (c, i) => c.templates.get(i['templateIdOrAlias'] as String),
  'templates.edit': (c, i) => c.templates.edit(i['templateIdOrAlias'] as String,
      name: i['name'] as String?,
      alias:
          i.containsKey('alias') ? Opt<String?>(i['alias'] as String?) : null,
      subject: i['subject'] as String?,
      htmlBody: i['htmlBody'] as String?,
      textBody: i['textBody'] as String?),
  'templates.delete': (c, i) =>
      c.templates.delete(i['templateIdOrAlias'] as String),
  'suppressions.settings': (c, i) =>
      c.suppressions.settings(i['stream'] as String),
  'suppressions.updateSettings': (c, i) => c.suppressions.updateSettings(
      i['stream'] as String,
      hardBounceExpiryDays: i['hardBounceExpiryDays'] as int),
  'contacts.batch': (c, i) => c.contacts
      .batch((i['contacts'] as List<Object?>).cast<Map<String, Object?>>()),
  'contacts.delete': (c, i) => c.contacts
      .delete(email: i['email'] as String?, userId: i['userId'] as String?),
  'contacts.suppression': (c, i) => c.contacts.suppression(
      email: i['email'] as String?, userId: i['userId'] as String?),
  'contacts.suppressionRemove': (c, i) => c.contacts.suppressionRemove(
      email: i['email'] as String?, userId: i['userId'] as String?),
  'events.send': (c, i) => c.events.send(
      idempotencyKey: i['idempotencyKey'] as String?,
      name: i['name'] as String,
      email: i['email'] as String?,
      userId: i['userId'] as String?,
      properties: i['properties'] as Map<String, Object?>?,
      fields: i['fields'] as Map<String, Object?>?,
      lists: i['lists'] as Map<String, Object?>?,
      consentStatement: i['consentStatement'] as String?,
      occurredAt: i['occurredAt'] as String?),
  'events.batch': (c, i) => c.events
      .batch((i['events'] as List<Object?>).cast<Map<String, Object?>>()),
  'events.names': (c, i) => c.events.names(),
  'events.declare': (c, i) => c.events.declare(
      name: i['name'] as String,
      properties: i['properties'] as Map<String, Object?>?),
  'lists.create': (c, i) => c.lists.create(
      name: i['name'] as String,
      doubleOptIn: i['doubleOptIn'] as bool?,
      newsletterDomainId: i['newsletterDomainId'] as String?,
      fromLabel: i['fromLabel'] as String?,
      fromName: i['fromName'] as String?,
      replyTo: i['replyTo'] as String?,
      autoBcc: i['autoBcc'] as String?),
  'fields.create': (c, i) => c.fields.create(
      key: i['key'] as String,
      label: i['label'] as String,
      type: i['type'] as String),
  'fields.delete': (c, i) => c.fields.delete(i['key'] as String),
  'sendingAddresses.list': (c, i) => c.sendingAddresses.list(),
  'campaigns.list': (c, i) =>
      c.campaigns.list(limit: i['limit'] as int?, offset: i['offset'] as int?),
  'campaigns.create': (c, i) => c.campaigns.create(
      listId: i['listId'] as String,
      segmentId: i['segmentId'] as String?,
      templateId: i['templateId'] as String?,
      subject: i['subject'] as String,
      fromLabel: i['fromLabel'] as String,
      fromName: i['fromName'] as String,
      replyTo: i['replyTo'] as String?,
      linkTracking: i['linkTracking'] as bool?,
      openTracking: i['openTracking'] as bool?,
      sendTiming: i['sendTiming'] as String?,
      sendLocalMinute: i['sendLocalMinute'] as int?,
      blocks: i['blocks'] as Map<String, Object?>?,
      markup: i['markup'] as String?,
      html: i['html'] as String?,
      text: i['text'] as String?),
  'campaigns.get': (c, i) => c.campaigns.get(i['campaignId'] as String),
  'campaigns.update': (c, i) => c.campaigns.update(i['campaignId'] as String,
      revision: i['revision'] as int,
      listId: i['listId'] as String?,
      segmentId: i['segmentId'] as String?,
      templateId: i['templateId'] as String?,
      subject: i['subject'] as String?,
      fromLabel: i['fromLabel'] as String?,
      fromName: i['fromName'] as String?,
      replyTo: i['replyTo'] as String?,
      linkTracking: i['linkTracking'] as bool?,
      openTracking: i['openTracking'] as bool?,
      sendTiming: i['sendTiming'] as String?,
      sendLocalMinute: i['sendLocalMinute'] as int?,
      blocks: i['blocks'] as Map<String, Object?>?,
      markup: i['markup'] as String?,
      html: i['html'] as String?,
      text: i['text'] as String?),
  'campaigns.duplicate': (c, i) =>
      c.campaigns.duplicate(i['campaignId'] as String),
  'campaigns.submit': (c, i) => c.campaigns
      .submit(i['campaignId'] as String, sendAt: i['sendAt'] as String?),
  'campaigns.schedule': (c, i) => c.campaigns
      .schedule(i['campaignId'] as String, sendAt: i['sendAt'] as String),
  'campaigns.pause': (c, i) => c.campaigns.pause(i['campaignId'] as String),
  'campaigns.resume': (c, i) => c.campaigns.resume(i['campaignId'] as String),
  'campaigns.cancel': (c, i) => c.campaigns.cancel(i['campaignId'] as String),
  'campaigns.report': (c, i) => c.campaigns.report(i['campaignId'] as String),
  'flows.list': (c, i) => c.flows.list(listId: i['listId'] as String?),
  'flows.create': (c, i) => c.flows.create(
      listId: i['listId'] as String,
      name: i['name'] as String,
      trigger: i['trigger'] as Map<String, Object?>,
      reentry: i['reentry'] as bool?,
      reentryDays: i['reentryDays'] as int?,
      segmentId: i['segmentId'] as String?,
      audience: i['audience'] as String?,
      steps: i['steps'] as List<Object?>),
  'flows.get': (c, i) => c.flows.get(i['flowId'] as String),
  'flows.update': (c, i) => c.flows.update(i['flowId'] as String,
      revision: i['revision'] as int,
      name: i['name'] as String?,
      trigger: i['trigger'] as Map<String, Object?>?,
      reentry: i['reentry'] as bool?,
      reentryDays: i['reentryDays'] as int?,
      segmentId: i['segmentId'] as String?,
      audience: i['audience'] as String?,
      steps: i['steps'] as List<Object?>?),
  'flows.duplicate': (c, i) => c.flows.duplicate(i['flowId'] as String),
  'flows.turnOn': (c, i) => c.flows.turnOn(i['flowId'] as String),
  'flows.turnOff': (c, i) => c.flows.turnOff(i['flowId'] as String),
  'flows.pause': (c, i) => c.flows.pause(i['flowId'] as String),
  'flows.resume': (c, i) => c.flows.resume(i['flowId'] as String),
  'flows.stop': (c, i) => c.flows.stop(i['flowId'] as String),
  'flows.backfill': (c, i) => c.flows.backfill(i['flowId'] as String,
      scope: i['scope'] as Map<String, Object?>, dryRun: i['dryRun'] as bool?),
  'flows.report': (c, i) => c.flows.report(i['flowId'] as String),
  'lists.get': (c, i) => c.lists.get(i['listId'] as String),
  'lists.update': (c, i) => c.lists.update(i['listId'] as String,
      name: i['name'] as String?,
      doubleOptIn: i['doubleOptIn'] as bool?,
      newsletterDomainId: i['newsletterDomainId'] as String?,
      fromLabel: i['fromLabel'] as String?,
      fromName: i['fromName'] as String?,
      replyTo: i['replyTo'] as String?,
      autoBcc: i['autoBcc'] as String?),
  'lists.delete': (c, i) => c.lists.delete(i['listId'] as String),
  'segments.list': (c, i) => c.segments.list(listId: i['listId'] as String?),
  'segments.create': (c, i) => c.segments.create(
      listId: i['listId'] as String,
      name: i['name'] as String,
      criteria: i['criteria'] as Map<String, Object?>),
  'segments.count': (c, i) => c.segments.count(
      listId: i['listId'] as String,
      criteria: i['criteria'] as Map<String, Object?>),
  'segments.update': (c, i) => c.segments.update(i['segmentId'] as String,
      name: i['name'] as String?,
      criteria: i['criteria'] as Map<String, Object?>?),
  'segments.delete': (c, i) => c.segments.delete(i['segmentId'] as String),
  'forms.list': (c, i) => c.forms.list(),
  'forms.create': (c, i) => c.forms.create(
      listId: i['listId'] as String,
      formSlug: i['formSlug'] as String,
      fields: i['fields'] as List<Object?>?,
      allowedOrigins: i['allowedOrigins'] as List<Object?>?,
      confirmationSubject: i['confirmationSubject'] as String,
      title: i['title'] as String?,
      extraListIds: i['extraListIds'] as List<Object?>?),
  'forms.update': (c, i) => c.forms.update(i['formId'] as String,
      fields: i['fields'] as List<Object?>?,
      allowedOrigins: i['allowedOrigins'] as List<Object?>?,
      confirmationSubject: i['confirmationSubject'] as String?,
      title: i['title'] as String?,
      extraListIds: i['extraListIds'] as List<Object?>?),
  'forms.delete': (c, i) => c.forms.delete(i['formId'] as String),
  'goals.list': (c, i) => c.goals.list(),
  'goals.create': (c, i) => c.goals.create(
      name: i['name'] as String,
      segmentId: i['segmentId'] as String?,
      rule: i['rule'] as Map<String, Object?>,
      windowDays: i['windowDays'] as int),
  'goals.update': (c, i) => c.goals.update(i['goalId'] as String,
      name: i['name'] as String?,
      segmentId: i['segmentId'] as String?,
      rule: i['rule'] as Map<String, Object?>?,
      windowDays: i['windowDays'] as int?),
  'goals.delete': (c, i) => c.goals.delete(i['goalId'] as String),
  'folders.list': (c, i) => c.folders.list(kind: i['kind'] as String?),
  'folders.create': (c, i) =>
      c.folders.create(kind: i['kind'] as String, name: i['name'] as String),
  'folders.rename': (c, i) =>
      c.folders.rename(i['folderId'] as String, name: i['name'] as String),
  'folders.delete': (c, i) => c.folders.delete(i['folderId'] as String),
  'folders.move': (c, i) => c.folders.move(
      kind: i['kind'] as String,
      itemId: i['itemId'] as String,
      folderId: i['folderId'] as String),
  'campaigns.attachGoal': (c, i) => c.campaigns
      .attachGoal(i['campaignId'] as String, goalId: i['goalId'] as String),
  'newsletters.render': (c, i) => c.newsletters.render(
      campaignId: i['campaignId'] as String?,
      templateId: i['templateId'] as String?,
      blocks: i['blocks'] as Map<String, Object?>?,
      markup: i['markup'] as String?,
      html: i['html'] as String?,
      subject: i['subject'] as String?,
      listId: i['listId'] as String?,
      contact: i['contact'] as Map<String, Object?>?,
      sample: i['sample'] as Map<String, Object?>?),
  'newsletters.check': (c, i) => c.newsletters.check(
      campaignId: i['campaignId'] as String?,
      templateId: i['templateId'] as String?,
      blocks: i['blocks'] as Map<String, Object?>?,
      markup: i['markup'] as String?,
      html: i['html'] as String?,
      subject: i['subject'] as String?,
      listId: i['listId'] as String?,
      kind: i['kind'] as String?),
  'newsletters.test': (c, i) => c.newsletters.test(
      campaignId: i['campaignId'] as String,
      recipients: i['recipients'] as List<Object?>),
  'themes.list': (c, i) => c.themes.list(),
  'themes.create': (c, i) => c.themes.create(
      name: i['name'] as String, style: i['style'] as Map<String, Object?>),
  'themes.update': (c, i) => c.themes.update(i['themeId'] as String,
      name: i['name'] as String?, style: i['style'] as Map<String, Object?>?),
  'themes.delete': (c, i) => c.themes.delete(i['themeId'] as String),
  'themes.setDefault': (c, i) => c.themes.setDefault(i['themeId'] as String),
  'components.list': (c, i) =>
      c.components.list(folderId: i['folderId'] as String?),
  'components.create': (c, i) => c.components
      .create(name: i['name'] as String, blocks: i['blocks'] as List<Object?>),
  'components.get': (c, i) => c.components.get(i['componentId'] as String),
  'components.update': (c, i) => c.components.update(i['componentId'] as String,
      name: i['name'] as String?,
      blocks: i['blocks'] as List<Object?>?,
      confirm: i['confirm'] as bool?,
      revision: i['revision'] as int),
  'components.delete': (c, i) =>
      c.components.delete(i['componentId'] as String),
  'footers.list': (c, i) => c.footers.list(),
  'footers.create': (c, i) => c.footers.create(
      name: i['name'] as String,
      placement: i['placement'] as String?,
      listBlocks: i['listBlocks'] as List<Object?>,
      allBlocks: i['allBlocks'] as List<Object?>),
  'footers.update': (c, i) => c.footers.update(i['footerId'] as String,
      name: i['name'] as String?,
      placement: i['placement'] as String?,
      listBlocks: i['listBlocks'] as List<Object?>?,
      allBlocks: i['allBlocks'] as List<Object?>?,
      revision: i['revision'] as int),
  'footers.delete': (c, i) => c.footers.delete(i['footerId'] as String),
  'footers.setDefault': (c, i) => c.footers.setDefault(i['footerId'] as String),
  'lists.setFooter': (c, i) => c.lists
      .setFooter(i['listId'] as String, footerId: i['footerId'] as String),
  'assets.list': (c, i) =>
      c.assets.list(limit: i['limit'] as int?, offset: i['offset'] as int?),
  'assets.upload': (c, i) => c.assets.upload(
      name: i['name'] as String,
      alt: i['alt'] as String,
      data: i['data'] as String),
  'assets.update': (c, i) => c.assets.update(i['assetId'] as String,
      name: i['name'] as String?, alt: i['alt'] as String?),
  'assets.delete': (c, i) => c.assets.delete(i['assetId'] as String),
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
  if (value is Map) return value;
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
