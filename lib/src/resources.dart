import 'convert.dart';
import 'inputs.dart';
import 'json.dart';
import 'models.dart';
import 'opt.dart';
import 'results.dart';
import 'transport.dart';

List<T> _data<T>(Object? json, T Function(Json item) read) =>
    readList((json as Json)['data'], (e) => read(e as Json));

List<T> _listAt<T>(Object? json, String key, T Function(Json item) read) =>
    readList((json as Json)[key], (e) => read(e as Json));

String _mailbox(String address) =>
    '/agent-mailboxes/${encodeComponent(address)}';

String _message(String address, String id) =>
    '${_mailbox(address)}/messages/${encodeComponent(id)}';

/// Sending email and reading what was sent.
class EmailsResource {
  /// Creates the resource. Use [Prawnwire.emails].
  EmailsResource(this._t);

  final Transport _t;

  /// Sends one message. Completes when the API has accepted it for delivery.
  ///
  /// Throws a [PrawnwireException] when the API refuses it (HTTP 422, [PrawnwireException.code] is
  /// the email error code such as `400` or `406`), the key is invalid or lacks the `email:send`
  /// scope, or the request fails. A send is never retried for you: a retry after a timeout can
  /// send the mail twice.
  Future<SendResult> send({
    required String from,
    required List<String> to,
    List<String>? cc,
    List<String>? bcc,
    List<String>? replyTo,
    String? subject,
    String? html,
    String? text,
    List<EmailHeader>? headers,
    String? tag,
    Map<String, String>? metadata,
    List<Attachment>? attachments,
    bool? trackOpens,
    String? messageStream,
  }) =>
      _t.send(
        'POST',
        '/email',
        body: EmailMessage(
          from: from,
          to: to,
          cc: cc,
          bcc: bcc,
          replyTo: replyTo,
          subject: subject,
          html: html,
          text: text,
          headers: headers,
          tag: tag,
          metadata: metadata,
          attachments: attachments,
          trackOpens: trackOpens,
          messageStream: messageStream,
        ).toJson(),
        parse: (json) => SendResult.fromJson(json as Json),
      );

  /// Sends one message with a template. Give [TemplateMessage.templateId] or
  /// [TemplateMessage.templateAlias] and the values it writes in [TemplateMessage.templateModel].
  ///
  /// A value the template writes outside any section is required: a model without it is refused with
  /// code `1120`. Needs the `email:send` scope.
  Future<SendResult> sendWithTemplate(TemplateMessage message) => _t.send(
        'POST',
        '/email/withTemplate',
        body: message.toJson(),
        parse: (json) => SendResult.fromJson(json as Json),
      );

  /// Sends up to 500 template messages in one request: one result per message, in order, like
  /// [sendBatch].
  Future<List<BatchResult>> sendBatchWithTemplates(
          List<TemplateMessage> messages) =>
      _t.send(
        'POST',
        '/email/batchWithTemplates',
        body: {
          'Messages': [for (final message in messages) message.toJson()]
        },
        parse: (json) => readList(json, (e) => BatchResult.fromJson(e as Json)),
      );

  /// Sends up to 500 messages in one request: one result per message, in order.
  ///
  /// A message the API refuses is a [BatchResult] with `ok` false, not an exception. It throws only
  /// when the whole request fails.
  Future<List<BatchResult>> sendBatch(List<EmailMessage> messages) => _t.send(
        'POST',
        '/email/batch',
        body: [for (final message in messages) message.toJson()],
        parse: (json) => readList(json, (e) => BatchResult.fromJson(e as Json)),
      );

  /// Lists sent and queued messages, newest first.
  ///
  /// [fromDate] and [toDate] take a [DateTime] (sent as UTC) or a string such as `2026-12-01`.
  Future<EmailPage> list({
    int? count,
    int? offset,
    String? status,
    String? recipient,
    String? fromEmail,
    String? tag,
    String? subject,
    Object? fromDate,
    Object? toDate,
    String? messageStream,
  }) =>
      _t.send(
        'GET',
        '/messages/outbound',
        query: {
          'count': count,
          'offset': offset,
          'status': status,
          'recipient': recipient,
          'fromemail': fromEmail,
          'tag': tag,
          'subject': subject,
          'fromdate': fromDate == null ? null : formatDate(fromDate),
          'todate': toDate == null ? null : formatDate(toDate),
          'messagestream': messageStream,
        },
        parse: (json) => EmailPage.fromJson(json as Json),
      );

  /// Gets one message with its bodies and delivery events.
  ///
  /// A message that does not exist is HTTP 422 with code `701`, not a 404.
  Future<EmailDetails> get(String id) => _t.send(
        'GET',
        '/messages/outbound/${encodeComponent(id)}/details',
        parse: (json) => EmailDetails.fromJson(json as Json),
      );
}

/// The addresses the organization will not send to.
class SuppressionsResource {
  /// Creates the resource. Use [Prawnwire.suppressions].
  SuppressionsResource(this._t);

  final Transport _t;

  static const _path = '/message-streams/outbound/suppressions';

  /// Lists suppressions, optionally filtered.
  ///
  /// [fromDate] and [toDate] take a [DateTime] (sent as UTC) or a string such as `2026-11-01`.
  Future<List<Suppression>> list({
    String? reason,
    String? origin,
    Object? fromDate,
    Object? toDate,
    String? emailAddress,
  }) =>
      _t.send(
        'GET',
        '$_path/dump',
        query: {
          'SuppressionReason': reason,
          'Origin': origin,
          'fromdate': fromDate == null ? null : formatDate(fromDate),
          'todate': toDate == null ? null : formatDate(toDate),
          'EmailAddress': emailAddress,
        },
        parse: (json) => _listAt(json, 'Suppressions', Suppression.fromJson),
      );

  /// Suppresses [addresses]. The answer has one result per address.
  Future<List<SuppressionResult>> create(List<String> addresses) => _t.send(
        'POST',
        _path,
        body: _addresses(addresses),
        parse: (json) =>
            _listAt(json, 'Suppressions', SuppressionResult.fromJson),
      );

  /// Reactivates [addresses]. The answer has one result per address.
  Future<List<SuppressionResult>> delete(List<String> addresses) => _t.send(
        'POST',
        '$_path/delete',
        body: _addresses(addresses),
        parse: (json) =>
            _listAt(json, 'Suppressions', SuppressionResult.fromJson),
      );

  static Json _addresses(List<String> addresses) => {
        'Suppressions': [
          for (final address in addresses) {'EmailAddress': address}
        ],
      };

  /// How long hard bounces stay suppressed.
  Future<Map<String, Object?>> settings(String stream) => _t.send(
        'GET',
        '/message-streams/${encodeComponent(stream)}/suppressions/settings',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Lift hard bounces after a number of days, or keep them.
  Future<Map<String, Object?>> updateSettings(String stream,
          {required int hardBounceExpiryDays}) =>
      _t.send(
        'PUT',
        '/message-streams/${encodeComponent(stream)}/suppressions/settings',
        body: bodyOf({'HardBounceExpiryDays': hardBounceExpiryDays}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Newsletter contacts.
class ContactsResource {
  /// Creates the resource. Use [Prawnwire.contacts].
  ContactsResource(this._t);

  final Transport _t;

  /// Creates a contact, or updates the one with this [email] or [userId] (your own id for it).
  ///
  /// A new contact needs an [email] and a [consentStatement]. [name] and [language] tell three things
  /// apart: leave it out to keep it as it is, `Opt('Grace')` to set it, `Opt(null)` to clear it.
  /// `subscribed: false` keeps a new contact out of the audience, or unsubscribes an existing one. A
  /// value of [fields] may be a string, a number or `null` (which clears the field).
  Future<ContactUpsertResult> upsert({
    String? email,
    String? userId,
    Opt<String?>? name,
    Opt<String?>? language,
    bool? subscribed,
    Map<String, Object?>? fields,
    List<String>? tags,
    List<String>? lists,
    String? consentStatement,
  }) =>
      _t.send(
        'POST',
        '/contacts',
        body: {
          if (email != null) 'email': email,
          if (userId != null) 'user_id': userId,
          if (name != null) 'name': name.value,
          if (language != null) 'language': language.value,
          if (subscribed != null) 'subscribed': subscribed,
          if (fields != null) 'fields': fields,
          if (tags != null) 'tags': tags,
          if (lists != null) 'lists': lists,
          if (consentStatement != null) 'consent_statement': consentStatement,
        },
        parse: (json) => ContactUpsertResult.fromJson(json as Json),
      );

  /// Lists contacts, or looks one up by [email] or [userId].
  Future<ContactPage> list(
          {String? email,
          String? userId,
          int? limit,
          int? offset,
          String? status,
          String? tag}) =>
      _t.send(
        'GET',
        '/contacts',
        query: {
          'email': email,
          'user_id': userId,
          'limit': limit,
          'offset': offset,
          'status': status,
          'tag': tag
        },
        parse: (json) => ContactPage.fromJson(json as Json),
      );

  /// Lists the contacts that most recently had [event]: `subscribed` or `unsubscribed`.
  Future<List<Contact>> recent({required String event, int? limit}) => _t.send(
        'GET',
        '/contacts/recent',
        query: {'event': event, 'limit': limit},
        parse: (json) => _data(json, Contact.fromJson),
      );

  /// Gets one contact by id.
  Future<Contact> get(String contactId) => _t.send(
        'GET',
        '/contacts/${encodeComponent(contactId)}',
        parse: (json) => Contact.fromJson((json as Json)['data'] as Json),
      );

  /// Adds [tag] to the contact with this [email] or [userId].
  Future<Contact> addTag(
          {String? email, String? userId, required String tag}) =>
      _t.send(
        'POST',
        '/contacts/tags',
        body: {
          if (email != null) 'email': email,
          if (userId != null) 'user_id': userId,
          'tag': tag
        },
        parse: (json) => Contact.fromJson((json as Json)['data'] as Json),
      );

  /// Removes [tag] from the contact with this [email] or [userId].
  Future<Contact> removeTag(
          {String? email, String? userId, required String tag}) =>
      _t.send(
        'POST',
        '/contacts/tags/remove',
        body: {
          if (email != null) 'email': email,
          if (userId != null) 'user_id': userId,
          'tag': tag
        },
        parse: (json) => Contact.fromJson((json as Json)['data'] as Json),
      );

  /// Create or update up to 1,000 contacts.
  Future<List<Object?>> batch(List<Map<String, Object?>> contacts) => _t.send(
        'POST',
        '/contacts/batch',
        body: {'contacts': wireKeys(contacts)},
        parse: (json) => parseGeneric(json) as List<Object?>,
      );

  /// Delete a contact.
  Future<Map<String, Object?>> delete({String? email, String? userId}) =>
      _t.send(
        'POST',
        '/contacts/delete',
        body: bodyOf({'email': email, 'user_id': userId}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Whether a contact is kept from newsletter mail, and why.
  Future<Map<String, Object?>> suppression({String? email, String? userId}) =>
      _t.send(
        'GET',
        '/contacts/suppression',
        query: {'email': email, 'user_id': userId},
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Subscribe a bounced contact again.
  Future<Map<String, Object?>> suppressionRemove(
          {String? email, String? userId}) =>
      _t.send(
        'POST',
        '/contacts/suppression/remove',
        body: bodyOf({'email': email, 'user_id': userId}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Mailing lists.
class ListsResource {
  /// Creates the resource. Use [Prawnwire.lists].
  ListsResource(this._t);

  final Transport _t;

  /// Lists the mailing lists.
  Future<List<MailingList>> list() => _t.send(
        'GET',
        '/lists',
        parse: (json) => _data(json, MailingList.fromJson),
      );

  /// Create a list.
  Future<Map<String, Object?>> create(
          {required String name,
          bool? doubleOptIn,
          String? newsletterDomainId,
          String? fromLabel,
          String? fromName,
          String? replyTo,
          String? autoBcc}) =>
      _t.send(
        'POST',
        '/lists',
        body: bodyOf({
          'name': name,
          'double_opt_in': doubleOptIn,
          'newsletter_domain_id': newsletterDomainId,
          'from_label': fromLabel,
          'from_name': fromName,
          'reply_to': replyTo,
          'auto_bcc': autoBcc
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// A list with its settings.
  Future<Map<String, Object?>> get(String listId) => _t.send(
        'GET',
        '/lists/${encodeComponent(listId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Change a list.
  Future<Map<String, Object?>> update(String listId,
          {String? name,
          bool? doubleOptIn,
          String? newsletterDomainId,
          String? fromLabel,
          String? fromName,
          String? replyTo,
          String? autoBcc}) =>
      _t.send(
        'PATCH',
        '/lists/${encodeComponent(listId)}',
        body: bodyOf({
          'name': name,
          'double_opt_in': doubleOptIn,
          'newsletter_domain_id': newsletterDomainId,
          'from_label': fromLabel,
          'from_name': fromName,
          'reply_to': replyTo,
          'auto_bcc': autoBcc
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Delete a list; its contacts stay.
  Future<Map<String, Object?>> delete(String listId) => _t.send(
        'DELETE',
        '/lists/${encodeComponent(listId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Give a list its own footer, or null for the default.
  Future<Map<String, Object?>> setFooter(String listId,
          {required String footerId}) =>
      _t.send(
        'PUT',
        '/lists/${encodeComponent(listId)}/footer',
        body: bodyOf({'footer_id': footerId}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Custom contact fields.
class FieldsResource {
  /// Creates the resource. Use [Prawnwire.fields].
  FieldsResource(this._t);

  final Transport _t;

  /// Lists the custom contact fields.
  Future<List<ContactField>> list() => _t.send(
        'GET',
        '/fields',
        parse: (json) => _data(json, ContactField.fromJson),
      );

  /// Create a contact field.
  Future<Map<String, Object?>> create(
          {required String key, required String label, required String type}) =>
      _t.send(
        'POST',
        '/fields',
        body: bodyOf({'key': key, 'label': label, 'type': type}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Delete a contact field.
  Future<Map<String, Object?>> delete(String key) => _t.send(
        'DELETE',
        '/fields/${encodeComponent(key)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Contact tags.
class TagsResource {
  /// Creates the resource. Use [Prawnwire.tags].
  TagsResource(this._t);

  final Transport _t;

  /// Lists the tags in use and how many contacts carry each.
  Future<List<ContactTag>> list() => _t.send(
        'GET',
        '/tags',
        parse: (json) => _data(json, ContactTag.fromJson),
      );
}

/// Hooks that call your server when a contact event happens.
class HooksResource {
  /// Creates the resource. Use [Prawnwire.hooks].
  HooksResource(this._t);

  final Transport _t;

  /// Creates a hook for [event] (`subscribed`, `unsubscribed`, `tag_added`...) that posts to [targetUrl].
  /// The signing `secret` is in this answer only.
  Future<Hook> create({required String event, required String targetUrl}) =>
      _t.send(
        'POST',
        '/hooks',
        body: {'event': event, 'target_url': targetUrl},
        parse: (json) => Hook.fromJson((json as Json)['data'] as Json),
      );

  /// Deletes a hook.
  Future<void> delete(String hookId) => _t.send(
        'DELETE',
        '/hooks/${encodeComponent(hookId)}',
        parse: (_) {},
      );
}

/// The plans on sale.
class PlansResource {
  /// Creates the resource. Use [Prawnwire.plans].
  PlansResource(this._t);

  final Transport _t;

  /// Gets the plans and newsletter tiers.
  Future<PlanCatalog> list() => _t.send(
        'GET',
        '/plans',
        parse: (json) => PlanCatalog.fromJson(json as Json),
      );
}

/// The organization's sending domains.
class DomainsResource {
  /// Creates the resource. Use [Prawnwire.domains].
  DomainsResource(this._t);

  final Transport _t;

  /// Lists the domains.
  Future<List<Domain>> list() => _t.send(
        'GET',
        '/domains',
        parse: (json) => _data(json, Domain.fromJson),
      );
}

/// The organization's members.
class MembersResource {
  /// Creates the resource. Use [Prawnwire.members].
  MembersResource(this._t);

  final Transport _t;

  /// Lists the members.
  Future<List<Member>> list() => _t.send(
        'GET',
        '/members',
        parse: (json) => _data(json, Member.fromJson),
      );
}

/// Agent mailboxes: mailboxes for AI agents and test runners.
class AgentMailboxesResource {
  /// Creates the resource. Use [Prawnwire.agentMailboxes].
  AgentMailboxesResource(Transport t)
      : _t = t,
        messages = AgentMessagesResource(t),
        threads = AgentThreadsResource(t);

  final Transport _t;

  /// The messages in a mailbox.
  final AgentMessagesResource messages;

  /// The conversations in a mailbox.
  final AgentThreadsResource threads;

  /// Creates a kept or throwaway mailbox on one of your verified domains.
  ///
  /// The answer is HTTP 201 (ready) or 202 (still being created), and both complete normally: check
  /// [AgentMailbox.status]. Pass [mailboxKey] to get a mailbox key in the same call.
  Future<CreatedAgentMailbox> create({
    required String localPart,
    required String domain,
    required String name,
    required String kind,
    int? expiresIn,
    MailboxKeyOptions? mailboxKey,
  }) =>
      _t.send(
        'POST',
        '/agent-mailboxes',
        body: {
          'local_part': localPart,
          'domain': domain,
          'name': name,
          'kind': kind,
          if (expiresIn != null) 'expires_in': expiresIn,
          if (mailboxKey != null) 'mailbox_key': mailboxKey.toJson(),
        },
        parse: (json) => CreatedAgentMailbox.fromJson(json as Json),
      );

  /// Lists the mailboxes the key may use, a page at a time.
  Future<AgentMailboxPage> list({int? limit, String? cursor}) => _t.send(
        'GET',
        '/agent-mailboxes',
        query: {'limit': limit, 'cursor': cursor},
        parse: (json) => AgentMailboxPage.fromJson(json as Json),
      );

  /// Gets one mailbox.
  Future<AgentMailbox> get(String address) => _t.send(
        'GET',
        _mailbox(address),
        parse: (json) => AgentMailbox.fromJson(json as Json),
      );

  /// Renames a mailbox or moves a throwaway mailbox's expiry.
  Future<AgentMailbox> update(String address, {String? name, int? expiresIn}) =>
      _t.send(
        'PATCH',
        _mailbox(address),
        body: {
          if (name != null) 'name': name,
          if (expiresIn != null) 'expires_in': expiresIn,
        },
        parse: (json) => AgentMailbox.fromJson(json as Json),
      );

  /// Queues the deletion of a mailbox. Its keys stop working at once.
  Future<AgentMailbox> delete(String address) => _t.send(
        'DELETE',
        _mailbox(address),
        parse: (json) => AgentMailbox.fromJson(json as Json),
      );

  /// Creates a `pwmk_` key for one mailbox. The key itself is in this answer only.
  Future<MailboxKey> createKey(String address,
          {String? access, int? days, String? name}) =>
      _t.send(
        'POST',
        '${_mailbox(address)}/keys',
        body:
            MailboxKeyOptions(access: access, days: days, name: name).toJson(),
        parse: (json) => MailboxKey.fromJson(json as Json),
      );

  /// Gets a mailbox's caps, pause switch and allow and block rules.
  Future<AgentPolicy> getPolicy(String address) => _t.send(
        'GET',
        '${_mailbox(address)}/policy',
        parse: (json) => AgentPolicy.fromJson(json as Json),
      );

  /// Changes a mailbox's caps, loop guard setting or pause switch. Only what you pass changes.
  Future<AgentPolicy> updatePolicy(
    String address, {
    int? sendDailyCap,
    int? threadReplyCap,
    bool? replyToAutomated,
    bool? paused,
  }) =>
      _t.send(
        'PATCH',
        '${_mailbox(address)}/policy',
        body: {
          if (sendDailyCap != null) 'send_daily_cap': sendDailyCap,
          if (threadReplyCap != null) 'thread_reply_cap': threadReplyCap,
          if (replyToAutomated != null) 'reply_to_automated': replyToAutomated,
          if (paused != null) 'paused': paused,
        },
        parse: (json) => AgentPolicy.fromJson(json as Json),
      );

  /// Replaces the allow and block lists you pass. A direction you leave out is kept as it is.
  Future<AgentPolicy> replaceRules(String address,
          {RuleListUpdate? inbound, RuleListUpdate? outbound}) =>
      _t.send(
        'PUT',
        '${_mailbox(address)}/rules',
        body: {
          if (inbound != null) 'inbound': inbound.toJson(),
          if (outbound != null) 'outbound': outbound.toJson(),
        },
        parse: (json) => AgentPolicy.fromJson(json as Json),
      );
}

/// The messages of an agent mailbox.
class AgentMessagesResource {
  /// Creates the resource. Use [AgentMailboxesResource.messages].
  AgentMessagesResource(this._t);

  final Transport _t;

  /// Lists messages in the inbox and junk folders, newest arrival first.
  ///
  /// [since] takes a [DateTime] (sent as UTC) or an ISO 8601 string.
  Future<AgentMessagePage> list(
    String address, {
    Object? since,
    String? to,
    String? from,
    String? subject,
    int? limit,
    String? cursor,
  }) =>
      _t.send(
        'GET',
        '${_mailbox(address)}/messages',
        query: {
          'since': since == null ? null : formatDate(since),
          'to': to,
          'from': from,
          'subject': subject,
          'limit': limit,
          'cursor': cursor,
        },
        parse: (json) => AgentMessagePage.fromJson(json as Json),
      );

  /// Gets one message with its text, HTML, links and attachments.
  Future<AgentMessage> get(String address, String id) => _t.send(
        'GET',
        _message(address, id),
        parse: (json) => AgentMessage.fromJson(json as Json),
      );

  /// Sends a message from a kept mailbox, or replies to one with [replyToMessageId] (the API's
  /// `reply_to`, which is not a Reply-To header). Never retried for you.
  Future<AgentSendResult> send(
    String address, {
    List<AgentRecipient>? to,
    List<AgentRecipient>? cc,
    List<AgentRecipient>? bcc,
    String? subject,
    String? text,
    String? html,
    String? replyToMessageId,
  }) =>
      _t.send(
        'POST',
        '${_mailbox(address)}/messages',
        body: {
          if (to != null) 'to': [for (final r in to) r.toJson()],
          if (cc != null) 'cc': [for (final r in cc) r.toJson()],
          if (bcc != null) 'bcc': [for (final r in bcc) r.toJson()],
          if (subject != null) 'subject': subject,
          if (text != null) 'text': text,
          if (html != null) 'html': html,
          if (replyToMessageId != null) 'reply_to': replyToMessageId,
        },
        parse: (json) => AgentSendResult.fromJson(json as Json),
      );

  /// Downloads an attachment as raw bytes.
  Future<AttachmentDownload> downloadAttachment(
          String address, String id, String attachmentId) =>
      _t.download(
          '${_message(address, id)}/attachments/${encodeComponent(attachmentId)}');

  /// Moves a message to [folder] (see [MailboxFolder]). The answer has the new message id.
  Future<AgentMoved> move(String address, String id, String folder) => _t.send(
        'POST',
        '${_message(address, id)}/move',
        body: {'folder': folder},
        parse: (json) => AgentMoved.fromJson(json as Json),
      );

  /// Adds and removes labels on a message.
  Future<AgentLabelled> setLabels(String address, String id,
          {List<String>? add, List<String>? remove}) =>
      _t.send(
        'POST',
        '${_message(address, id)}/labels',
        body: {
          if (add != null) 'add': add,
          if (remove != null) 'remove': remove,
        },
        parse: (json) => AgentLabelled.fromJson(json as Json),
      );
}

/// The conversations of an agent mailbox.
class AgentThreadsResource {
  /// Creates the resource. Use [AgentMailboxesResource.threads].
  AgentThreadsResource(this._t);

  final Transport _t;

  /// Lists conversations, newest activity first.
  Future<AgentThreadPage> list(String address, {int? limit, String? cursor}) =>
      _t.send(
        'GET',
        '${_mailbox(address)}/threads',
        query: {'limit': limit, 'cursor': cursor},
        parse: (json) => AgentThreadPage.fromJson(json as Json),
      );

  /// Gets one conversation with its messages.
  Future<AgentThread> get(String address, String threadId) => _t.send(
        'GET',
        '${_mailbox(address)}/threads/${encodeComponent(threadId)}',
        parse: (json) => AgentThread.fromJson(json as Json),
      );
}

/// Webhook endpoints that receive agent mailbox events.
class AgentWebhooksResource {
  /// Creates the resource. Use [Prawnwire.agentWebhooks].
  AgentWebhooksResource(this._t);

  final Transport _t;

  /// Adds an endpoint for [events] (see [AgentWebhookEvent]). The signing `secret` is in this answer only.
  Future<CreatedAgentWebhook> create(
          {required String url,
          required List<String> events,
          String? description}) =>
      _t.send(
        'POST',
        '/agent-webhooks',
        body: {
          'url': url,
          'events': events,
          if (description != null) 'description': description,
        },
        parse: (json) => CreatedAgentWebhook.fromJson(json as Json),
      );

  /// Lists the endpoints the key may see.
  Future<List<AgentWebhook>> list() => _t.send(
        'GET',
        '/agent-webhooks',
        parse: (json) => _data(json, AgentWebhook.fromJson),
      );

  /// Gets one endpoint.
  Future<AgentWebhook> get(String id) => _t.send(
        'GET',
        '/agent-webhooks/${encodeComponent(id)}',
        parse: (json) => AgentWebhook.fromJson(json as Json),
      );

  /// Deletes an endpoint with its delivery log.
  Future<void> delete(String id) => _t.send(
        'DELETE',
        '/agent-webhooks/${encodeComponent(id)}',
        parse: (_) {},
      );

  /// Reads the delivery log of an endpoint.
  Future<WebhookDeliveryPage> deliveries(String id,
          {int? limit, int? offset}) =>
      _t.send(
        'GET',
        '/agent-webhooks/${encodeComponent(id)}/deliveries',
        query: {'limit': limit, 'offset': offset},
        parse: (json) => WebhookDeliveryPage.fromJson(json as Json),
      );

  /// Queues a `webhook.test` delivery.
  Future<WebhookDelivery> test(String id) => _t.send(
        'POST',
        '/agent-webhooks/${encodeComponent(id)}/test',
        parse: (json) => WebhookDelivery.fromJson(json as Json),
      );

  /// Delivers an event again.
  Future<WebhookDelivery> resend(String id, String deliveryId) => _t.send(
        'POST',
        '/agent-webhooks/${encodeComponent(id)}/deliveries/${encodeComponent(deliveryId)}/resend',
        parse: (json) => WebhookDelivery.fromJson(json as Json),
      );
}
