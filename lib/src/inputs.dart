import 'dart:convert';

import 'json.dart';

/// The message streams of `emails.send`.
abstract final class MessageStream {
  /// Transactional mail. This is the default.
  static const String outbound = 'outbound';

  /// Bulk mail to many recipients.
  static const String broadcast = 'broadcast';
}

/// The kinds of agent mailbox.
abstract final class MailboxKind {
  /// A mailbox that stays until you delete it. It can send and receive.
  static const String kept = 'kept';

  /// A mailbox that only receives and deletes itself after a while.
  static const String throwaway = 'throwaway';
}

/// What a mailbox key may do.
abstract final class MailboxKeyAccess {
  /// Read mail.
  static const String read = 'read';

  /// Read mail and write drafts.
  static const String draft = 'draft';

  /// Read, draft and send.
  static const String act = 'act';
}

/// The folders of an agent mailbox.
abstract final class MailboxFolder {
  /// The inbox.
  static const String inbox = 'inbox';

  /// The archive.
  static const String archive = 'archive';

  /// The trash.
  static const String trash = 'trash';

  /// The junk folder.
  static const String junk = 'junk';
}

/// The events an agent webhook endpoint can subscribe to.
abstract final class AgentWebhookEvent {
  /// A message arrived in a mailbox.
  static const String messageReceived = 'agent.message.received';

  /// A message a mailbox sent was delivered.
  static const String messageDelivered = 'agent.message.delivered';

  /// A message a mailbox sent bounced.
  static const String messageBounced = 'agent.message.bounced';

  /// A recipient complained about a message a mailbox sent.
  static const String messageComplaint = 'agent.message.complaint';
}

/// A custom header of an outgoing email.
class EmailHeader {
  /// Creates a header.
  const EmailHeader(this.name, this.value);

  /// Turns a map into headers, in the map's order.
  static List<EmailHeader> fromMap(Map<String, String> headers) => [
        for (final entry in headers.entries) EmailHeader(entry.key, entry.value)
      ];

  /// The header name.
  final String name;

  /// The header value.
  final String value;

  /// The wire form the API takes.
  Json toJson() => {'Name': name, 'Value': value};
}

/// A file attached to an outgoing email.
class Attachment {
  /// Creates an attachment whose content is already base64 text.
  const Attachment({
    required this.filename,
    required this.contentBase64,
    this.contentType,
    this.contentId,
  });

  /// Creates an attachment from raw bytes, which are base64 encoded for you.
  factory Attachment.fromBytes({
    required String filename,
    required List<int> bytes,
    String? contentType,
    String? contentId,
  }) =>
      Attachment(
        filename: filename,
        contentBase64: base64Encode(bytes),
        contentType: contentType,
        contentId: contentId,
      );

  /// The file name the recipient sees.
  final String filename;

  /// The file content as base64 text.
  final String contentBase64;

  /// The MIME type, for example `application/pdf`. The API guesses it when left out.
  final String? contentType;

  /// The id an inline image is referred to by (`cid:...`) in the HTML body.
  final String? contentId;

  /// The wire form the API takes.
  Json toJson() => {
        'Name': filename,
        'Content': contentBase64,
        if (contentType != null) 'ContentType': contentType,
        if (contentId != null) 'ContentID': contentId,
      };
}

/// One outgoing email, as `emails.send` takes it and `emails.sendBatch` takes a list of them.
///
/// Addresses are `ada@example.com` or `Ada <ada@example.com>`. A list is sent comma separated, so
/// quote a display name that contains a comma: `'"Doe, Jane" <jane@example.org>'`.
class EmailMessage {
  /// Creates a message. [from] and at least one of [to] are required by the API.
  const EmailMessage({
    required this.from,
    required this.to,
    this.cc,
    this.bcc,
    this.replyTo,
    this.subject,
    this.html,
    this.text,
    this.headers,
    this.tag,
    this.metadata,
    this.attachments,
    this.trackOpens,
    this.messageStream,
  });

  /// The sender, on one of your verified domains.
  final String from;

  /// The recipients.
  final List<String> to;

  /// Carbon copy recipients.
  final List<String>? cc;

  /// Blind carbon copy recipients.
  final List<String>? bcc;

  /// Addresses replies go to.
  final List<String>? replyTo;

  /// The subject line.
  final String? subject;

  /// The HTML body.
  final String? html;

  /// The plain text body.
  final String? text;

  /// Custom headers, kept in order.
  final List<EmailHeader>? headers;

  /// A tag to group messages by in activity.
  final String? tag;

  /// Key value pairs stored with the message. The keys are your own and are never renamed.
  final Map<String, String>? metadata;

  /// Files to attach.
  final List<Attachment>? attachments;

  /// Whether to track opens.
  final bool? trackOpens;

  /// The stream to send on: see [MessageStream].
  final String? messageStream;

  /// The wire form the API takes. What was not set is left out.
  Json toJson() => {
        'From': from,
        'To': to.join(', '),
        if (cc != null) 'Cc': cc!.join(', '),
        if (bcc != null) 'Bcc': bcc!.join(', '),
        if (replyTo != null) 'ReplyTo': replyTo!.join(', '),
        if (subject != null) 'Subject': subject,
        if (html != null) 'HtmlBody': html,
        if (text != null) 'TextBody': text,
        if (tag != null) 'Tag': tag,
        if (metadata != null) 'Metadata': metadata,
        if (trackOpens != null) 'TrackOpens': trackOpens,
        if (messageStream != null) 'MessageStream': messageStream,
        if (headers != null)
          'Headers': [for (final header in headers!) header.toJson()],
        if (attachments != null)
          'Attachments': [for (final file in attachments!) file.toJson()],
      };
}

/// A message sent with a template: the fields of [EmailMessage] without a subject or a body, plus the
/// template and the values it writes.
class TemplateMessage {
  /// Creates a message. Give [templateId] or [templateAlias].
  const TemplateMessage({
    required this.from,
    required this.to,
    required this.templateModel,
    this.templateId,
    this.templateAlias,
    this.cc,
    this.bcc,
    this.replyTo,
    this.headers,
    this.tag,
    this.metadata,
    this.attachments,
    this.messageStream,
    this.inlineCss,
    this.addToContacts,
  });

  /// The sender, on one of your verified domains.
  final String from;

  /// The recipients.
  final List<String> to;

  /// The values the template writes. Its keys are yours and are never renamed.
  final Map<String, Object?> templateModel;

  /// The template's number.
  final int? templateId;

  /// The template's alias.
  final String? templateAlias;

  /// Carbon copy recipients.
  final List<String>? cc;

  /// Blind carbon copy recipients.
  final List<String>? bcc;

  /// Addresses replies go to.
  final List<String>? replyTo;

  /// Custom headers, kept in order.
  final List<EmailHeader>? headers;

  /// A tag to group messages by in activity.
  final String? tag;

  /// Key value pairs stored with the message. The keys are your own and are never renamed.
  final Map<String, String>? metadata;

  /// Files to attach.
  final List<Attachment>? attachments;

  /// The stream to send on: templates send on `outbound`.
  final String? messageStream;

  /// Accepted and ignored by the API.
  final bool? inlineCss;

  /// Adds the recipient to your contacts.
  final bool? addToContacts;

  /// The wire form the API takes. What was not set is left out.
  Json toJson() => {
        'From': from,
        'To': to.join(', '),
        if (cc != null) 'Cc': cc!.join(', '),
        if (bcc != null) 'Bcc': bcc!.join(', '),
        if (replyTo != null) 'ReplyTo': replyTo!.join(', '),
        if (templateId != null) 'TemplateId': templateId,
        if (templateAlias != null) 'TemplateAlias': templateAlias,
        'TemplateModel': templateModel,
        if (tag != null) 'Tag': tag,
        if (metadata != null) 'Metadata': metadata,
        if (messageStream != null) 'MessageStream': messageStream,
        if (inlineCss != null) 'InlineCss': inlineCss,
        if (addToContacts != null) 'AddToContacts': addToContacts,
        if (headers != null)
          'Headers': [for (final header in headers!) header.toJson()],
        if (attachments != null)
          'Attachments': [for (final file in attachments!) file.toJson()],
      };
}

/// A recipient of a message sent from an agent mailbox.
class AgentRecipient {
  /// A recipient sent as a plain address string.
  const AgentRecipient(this.address)
      : name = null,
        _asObject = false;

  /// A recipient sent as an object with a display [name], which may be `null`.
  const AgentRecipient.named(this.address, {this.name}) : _asObject = true;

  /// The email address.
  final String address;

  /// The display name, if this recipient was made with [AgentRecipient.named].
  final String? name;

  final bool _asObject;

  /// The wire form the API takes: a plain address, or an object with `name` and `address`.
  Object toJson() => _asObject ? {'name': name, 'address': address} : address;
}

/// Asks `agentMailboxes.create` to make a mailbox key too. Every field is optional.
class MailboxKeyOptions {
  /// Creates the request. With no arguments the API picks its defaults.
  const MailboxKeyOptions({this.access, this.days, this.name});

  /// What the key may do: see [MailboxKeyAccess].
  final String? access;

  /// How many days the key works.
  final int? days;

  /// A name for the key.
  final String? name;

  /// The wire form the API takes.
  Json toJson() => {
        if (access != null) 'access': access,
        if (days != null) 'days': days,
        if (name != null) 'name': name,
      };
}

/// New allow and block patterns for one direction of a mailbox's mail. A list left out is kept as it is.
class RuleListUpdate {
  /// Creates the update. An empty list clears that list.
  const RuleListUpdate({this.allow, this.block});

  /// Patterns that are always allowed.
  final List<String>? allow;

  /// Patterns that are always refused.
  final List<String>? block;

  /// The wire form the API takes.
  Json toJson() => {
        if (allow != null) 'allow': allow,
        if (block != null) 'block': block,
      };
}
