import 'package:http/http.dart' as http;

import 'environment.dart';
import 'exception.dart';
import 'json.dart';
import 'models.dart';
import 'newsletters.dart';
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
        agentWebhooks = AgentWebhooksResource(_transport),
        templates = TemplatesResource(_transport),
        events = EventsResource(_transport),
        segments = SegmentsResource(_transport),
        forms = FormsResource(_transport),
        goals = GoalsResource(_transport),
        folders = FoldersResource(_transport),
        campaigns = CampaignsResource(_transport),
        flows = FlowsResource(_transport),
        newsletters = NewslettersResource(_transport),
        themes = ThemesResource(_transport),
        components = ComponentsResource(_transport),
        footers = FootersResource(_transport),
        assets = AssetsResource(_transport),
        sendingAddresses = SendingAddressesResource(_transport);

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

  /// Your own templates, for sending with `emails.sendWithTemplate`. Needs the `templates` scope.
  final TemplatesResource templates;

  /// Events about your contacts. They start flows and show in a contact's history.
  final EventsResource events;

  /// Saved segments of a list.
  final SegmentsResource segments;

  /// Signup forms.
  final FormsResource forms;

  /// Goals a campaign is measured against.
  final GoalsResource goals;

  /// Folders for campaigns, flows and components.
  final FoldersResource folders;

  /// Newsletter campaigns.
  final CampaignsResource campaigns;

  /// Automated flows.
  final FlowsResource flows;

  /// Render, check and test an email before it goes out.
  final NewslettersResource newsletters;

  /// Email themes.
  final ThemesResource themes;

  /// Reusable blocks for emails.
  final ComponentsResource components;

  /// Email footers.
  final FootersResource footers;

  /// Images for emails.
  final AssetsResource assets;

  /// The addresses a list can send from.
  final SendingAddressesResource sendingAddresses;

  /// Gets the organization and the key this client authenticates as.
  Future<Me> me() =>
      _transport.send('GET', '/me', parse: (json) => Me.fromJson(json as Json));

  /// Closes the HTTP client, unless you supplied your own. Call it when you are done with the client.
  void close() => _transport.close();

  @override
  String toString() => 'Prawnwire($_transport)';
}
