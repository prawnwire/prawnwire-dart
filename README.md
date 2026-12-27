# prawnwire

The official Dart client for the [Prawnwire](https://prawnwire.com) email API. It covers sending email,
newsletter contacts, agent mailboxes and webhook signature checks. It depends only on `package:http` and
`package:crypto`, and it needs Dart 3.4 or newer.

```sh
dart pub add prawnwire
```

Use it from server code, command line tools and tests. Do not put an API key in a Flutter app or any
other client you ship: anyone who has the app can read the key. Call Prawnwire from your own backend.

## Send an email

Create an API key in the Prawnwire console with the `email:send` scope. Send from an address on one of your
verified domains.

```dart
import 'package:prawnwire/prawnwire.dart';

Future<void> main() async {
  final client = Prawnwire(apiKey: 'pw_live_...'); // or leave it out and set PRAWNWIRE_API_KEY

  final sent = await client.emails.send(
    from: 'Ada <ada@example.com>',
    to: ['grace@example.org', 'linus@example.org'],
    subject: 'Welcome',
    text: 'Hi Grace, welcome aboard.',
    html: '<p>Hi Grace, welcome aboard.</p>',
    tag: 'welcome',
    metadata: {'plan': 'pro'},
    attachments: [
      Attachment.fromBytes(filename: 'guide.pdf', bytes: pdfBytes, contentType: 'application/pdf'),
    ],
  );
  print('${sent.messageId} accepted at ${sent.submittedAt}');

  client.close();
}
```

A message needs `from`, at least one `to`, and `text`, `html` or both. The other fields are `cc`, `bcc`,
`replyTo`, `headers` (a list of `EmailHeader`, or `EmailHeader.fromMap`), `tag`, `metadata`, `attachments`,
`trackOpens` and `messageStream`. Several addresses are sent comma separated, so put a display name that
contains a comma in quotes: `'"Doe, Jane" <jane@example.org>'`.

Limits: 50 recipients across `to`, `cc` and `bcc`, 10 MB per message including attachments.

## Send a batch

`emails.sendBatch` sends up to 500 messages in one request and returns one result per message, in order.
A message the API refuses does not throw; check `ok`.

```dart
final results = await client.emails.sendBatch([
  for (final user in users)
    EmailMessage(
      from: 'Ada <ada@example.com>',
      to: [user.email],
      subject: 'Your weekly summary',
      text: summaryFor(user),
    ),
]);

for (var i = 0; i < results.length; i++) {
  final result = results[i];
  if (result.ok) {
    print('${users[i].email} ${result.messageId}');
  } else {
    print('${users[i].email} refused: ${result.errorCode} ${result.message}');
  }
}
```

## Send with a template

Write a template once, then send it with the values for each message.

```dart
await client.templates.create(
  name: 'Receipt',
  alias: 'receipt',
  subject: 'Receipt {{receipt_id}}',
  htmlBody: '<p>Hi {{name}}, thanks for your order.</p>',
);

final sent = await client.emails.sendWithTemplate(
  const TemplateMessage(
    from: 'Northwind <billing@example.com>',
    to: ['ada@example.com'],
    templateAlias: 'receipt', // or templateId: 7
    templateModel: {'name': 'Ada', 'receipt_id': 'R-7'},
  ),
);
print(sent.messageId);
```

A `TemplateMessage` takes the fields of `EmailMessage` except `subject`, `html` and `text`, plus `templateId` or `templateAlias` and
`templateModel`. The keys of `templateModel` are yours and are never renamed. A value the template writes outside any section is
required: leave it out and the call throws a `PrawnwireException` with code `1120`. `sendBatchWithTemplates(messages)` sends up to 500
and returns one result per message, like `sendBatch`.

`client.templates` has `list`, `get`, `edit`, `delete`, `stats` and `validate`. They need the `templates` scope.

## Other methods

| Call | Does |
|---|---|
| `emails.list(count:, offset:, status:, recipient:, fromEmail:, tag:, subject:, fromDate:, toDate:, messageStream:)` | A page of sent and queued messages: `totalCount` and `messages` |
| `emails.get(id)` | One message with bodies and delivery events |
| `suppressions.list()`, `.create(addresses)`, `.delete(addresses)` | The addresses the organization will not send to |
| `contacts.upsert(email:, ...)`, `.list()`, `.recent(event:)`, `.get(id)`, `.addTag(...)`, `.removeTag(...)` | Newsletter contacts |
| `lists.list()`, `fields.list()`, `tags.list()` | Mailing lists, custom fields and tags in use |
| `hooks.create(event:, targetUrl:)`, `hooks.delete(id)` | Contact event hooks |
| `plans.list()` | The plans and newsletter tiers on sale |
| `domains.list()`, `members.list()` | The organization's domains and members |
| `me()` | The organization and key you are authenticated as |

Timestamps are kept as the ISO 8601 text the API sent. `fromDate`, `toDate` and `since` take a `DateTime`
(sent in UTC) or a string such as `'2026-12-01'`.

### Left out and null are different things

`contacts.upsert` tells three states apart for `name`: leave it out to keep the name, `Opt('Grace')` to set
it, `Opt(null)` to clear it. A value in `fields` may be `null`, which clears that field. In the answer to
`agentMailboxes.create`, `mailboxKey` is `null` when the API said nothing about a key, and an `Opt` when it
did: `Opt(key)`, or `Opt(null)` when the key could not be made.

## Events, audiences and campaigns

The rest of the Newsletters API has one resource each on the client. Calls take named arguments and return a `Map<String, Object?>` (or a
`List<Object?>`) with camelCase keys; documents you write (`blocks`, `steps`, `criteria`, `fields`, `properties`) keep their own names. A call
returns the object the API sent, without its `data` wrapper. Leave an argument out to keep a value; where an argument can be `null` it is an
`Opt`, like the contact `name`.

| Resource | Methods |
|---|---|
| `events` | `send`, `batch`, `names`, `declare` |
| `contacts` | `batch`, `delete`, `suppression`, `suppressionRemove`; a contact is also found by `userId` |
| `lists`, `fields` | `get`, `create`, `update`, `delete`, `setFooter`; `fields.create`, `fields.delete` |
| `segments`, `forms`, `goals` | `list`, `create`, `update`, `delete`; `segments.count` |
| `folders` | `list`, `create`, `rename`, `delete`, `move` |
| `campaigns` | `list`, `create`, `get`, `update`, `duplicate`, `submit`, `schedule`, `pause`, `resume`, `cancel`, `report`, `attachGoal` |
| `flows` | `list`, `create`, `get`, `update`, `duplicate`, `turnOn`, `turnOff`, `pause`, `resume`, `stop`, `backfill`, `report` |
| `newsletters` | `render`, `check`, `test` |
| `themes`, `footers`, `components`, `assets` | `list`, `create`, `update`, `delete`, plus `setDefault`, `get` and `upload` where they apply |
| `sendingAddresses` | `list` |
| `suppressions` | `settings`, `updateSettings` |

```dart
await client.events.send(
  name: 'plan_upgraded',
  userId: 'usr_42',
  properties: {'plan': 'pro'},
  idempotencyKey: 'evt-1',
);
final campaign = await client.campaigns.get(campaignId);
```

## Agent mailboxes

Give an AI agent or a test runner a mailbox of its own on your verified domain. Create a key with the
`agent_mailboxes` scope in the Prawnwire console. See the
[agent mailbox docs](https://docs.prawnwire.com/agents/overview/) for kept and throwaway mailboxes, limits and rules.

```dart
// A throwaway mailbox for a sign-up test: it only receives, and deletes itself after an hour.
final startedAt = DateTime.now();
final mailbox = await client.agentMailboxes.create(
  localPart: 'walk-3',
  domain: 'example.com',
  name: 'Sign-up walk 3',
  kind: MailboxKind.throwaway,
  expiresIn: 3600,
);

// ...trigger the email to mailbox.address, then read what arrived:
final page = await client.agentMailboxes.messages.list(mailbox.address, since: startedAt);
final mail = await client.agentMailboxes.messages.get(mailbox.address, page.messages.first.id);
print(mail.links.map((link) => link.url));

// A kept mailbox can send and answer in a thread:
await client.agentMailboxes.messages.send(
  'support-agent@example.com',
  to: [AgentRecipient('ada@example.com')],
  text: 'Thanks, we are looking into it.',
  replyToMessageId: mail.id, // the API's reply_to; it is not a Reply-To header
);
```

`agentMailboxes` has `create`, `list`, `get`, `update`, `delete`, `createKey`, `getPolicy`, `updatePolicy`
and `replaceRules`. `agentMailboxes.messages` has `list`, `get`, `send`, `downloadAttachment`, `move` and
`setLabels`. `agentMailboxes.threads` has `list` and `get`. `agentWebhooks` has `create`, `list`, `get`,
`delete`, `deliveries`, `test` and `resend`. Lists come back a page at a time with a `nextCursor` to pass
as `cursor`. A message gets a new `id` when you move it, and `move` returns it.

`agentMailboxes.create` answers 201 (ready) or 202 (still being created). Both complete normally, so check
`status`.

## Webhooks

Prawnwire posts signed events to the URL of a webhook endpoint. Check the `Prawnwire-Signature` header before
you trust one. Pass the body exactly as it arrived, before any JSON parsing, and the endpoint secret
(`whsec_...`, prefix included).

```dart
final body = await utf8.decodeStream(request); // the raw body of a dart:io HttpRequest
final valid = Webhooks.verifySignature(
  payload: body,
  header: request.headers.value('prawnwire-signature') ?? '',
  secret: webhookSecret,
);
if (!valid) {
  request.response.statusCode = 400;
  await request.response.close();
  return;
}
```

`Webhooks.verifySignatureBytes` takes the body as bytes. A signature older than five minutes, or that far in
the future, is refused; set `toleranceSeconds` to change that. It returns a bool and never throws.

## Errors

Every failure is a `PrawnwireException`:

```dart
try {
  await client.emails.send(from: from, to: to, text: 'Hi');
} on PrawnwireException catch (error) {
  print('${error.status} ${error.code} ${error.message}');
  if (error.status == 429) {
    // wait error.retryAfter seconds, then decide whether to send again
  }
}
```

| Property | Meaning |
|---|---|
| `status` | The HTTP status. `0` when there was no response. |
| `code` | An `int` for the email style errors (`10` invalid key, `300` invalid message, `400` From domain not verified, `405` daily limit, `406` all recipients suppressed, `701` message not found), a `String` for the agent style ones (`not_found`, `daily_cap`...), or a client code. |
| `message` | A readable message. |
| `retryAfter` | Seconds to wait, from `Retry-After` on an HTTP 429, else `null`. |
| `cause` | The underlying error of a `network_error` or `timeout`. |

Client codes: `missing_api_key`, `network_error`, `timeout`, `invalid_response` (a success that is not JSON)
and `http_error` (an error answer that is not the API's JSON).

The client never retries by itself. A send has no idempotency key, so a retry after a timeout can send the
mail twice. Decide for yourself, using `retryAfter` and `status`.

## Test keys

A key that starts with `pw_test_` runs every check a live key does and answers like a real send, with a
`messageId`, but queues nothing and counts toward no limit. Use it in CI and local development.

## Options

```dart
Prawnwire(
  apiKey: 'pw_live_...',                         // default: PRAWNWIRE_API_KEY
  baseUrl: 'https://api.prawnwire.com/v1',       // default
  timeout: const Duration(seconds: 30),          // default; Duration.zero turns it off
  httpClient: myClient,                          // default: a new package:http client
  environment: {'PRAWNWIRE_API_KEY': '...'},     // default: the process environment
);
```

The timeout covers the whole exchange, body included. A client you pass in is used as it is and is not closed
by `close()`. One `Prawnwire` is safe to share across many concurrent calls.

## Platforms

The package imports `dart:io` only in a file that is chosen when `dart:io` exists, to read
`PRAWNWIRE_API_KEY`. On the web there is no environment, so pass the key explicitly. Everything else uses
`package:http`, which runs on every Dart platform.

## The API

Prawnwire's send API is Postmark compatible: same paths under `https://api.prawnwire.com/v1`, same field
names, same error codes. This package maps it to camelCase. The wire format is documented at
[docs.prawnwire.com](https://docs.prawnwire.com).

## License

MIT
