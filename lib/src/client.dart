import 'package:http/http.dart' as http;

import 'environment.dart';
import 'exception.dart';
import 'json.dart';
import 'models.dart';
import 'resources.dart';
import 'transport.dart';

/// The Prawnwire client. It holds the API key and no per-request state, so one instance is safe to
/// share across many concurrent calls.
///
/// ```dart
/// final client = Prawnwire(apiKey: 'pw_live_...');
/// final sent = await client.emails.send(
///   from: 'Ada <ada@example.com>',
///   to: ['grace@example.org'],
///   subject: 'Welcome',
///   text: 'Hi Grace.',
/// );
/// print(sent.messageId);
/// client.close();
/// ```
///
/// Use it from server code. An API key in a Flutter app can be read by anyone who has the app.
class Prawnwire {
  /// Creates a client.
  ///
  /// [apiKey] is trimmed. Without it the `PRAWNWIRE_API_KEY` environment variable is read (see
  /// [environment]). If there is no key, this throws a [PrawnwireException] with code
  /// `missing_api_key` before any request.
  ///
  /// [baseUrl] defaults to `https://api.prawnwire.com/v1`. [timeout] covers one whole exchange, the
  /// body included, and defaults to 30 seconds; [Duration.zero] turns it off. [httpClient] is your own
  /// `package:http` client: it is used as it is and [close] leaves it open. [environment] stands in
  /// for the process environment when looking for the key.
  factory Prawnwire({
    String? apiKey,
    String baseUrl = defaultBaseUrl,
    Duration timeout = defaultTimeout,
    http.Client? httpClient,
    Map<String, String>? environment,
  }) {
    final key = (apiKey ??
            (environment != null
                ? environment[_keyVariable]
                : readEnvironment(_keyVariable)) ??
            '')
        .trim();
    if (key.isEmpty) {
      throw const PrawnwireException(
        status: 0,
        code: 'missing_api_key',
        message:
            'No API key. Pass one to Prawnwire(apiKey: ...) or set the $_keyVariable environment variable.',
      );
    }
    return Prawnwire._(
      Transport(
        apiKey: key,
        baseUrl: baseUrl.replaceFirst(RegExp(r'/+$'), ''),
        timeout: timeout > Duration.zero ? timeout : null,
        client: httpClient ?? http.Client(),
        ownsClient: httpClient == null,
      ),
    );
  }

  Prawnwire._(this._transport)
      : emails = EmailsResource(_transport),
        suppressions = SuppressionsResource(_transport),
        contacts = ContactsResource(_transport),
        lists = ListsResource(_transport),
        fields = FieldsResource(_transport),
        tags = TagsResource(_transport),
        hooks = HooksResource(_transport),
        plans = PlansResource(_transport),
        domains = DomainsResource(_transport),
        members = MembersResource(_transport),
        agentMailboxes = AgentMailboxesResource(_transport),
        agentWebhooks = AgentWebhooksResource(_transport);

  static const _keyVariable = 'PRAWNWIRE_API_KEY';

  final Transport _transport;

  /// Sending email and reading what was sent.
  final EmailsResource emails;

  /// The addresses the organization will not send to.
  final SuppressionsResource suppressions;

  /// Newsletter contacts.
  final ContactsResource contacts;

  /// Mailing lists.
  final ListsResource lists;

  /// Custom contact fields.
  final FieldsResource fields;

  /// Contact tags.
  final TagsResource tags;

  /// Hooks that call your server on contact events.
  final HooksResource hooks;

  /// The plans on sale.
  final PlansResource plans;

  /// The organization's sending domains.
  final DomainsResource domains;

  /// The organization's members.
  final MembersResource members;

  /// Agent mailboxes, with their messages and conversations.
  final AgentMailboxesResource agentMailboxes;

  /// Webhook endpoints for agent mailbox events.
  final AgentWebhooksResource agentWebhooks;

  /// Gets the organization and the key this client authenticates as.
  Future<Me> me() =>
      _transport.send('GET', '/me', parse: (json) => Me.fromJson(json as Json));

  /// Closes the HTTP client, unless you supplied your own. Call it when you are done with the client.
  void close() => _transport.close();

  @override
  String toString() => 'Prawnwire($_transport)';
}
