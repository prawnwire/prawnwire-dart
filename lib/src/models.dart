// Typed answers of the Prawnwire API. Timestamps stay the ISO 8601 text the API sent.
import 'json.dart';
import 'opt.dart';

/// The organization an API key belongs to.
class Org {
  /// Creates a [Org].
  const Org({
    required this.id,
    required this.name,
    required this.slug,
  });

  /// Reads a [Org] from the decoded JSON the API sent. Unknown properties are ignored.
  factory Org.fromJson(Json j) => Org(
        id: j['id'] as String,
        name: j['name'] as String,
        slug: j['slug'] as String,
      );

  /// The organization id.
  final String id;

  /// The organization name.
  final String name;

  /// The organization slug.
  final String slug;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
      };
}

/// The API key a request was made with.
class ApiKeyInfo {
  /// Creates a [ApiKeyInfo].
  const ApiKeyInfo({
    required this.id,
    required this.name,
    required this.prefix,
    required this.scopes,
    required this.test,
    required this.allowedIps,
    required this.allowedDomains,
  });

  /// Reads a [ApiKeyInfo] from the decoded JSON the API sent. Unknown properties are ignored.
  factory ApiKeyInfo.fromJson(Json j) => ApiKeyInfo(
        id: j['id'] as String,
        name: j['name'] as String,
        prefix: j['prefix'] as String,
        scopes: readList(j['scopes'], (e) => e as String),
        test: j['test'] as bool,
        allowedIps: readList(j['allowed_ips'], (e) => e as String),
        allowedDomains: readList(j['allowed_domains'], (e) => e as String),
      );

  /// The key id.
  final String id;

  /// The name given to the key.
  final String name;

  /// The first characters of the key, safe to show.
  final String prefix;

  /// The scopes the key holds.
  final List<String> scopes;

  /// Whether this is a `pw_test_` key.
  final bool test;

  /// IP addresses the key may be used from, or an empty list for any.
  final List<String> allowedIps;

  /// Sender domains the key may use, or an empty list for any.
  final List<String> allowedDomains;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'name': name,
        'prefix': prefix,
        'scopes': scopes,
        'test': test,
        'allowedIps': allowedIps,
        'allowedDomains': allowedDomains,
      };
}

/// The organization and key an API key authenticates as.
class Me {
  /// Creates a [Me].
  const Me({
    required this.org,
    required this.key,
  });

  /// Reads a [Me] from the decoded JSON the API sent. Unknown properties are ignored.
  factory Me.fromJson(Json j) => Me(
        org: Org.fromJson(j['org'] as Json),
        key: ApiKeyInfo.fromJson(j['key'] as Json),
      );

  /// The organization.
  final Org org;

  /// The key.
  final ApiKeyInfo key;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'org': org.toJson(),
        'key': key.toJson(),
      };
}

/// A sending domain of the organization.
class Domain {
  /// Creates a [Domain].
  const Domain({
    required this.domain,
    required this.status,
    required this.verifiedAt,
    required this.createdAt,
  });

  /// Reads a [Domain] from the decoded JSON the API sent. Unknown properties are ignored.
  factory Domain.fromJson(Json j) => Domain(
        domain: j['domain'] as String,
        status: j['status'] as String,
        verifiedAt:
            j['verified_at'] == null ? null : j['verified_at'] as String,
        createdAt: j['created_at'] as String,
      );

  /// The domain name.
  final String domain;

  /// The verification status, for example `verified`.
  final String status;

  /// When the domain was verified, or null if it is not yet.
  final String? verifiedAt;

  /// When the domain was added.
  final String createdAt;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'domain': domain,
        'status': status,
        'verifiedAt': verifiedAt,
        'createdAt': createdAt,
      };
}

/// A member of the organization.
class Member {
  /// Creates a [Member].
  const Member({
    required this.email,
    required this.name,
    required this.role,
    required this.joinedAt,
  });

  /// Reads a [Member] from the decoded JSON the API sent. Unknown properties are ignored.
  factory Member.fromJson(Json j) => Member(
        email: j['email'] as String,
        name: j['name'] as String,
        role: j['role'] as String,
        joinedAt: j['joined_at'] as String,
      );

  /// The member email address.
  final String email;

  /// The member name.
  final String name;

  /// The member role, for example `owner`.
  final String role;

  /// When the member joined.
  final String joinedAt;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'email': email,
        'name': name,
        'role': role,
        'joinedAt': joinedAt,
      };
}

/// A price in one currency.
class Price {
  /// Creates a [Price].
  const Price({
    required this.amount,
    required this.amountMinor,
    required this.currency,
  });

  /// Reads a [Price] from the decoded JSON the API sent. Unknown properties are ignored.
  factory Price.fromJson(Json j) => Price(
        amount: j['amount'] as String,
        amountMinor: (j['amount_minor'] as num).toInt(),
        currency: j['currency'] as String,
      );

  /// The price as a decimal string.
  final String amount;

  /// The price in minor units, for example cents.
  final int amountMinor;

  /// The ISO 4217 currency code.
  final String currency;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'amount': amount,
        'amountMinor': amountMinor,
        'currency': currency,
      };
}

/// Monthly and yearly prices. A price is null when the period is not offered.
class PlanPrices {
  /// Creates a [PlanPrices].
  const PlanPrices({
    required this.month,
    required this.year,
  });

  /// Reads a [PlanPrices] from the decoded JSON the API sent. Unknown properties are ignored.
  factory PlanPrices.fromJson(Json j) => PlanPrices(
        month: j['month'] == null ? null : Price.fromJson(j['month'] as Json),
        year: j['year'] == null ? null : Price.fromJson(j['year'] as Json),
      );

  /// The monthly price.
  final Price? month;

  /// The yearly price.
  final Price? year;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'month': month?.toJson(),
        'year': year?.toJson(),
      };
}

/// What a plan includes. A limit that is null is unlimited.
class PlanLimits {
  /// Creates a [PlanLimits].
  const PlanLimits({
    required this.mailboxes,
    this.throwawayMailboxes,
    required this.domains,
    required this.storageMb,
    required this.aliases,
    required this.apiEmailsPerMonth,
    required this.newsletterContacts,
    required this.newsletterSendsPerMonth,
  });

  /// Reads a [PlanLimits] from the decoded JSON the API sent. Unknown properties are ignored.
  factory PlanLimits.fromJson(Json j) => PlanLimits(
        mailboxes:
            j['mailboxes'] == null ? null : (j['mailboxes'] as num).toInt(),
        throwawayMailboxes: j['throwaway_mailboxes'] == null
            ? null
            : (j['throwaway_mailboxes'] as num).toInt(),
        domains: j['domains'] == null ? null : (j['domains'] as num).toInt(),
        storageMb:
            j['storage_mb'] == null ? null : (j['storage_mb'] as num).toInt(),
        aliases: j['aliases'] == null ? null : (j['aliases'] as num).toInt(),
        apiEmailsPerMonth: j['api_emails_per_month'] == null
            ? null
            : (j['api_emails_per_month'] as num).toInt(),
        newsletterContacts: j['newsletter_contacts'] == null
            ? null
            : (j['newsletter_contacts'] as num).toInt(),
        newsletterSendsPerMonth: j['newsletter_sends_per_month'] == null
            ? null
            : (j['newsletter_sends_per_month'] as num).toInt(),
      );

  /// Mailboxes.
  final int? mailboxes;

  /// Throwaway agent mailboxes.
  final int? throwawayMailboxes;

  /// Domains.
  final int? domains;

  /// Storage in megabytes.
  final int? storageMb;

  /// Aliases.
  final int? aliases;

  /// API emails per month.
  final int? apiEmailsPerMonth;

  /// Newsletter contacts.
  final int? newsletterContacts;

  /// Newsletter sends per month.
  final int? newsletterSendsPerMonth;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'mailboxes': mailboxes,
        if (throwawayMailboxes != null)
          'throwawayMailboxes': throwawayMailboxes,
        'domains': domains,
        'storageMb': storageMb,
        'aliases': aliases,
        'apiEmailsPerMonth': apiEmailsPerMonth,
        'newsletterContacts': newsletterContacts,
        'newsletterSendsPerMonth': newsletterSendsPerMonth,
      };
}

/// A subscription plan.
class Plan {
  /// Creates a [Plan].
  const Plan({
    required this.id,
    required this.name,
    required this.description,
    required this.isDefault,
    required this.contactSales,
    required this.prices,
    required this.annualMonthsFree,
    required this.limits,
  });

  /// Reads a [Plan] from the decoded JSON the API sent. Unknown properties are ignored.
  factory Plan.fromJson(Json j) => Plan(
        id: j['id'] as String,
        name: j['name'] as String,
        description:
            j['description'] == null ? null : j['description'] as String,
        isDefault: j['is_default'] as bool,
        contactSales: j['contact_sales'] as bool,
        prices: PlanPrices.fromJson(j['prices'] as Json),
        annualMonthsFree: j['annual_months_free'] == null
            ? null
            : (j['annual_months_free'] as num).toInt(),
        limits: PlanLimits.fromJson(j['limits'] as Json),
      );

  /// The plan id.
  final String id;

  /// The plan name.
  final String name;

  /// A short description, or null.
  final String? description;

  /// Whether new organizations start on this plan.
  final bool isDefault;

  /// Whether the plan is sold through the sales team.
  final bool contactSales;

  /// The monthly and yearly prices.
  final PlanPrices prices;

  /// Months free on yearly billing, or null.
  final int? annualMonthsFree;

  /// What the plan includes.
  final PlanLimits limits;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'isDefault': isDefault,
        'contactSales': contactSales,
        'prices': prices.toJson(),
        'annualMonthsFree': annualMonthsFree,
        'limits': limits.toJson(),
      };
}

/// A newsletter volume tier.
class NewsletterTier {
  /// Creates a [NewsletterTier].
  const NewsletterTier({
    required this.id,
    required this.name,
    required this.contacts,
    required this.sendsPerMonth,
    required this.prices,
    required this.annualMonthsFree,
  });

  /// Reads a [NewsletterTier] from the decoded JSON the API sent. Unknown properties are ignored.
  factory NewsletterTier.fromJson(Json j) => NewsletterTier(
        id: j['id'] as String,
        name: j['name'] as String,
        contacts: (j['contacts'] as num).toInt(),
        sendsPerMonth: (j['sends_per_month'] as num).toInt(),
        prices: PlanPrices.fromJson(j['prices'] as Json),
        annualMonthsFree: j['annual_months_free'] == null
            ? null
            : (j['annual_months_free'] as num).toInt(),
      );

  /// The tier id.
  final String id;

  /// The tier name.
  final String name;

  /// Contacts included.
  final int contacts;

  /// Sends included per month.
  final int sendsPerMonth;

  /// The monthly and yearly prices.
  final PlanPrices prices;

  /// Months free on yearly billing, or null.
  final int? annualMonthsFree;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'name': name,
        'contacts': contacts,
        'sendsPerMonth': sendsPerMonth,
        'prices': prices.toJson(),
        'annualMonthsFree': annualMonthsFree,
      };
}

/// What to do above the largest newsletter tier.
class NewsletterLargerVolumes {
  /// Creates a [NewsletterLargerVolumes].
  const NewsletterLargerVolumes({
    required this.contactSales,
    required this.aboveContacts,
  });

  /// Reads a [NewsletterLargerVolumes] from the decoded JSON the API sent. Unknown properties are ignored.
  factory NewsletterLargerVolumes.fromJson(Json j) => NewsletterLargerVolumes(
        contactSales: j['contact_sales'] as bool,
        aboveContacts: (j['above_contacts'] as num).toInt(),
      );

  /// Whether larger volumes are sold through the sales team.
  final bool contactSales;

  /// The contact count above which this applies.
  final int aboveContacts;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'contactSales': contactSales,
        'aboveContacts': aboveContacts,
      };
}

/// The plans and newsletter tiers on sale.
class PlanCatalog {
  /// Creates a [PlanCatalog].
  const PlanCatalog({
    required this.plans,
    required this.newsletterTiers,
    required this.newsletterLargerVolumes,
  });

  /// Reads a [PlanCatalog] from the decoded JSON the API sent. Unknown properties are ignored.
  factory PlanCatalog.fromJson(Json j) => PlanCatalog(
        plans: readList(j['data'], (e) => Plan.fromJson(e as Json)),
        newsletterTiers: readList(
            j['newsletter_tiers'], (e) => NewsletterTier.fromJson(e as Json)),
        newsletterLargerVolumes: NewsletterLargerVolumes.fromJson(
            j['newsletter_larger_volumes'] as Json),
      );

  /// The plans.
  final List<Plan> plans;

  /// The newsletter tiers.
  final List<NewsletterTier> newsletterTiers;

  /// The rule for volumes above the largest tier.
  final NewsletterLargerVolumes newsletterLargerVolumes;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'plans': [for (final e in plans) e.toJson()],
        'newsletterTiers': [for (final e in newsletterTiers) e.toJson()],
        'newsletterLargerVolumes': newsletterLargerVolumes.toJson(),
      };
}

/// The outcome for one recipient of a broadcast send.
class RecipientResult {
  /// Creates a [RecipientResult].
  const RecipientResult({
    required this.to,
    required this.errorCode,
    required this.message,
    this.messageId,
    this.submittedAt,
  });

  /// Reads a [RecipientResult] from the decoded JSON the API sent. Unknown properties are ignored.
  factory RecipientResult.fromJson(Json j) => RecipientResult(
        to: j['To'] as String,
        errorCode: (j['ErrorCode'] as num).toInt(),
        message: j['Message'] as String,
        messageId: j['MessageID'] == null ? null : j['MessageID'] as String,
        submittedAt:
            j['SubmittedAt'] == null ? null : j['SubmittedAt'] as String,
      );

  /// The recipient.
  final String to;

  /// `0` when accepted, else the API error code.
  final int errorCode;

  /// A human readable status.
  final String message;

  /// The message id, when accepted.
  final String? messageId;

  /// When the message was accepted.
  final String? submittedAt;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'to': to,
        'errorCode': errorCode,
        'message': message,
        if (messageId != null) 'messageId': messageId,
        if (submittedAt != null) 'submittedAt': submittedAt,
      };
}

/// The answer to an accepted send.
/// A broadcast send also has [messageStream] and [recipientResults].
class SendResult {
  /// Creates a [SendResult].
  const SendResult({
    required this.to,
    this.submittedAt,
    this.messageId,
    required this.errorCode,
    required this.message,
    this.messageStream,
    this.recipientResults,
  });

  /// Reads a [SendResult] from the decoded JSON the API sent. Unknown properties are ignored.
  factory SendResult.fromJson(Json j) => SendResult(
        to: j['To'] as String,
        submittedAt:
            j['SubmittedAt'] == null ? null : j['SubmittedAt'] as String,
        messageId: j['MessageID'] == null ? null : j['MessageID'] as String,
        errorCode: (j['ErrorCode'] as num).toInt(),
        message: j['Message'] as String,
        messageStream:
            j['MessageStream'] == null ? null : j['MessageStream'] as String,
        recipientResults: j['RecipientResults'] == null
            ? null
            : readList(j['RecipientResults'],
                (e) => RecipientResult.fromJson(e as Json)),
      );

  /// The recipients, comma separated.
  final String to;

  /// When the message was accepted.
  final String? submittedAt;

  /// The id to look the message up with.
  final String? messageId;

  /// Always `0` for an accepted send.
  final int errorCode;

  /// A human readable status, for example `OK`.
  final String message;

  /// The stream a broadcast went out on.
  final String? messageStream;

  /// The outcome per recipient of a broadcast.
  final List<RecipientResult>? recipientResults;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'to': to,
        if (submittedAt != null) 'submittedAt': submittedAt,
        if (messageId != null) 'messageId': messageId,
        'errorCode': errorCode,
        'message': message,
        if (messageStream != null) 'messageStream': messageStream,
        if (recipientResults != null)
          'recipientResults': [for (final e in recipientResults!) e.toJson()],
      };
}

/// One recipient of a sent message.
class EmailRecipient {
  /// Creates a [EmailRecipient].
  const EmailRecipient({
    required this.email,
    required this.name,
  });

  /// Reads a [EmailRecipient] from the decoded JSON the API sent. Unknown properties are ignored.
  factory EmailRecipient.fromJson(Json j) => EmailRecipient(
        email: j['Email'] as String,
        name: j['Name'] == null ? null : j['Name'] as String,
      );

  /// The email address.
  final String email;

  /// The display name, or null.
  final String? name;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'email': email,
        'name': name,
      };
}

/// A sent or queued message as listed by `emails.list`.
class EmailSummary {
  /// Creates a [EmailSummary].
  const EmailSummary({
    required this.tag,
    required this.messageId,
    required this.messageStream,
    required this.to,
    required this.cc,
    required this.bcc,
    required this.recipients,
    required this.receivedAt,
    required this.from,
    required this.subject,
    required this.status,
    required this.attachments,
    required this.trackOpens,
    required this.trackLinks,
    required this.metadata,
    required this.sandboxed,
  });

  /// Reads a [EmailSummary] from the decoded JSON the API sent. Unknown properties are ignored.
  factory EmailSummary.fromJson(Json j) => EmailSummary(
        tag: j['Tag'] as String,
        messageId: j['MessageID'] as String,
        messageStream: j['MessageStream'] as String,
        to: readList(j['To'], (e) => EmailRecipient.fromJson(e as Json)),
        cc: readList(j['Cc'], (e) => EmailRecipient.fromJson(e as Json)),
        bcc: readList(j['Bcc'], (e) => EmailRecipient.fromJson(e as Json)),
        recipients: readList(j['Recipients'], (e) => e as String),
        receivedAt: j['ReceivedAt'] as String,
        from: j['From'] as String,
        subject: j['Subject'] as String,
        status: j['Status'] as String,
        attachments: readList(j['Attachments'], (e) => e as String),
        trackOpens: j['TrackOpens'] as bool,
        trackLinks: j['TrackLinks'] as String,
        metadata: readStringMap(j['Metadata']),
        sandboxed: j['Sandboxed'] as bool,
      );

  /// The tag the message was sent with, or an empty string.
  final String tag;

  /// The message id.
  final String messageId;

  /// The message stream, `outbound` or `broadcast`.
  final String messageStream;

  /// The To recipients.
  final List<EmailRecipient> to;

  /// The Cc recipients.
  final List<EmailRecipient> cc;

  /// The Bcc recipients.
  final List<EmailRecipient> bcc;

  /// Every recipient address.
  final List<String> recipients;

  /// When the API received the message.
  final String receivedAt;

  /// The sender.
  final String from;

  /// The subject.
  final String subject;

  /// The delivery status, for example `Sent` or `Queued`.
  final String status;

  /// The names of the attachments.
  final List<String> attachments;

  /// Whether opens are tracked.
  final bool trackOpens;

  /// The link tracking setting.
  final String trackLinks;

  /// The metadata the message was sent with.
  final Map<String, String> metadata;

  /// Whether a test key sent it, so nothing was delivered.
  final bool sandboxed;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'tag': tag,
        'messageId': messageId,
        'messageStream': messageStream,
        'to': [for (final e in to) e.toJson()],
        'cc': [for (final e in cc) e.toJson()],
        'bcc': [for (final e in bcc) e.toJson()],
        'recipients': recipients,
        'receivedAt': receivedAt,
        'from': from,
        'subject': subject,
        'status': status,
        'attachments': attachments,
        'trackOpens': trackOpens,
        'trackLinks': trackLinks,
        'metadata': metadata,
        'sandboxed': sandboxed,
      };
}

/// A delivery event of a message.
class EmailEvent {
  /// Creates a [EmailEvent].
  const EmailEvent({
    required this.recipient,
    required this.type,
    required this.receivedAt,
    required this.details,
  });

  /// Reads a [EmailEvent] from the decoded JSON the API sent. Unknown properties are ignored.
  factory EmailEvent.fromJson(Json j) => EmailEvent(
        recipient: j['Recipient'] as String,
        type: j['Type'] as String,
        receivedAt: j['ReceivedAt'] as String,
        details: (j['Details'] as Json?)?['Summary'] == null
            ? null
            : (j['Details'] as Json?)?['Summary'] as String,
      );

  /// The recipient the event is about.
  final String recipient;

  /// The event type, for example `Delivered`.
  final String type;

  /// When the event happened.
  final String receivedAt;

  /// A short description of the event, or null.
  final String? details;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'recipient': recipient,
        'type': type,
        'receivedAt': receivedAt,
        'details': details,
      };
}

/// One message with its bodies and delivery events.
class EmailDetails {
  /// Creates a [EmailDetails].
  const EmailDetails({
    required this.tag,
    required this.messageId,
    required this.messageStream,
    required this.to,
    required this.cc,
    required this.bcc,
    required this.recipients,
    required this.receivedAt,
    required this.from,
    required this.subject,
    required this.status,
    required this.attachments,
    required this.trackOpens,
    required this.trackLinks,
    required this.metadata,
    required this.sandboxed,
    required this.textBody,
    required this.htmlBody,
    required this.events,
  });

  /// Reads a [EmailDetails] from the decoded JSON the API sent. Unknown properties are ignored.
  factory EmailDetails.fromJson(Json j) => EmailDetails(
        tag: j['Tag'] as String,
        messageId: j['MessageID'] as String,
        messageStream: j['MessageStream'] as String,
        to: readList(j['To'], (e) => EmailRecipient.fromJson(e as Json)),
        cc: readList(j['Cc'], (e) => EmailRecipient.fromJson(e as Json)),
        bcc: readList(j['Bcc'], (e) => EmailRecipient.fromJson(e as Json)),
        recipients: readList(j['Recipients'], (e) => e as String),
        receivedAt: j['ReceivedAt'] as String,
        from: j['From'] as String,
        subject: j['Subject'] as String,
        status: j['Status'] as String,
        attachments: readList(j['Attachments'], (e) => e as String),
        trackOpens: j['TrackOpens'] as bool,
        trackLinks: j['TrackLinks'] as String,
        metadata: readStringMap(j['Metadata']),
        sandboxed: j['Sandboxed'] as bool,
        textBody: j['TextBody'] as String,
        htmlBody: j['HtmlBody'] as String,
        events:
            readList(j['MessageEvents'], (e) => EmailEvent.fromJson(e as Json)),
      );

  /// The tag the message was sent with, or an empty string.
  final String tag;

  /// The message id.
  final String messageId;

  /// The message stream, `outbound` or `broadcast`.
  final String messageStream;

  /// The To recipients.
  final List<EmailRecipient> to;

  /// The Cc recipients.
  final List<EmailRecipient> cc;

  /// The Bcc recipients.
  final List<EmailRecipient> bcc;

  /// Every recipient address.
  final List<String> recipients;

  /// When the API received the message.
  final String receivedAt;

  /// The sender.
  final String from;

  /// The subject.
  final String subject;

  /// The delivery status, for example `Sent` or `Queued`.
  final String status;

  /// The names of the attachments.
  final List<String> attachments;

  /// Whether opens are tracked.
  final bool trackOpens;

  /// The link tracking setting.
  final String trackLinks;

  /// The metadata the message was sent with.
  final Map<String, String> metadata;

  /// Whether a test key sent it, so nothing was delivered.
  final bool sandboxed;

  /// The plain text body.
  final String textBody;

  /// The HTML body.
  final String htmlBody;

  /// The delivery events, oldest first.
  final List<EmailEvent> events;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'tag': tag,
        'messageId': messageId,
        'messageStream': messageStream,
        'to': [for (final e in to) e.toJson()],
        'cc': [for (final e in cc) e.toJson()],
        'bcc': [for (final e in bcc) e.toJson()],
        'recipients': recipients,
        'receivedAt': receivedAt,
        'from': from,
        'subject': subject,
        'status': status,
        'attachments': attachments,
        'trackOpens': trackOpens,
        'trackLinks': trackLinks,
        'metadata': metadata,
        'sandboxed': sandboxed,
        'textBody': textBody,
        'htmlBody': htmlBody,
        'events': [for (final e in events) e.toJson()],
      };
}

/// One page of `emails.list`.
class EmailPage {
  /// Creates a [EmailPage].
  const EmailPage({
    required this.totalCount,
    required this.messages,
  });

  /// Reads a [EmailPage] from the decoded JSON the API sent. Unknown properties are ignored.
  factory EmailPage.fromJson(Json j) => EmailPage(
        totalCount: (j['TotalCount'] as num).toInt(),
        messages:
            readList(j['Messages'], (e) => EmailSummary.fromJson(e as Json)),
      );

  /// How many messages match in all.
  final int totalCount;

  /// The messages on this page.
  final List<EmailSummary> messages;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'totalCount': totalCount,
        'messages': [for (final e in messages) e.toJson()],
      };
}

/// An address the organization will not send to.
class Suppression {
  /// Creates a [Suppression].
  const Suppression({
    required this.emailAddress,
    required this.suppressionReason,
    required this.origin,
    required this.createdAt,
  });

  /// Reads a [Suppression] from the decoded JSON the API sent. Unknown properties are ignored.
  factory Suppression.fromJson(Json j) => Suppression(
        emailAddress: j['EmailAddress'] as String,
        suppressionReason: j['SuppressionReason'] as String,
        origin: j['Origin'] as String,
        createdAt: j['CreatedAt'] as String,
      );

  /// The suppressed address.
  final String emailAddress;

  /// Why, for example `HardBounce`.
  final String suppressionReason;

  /// Who suppressed it, for example `Recipient`.
  final String origin;

  /// When it was suppressed.
  final String createdAt;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'emailAddress': emailAddress,
        'suppressionReason': suppressionReason,
        'origin': origin,
        'createdAt': createdAt,
      };
}

/// The outcome of adding or removing one suppression.
class SuppressionResult {
  /// Creates a [SuppressionResult].
  const SuppressionResult({
    required this.emailAddress,
    required this.status,
    required this.message,
  });

  /// Reads a [SuppressionResult] from the decoded JSON the API sent. Unknown properties are ignored.
  factory SuppressionResult.fromJson(Json j) => SuppressionResult(
        emailAddress: j['EmailAddress'] as String,
        status: j['Status'] as String,
        message: j['Message'] == null ? null : j['Message'] as String,
      );

  /// The address.
  final String emailAddress;

  /// The outcome, for example `Suppressed` or `Deleted`.
  final String status;

  /// A note when the request was refused, or null.
  final String? message;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'emailAddress': emailAddress,
        'status': status,
        'message': message,
      };
}

/// Where and when a contact agreed to hear from you.
class Consent {
  /// Creates a [Consent].
  const Consent({
    required this.source,
    required this.at,
  });

  /// Reads a [Consent] from the decoded JSON the API sent. Unknown properties are ignored.
  factory Consent.fromJson(Json j) => Consent(
        source: j['source'] as String,
        at: j['at'] as String,
      );

  /// Where consent was given.
  final String source;

  /// When consent was given.
  final String at;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'source': source,
        'at': at,
      };
}

/// A newsletter contact.
class Contact {
  /// Creates a [Contact].
  const Contact({
    required this.id,
    required this.email,
    this.userId,
    required this.name,
    this.language,
    required this.status,
    required this.tags,
    required this.fields,
    this.lists,
    required this.consent,
    required this.createdAt,
    required this.statusChangedAt,
  });

  /// Reads a [Contact] from the decoded JSON the API sent. Unknown properties are ignored.
  factory Contact.fromJson(Json j) => Contact(
        id: j['id'] as String,
        email: j['email'] as String,
        userId: j['user_id'] as String?,
        name: j['name'] == null ? null : j['name'] as String,
        language: j['language'] as String?,
        status: j['status'] as String,
        tags: readList(j['tags'], (e) => e as String),
        fields: readStringMap(j['fields']),
        lists: j['lists'] == null
            ? null
            : readList(j['lists'], (e) => e as String),
        consent: Consent.fromJson(j['consent'] as Json),
        createdAt: j['created_at'] as String,
        statusChangedAt: j['status_changed_at'] as String,
      );

  /// The contact id.
  final String id;

  /// The email address.
  final String email;

  /// Your own id for the contact, or null.
  final String? userId;

  /// The name, or null.
  final String? name;

  /// The language tag, such as `en` or `pt-BR`, when the API sent one.
  final String? language;

  /// The status, for example `subscribed`.
  final String status;

  /// The tags on the contact.
  final List<String> tags;

  /// The custom field values. Keys are yours and never renamed.
  final Map<String, String> fields;

  /// The ids of the lists the contact is on, when the API sent them.
  final List<String>? lists;

  /// The recorded consent.
  final Consent consent;

  /// When the contact was created.
  final String createdAt;

  /// When the status last changed.
  final String statusChangedAt;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'email': email,
        'userId': userId,
        'name': name,
        if (language != null) 'language': language,
        'status': status,
        'tags': tags,
        'fields': fields,
        if (lists != null) 'lists': lists,
        'consent': consent.toJson(),
        'createdAt': createdAt,
        'statusChangedAt': statusChangedAt,
      };
}

/// The answer to `contacts.upsert`.
class ContactUpsertResult {
  /// Creates a [ContactUpsertResult].
  const ContactUpsertResult({
    required this.created,
    required this.contact,
  });

  /// Reads a [ContactUpsertResult] from the decoded JSON the API sent. Unknown properties are ignored.
  factory ContactUpsertResult.fromJson(Json j) => ContactUpsertResult(
        created: j['created'] as bool,
        contact: Contact.fromJson(j['data'] as Json),
      );

  /// True when a new contact was created, false when one was updated.
  final bool created;

  /// The contact.
  final Contact contact;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'created': created,
        'contact': contact.toJson(),
      };
}

/// One page of `contacts.list`.
class ContactPage {
  /// Creates a [ContactPage].
  const ContactPage({
    required this.contacts,
    required this.total,
  });

  /// Reads a [ContactPage] from the decoded JSON the API sent. Unknown properties are ignored.
  factory ContactPage.fromJson(Json j) => ContactPage(
        contacts: readList(j['data'], (e) => Contact.fromJson(e as Json)),
        total: j['total'] == null ? null : (j['total'] as num).toInt(),
      );

  /// The contacts on this page.
  final List<Contact> contacts;

  /// How many contacts match in all. Null for a lookup by email.
  final int? total;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'contacts': [for (final e in contacts) e.toJson()],
        'total': total,
      };
}

/// A mailing list.
class MailingList {
  /// Creates a [MailingList].
  const MailingList({
    required this.id,
    required this.name,
    required this.doubleOptIn,
    required this.memberCount,
    required this.createdAt,
  });

  /// Reads a [MailingList] from the decoded JSON the API sent. Unknown properties are ignored.
  factory MailingList.fromJson(Json j) => MailingList(
        id: j['id'] as String,
        name: j['name'] as String,
        doubleOptIn: j['double_opt_in'] as bool,
        memberCount: (j['member_count'] as num).toInt(),
        createdAt: j['created_at'] as String,
      );

  /// The list id.
  final String id;

  /// The list name.
  final String name;

  /// Whether joining needs a confirmation.
  final bool doubleOptIn;

  /// How many contacts are on the list.
  final int memberCount;

  /// When the list was created.
  final String createdAt;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'name': name,
        'doubleOptIn': doubleOptIn,
        'memberCount': memberCount,
        'createdAt': createdAt,
      };
}

/// A custom contact field.
class ContactField {
  /// Creates a [ContactField].
  const ContactField({
    required this.key,
    required this.label,
    required this.type,
  });

  /// Reads a [ContactField] from the decoded JSON the API sent. Unknown properties are ignored.
  factory ContactField.fromJson(Json j) => ContactField(
        key: j['key'] as String,
        label: j['label'] as String,
        type: j['type'] as String,
      );

  /// The field key.
  final String key;

  /// The label shown to people.
  final String label;

  /// The field type.
  final String type;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'key': key,
        'label': label,
        'type': type,
      };
}

/// A tag in use and how often.
class ContactTag {
  /// Creates a [ContactTag].
  const ContactTag({
    required this.tag,
    required this.count,
  });

  /// Reads a [ContactTag] from the decoded JSON the API sent. Unknown properties are ignored.
  factory ContactTag.fromJson(Json j) => ContactTag(
        tag: j['tag'] as String,
        count: (j['count'] as num).toInt(),
      );

  /// The tag.
  final String tag;

  /// How many contacts carry it.
  final int count;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'tag': tag,
        'count': count,
      };
}

/// A contact event hook.
/// The [secret] signs its deliveries and is in the answer to `hooks.create` only.
class Hook {
  /// Creates a [Hook].
  const Hook({
    required this.id,
    required this.event,
    required this.targetUrl,
    required this.createdAt,
    required this.secret,
  });

  /// Reads a [Hook] from the decoded JSON the API sent. Unknown properties are ignored.
  factory Hook.fromJson(Json j) => Hook(
        id: j['id'] as String,
        event: j['event'] as String,
        targetUrl: j['target_url'] as String,
        createdAt: j['created_at'] as String,
        secret: j['secret'] as String,
      );

  /// The hook id.
  final String id;

  /// The event it fires on.
  final String event;

  /// Where deliveries are sent.
  final String targetUrl;

  /// When the hook was created.
  final String createdAt;

  /// The signing secret.
  final String secret;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'event': event,
        'targetUrl': targetUrl,
        'createdAt': createdAt,
        'secret': secret,
      };
}

/// An agent mailbox.
class AgentMailbox {
  /// Creates a [AgentMailbox].
  const AgentMailbox({
    required this.address,
    required this.name,
    required this.kind,
    required this.status,
    required this.paused,
    required this.expiresAt,
    required this.createdAt,
  });

  /// Reads a [AgentMailbox] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentMailbox.fromJson(Json j) => AgentMailbox(
        address: j['address'] as String,
        name: j['name'] as String,
        kind: j['kind'] as String,
        status: j['status'] as String,
        paused: j['paused'] as bool,
        expiresAt: j['expires_at'] == null ? null : j['expires_at'] as String,
        createdAt: j['created_at'] as String,
      );

  /// The mailbox address.
  final String address;

  /// The mailbox name.
  final String name;

  /// `kept` or `throwaway`.
  final String kind;

  /// `ready` or `creating`, among others.
  final String status;

  /// Whether sending is paused.
  final bool paused;

  /// When a throwaway mailbox deletes itself, or null.
  final String? expiresAt;

  /// When the mailbox was created.
  final String createdAt;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'address': address,
        'name': name,
        'kind': kind,
        'status': status,
        'paused': paused,
        'expiresAt': expiresAt,
        'createdAt': createdAt,
      };
}

/// A key for one mailbox. The [key] is shown once, in the answer that created it.
class MailboxKey {
  /// Creates a [MailboxKey].
  const MailboxKey({
    required this.id,
    required this.key,
    required this.access,
    required this.expiresAt,
  });

  /// Reads a [MailboxKey] from the decoded JSON the API sent. Unknown properties are ignored.
  factory MailboxKey.fromJson(Json j) => MailboxKey(
        id: j['id'] as String,
        key: j['key'] as String,
        access: j['access'] as String,
        expiresAt: j['expires_at'] as String,
      );

  /// The key id.
  final String id;

  /// The `pwmk_` key itself.
  final String key;

  /// `read`, `draft` or `act`.
  final String access;

  /// When the key stops working.
  final String expiresAt;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'key': key,
        'access': access,
        'expiresAt': expiresAt,
      };
}

/// A mailbox that was just created.
/// [mailboxKey] is null when the answer had no `mailbox_key` member. When it had one, it holds an [Opt]
/// whose value is the key, or null when the key could not be made.
class CreatedAgentMailbox {
  /// Creates a [CreatedAgentMailbox].
  const CreatedAgentMailbox({
    required this.address,
    required this.name,
    required this.kind,
    required this.status,
    required this.paused,
    required this.expiresAt,
    required this.createdAt,
    this.mailboxKey,
  });

  /// Reads a [CreatedAgentMailbox] from the decoded JSON the API sent. Unknown properties are ignored.
  factory CreatedAgentMailbox.fromJson(Json j) => CreatedAgentMailbox(
        address: j['address'] as String,
        name: j['name'] as String,
        kind: j['kind'] as String,
        status: j['status'] as String,
        paused: j['paused'] as bool,
        expiresAt: j['expires_at'] == null ? null : j['expires_at'] as String,
        createdAt: j['created_at'] as String,
        mailboxKey: j.containsKey('mailbox_key')
            ? Opt<MailboxKey?>(j['mailbox_key'] == null
                ? null
                : MailboxKey.fromJson(j['mailbox_key'] as Json))
            : null,
      );

  /// The mailbox address.
  final String address;

  /// The mailbox name.
  final String name;

  /// `kept` or `throwaway`.
  final String kind;

  /// `ready` or `creating`, among others.
  final String status;

  /// Whether sending is paused.
  final bool paused;

  /// When a throwaway mailbox deletes itself, or null.
  final String? expiresAt;

  /// When the mailbox was created.
  final String createdAt;

  /// The key created with the mailbox, if the answer said anything about one.
  final Opt<MailboxKey?>? mailboxKey;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'address': address,
        'name': name,
        'kind': kind,
        'status': status,
        'paused': paused,
        'expiresAt': expiresAt,
        'createdAt': createdAt,
        if (mailboxKey != null) 'mailboxKey': mailboxKey!.value?.toJson(),
      };
}

/// One page of agent mailboxes.
class AgentMailboxPage {
  /// Creates a [AgentMailboxPage].
  const AgentMailboxPage({
    required this.mailboxes,
    required this.nextCursor,
  });

  /// Reads a [AgentMailboxPage] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentMailboxPage.fromJson(Json j) => AgentMailboxPage(
        mailboxes: readList(j['data'], (e) => AgentMailbox.fromJson(e as Json)),
        nextCursor:
            j['next_cursor'] == null ? null : j['next_cursor'] as String,
      );

  /// The mailboxes on this page.
  final List<AgentMailbox> mailboxes;

  /// Pass this as `cursor` for the next page, or null at the end.
  final String? nextCursor;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'mailboxes': [for (final e in mailboxes) e.toJson()],
        'nextCursor': nextCursor,
      };
}

/// An address with an optional display name.
class AgentAddress {
  /// Creates a [AgentAddress].
  const AgentAddress({
    required this.name,
    required this.address,
  });

  /// Reads a [AgentAddress] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentAddress.fromJson(Json j) => AgentAddress(
        name: j['name'] == null ? null : j['name'] as String,
        address: j['address'] as String,
      );

  /// The display name, or null.
  final String? name;

  /// The email address.
  final String address;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'name': name,
        'address': address,
      };
}

/// A message as listed, without its bodies.
class AgentMessageSummary {
  /// Creates a [AgentMessageSummary].
  const AgentMessageSummary({
    required this.id,
    required this.threadId,
    required this.folder,
    required this.from,
    required this.to,
    required this.subject,
    required this.date,
    required this.receivedAt,
    required this.snippet,
    required this.labels,
  });

  /// Reads a [AgentMessageSummary] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentMessageSummary.fromJson(Json j) => AgentMessageSummary(
        id: j['id'] as String,
        threadId: j['thread_id'] == null ? null : j['thread_id'] as String,
        folder: j['folder'] as String,
        from: readList(j['from'], (e) => AgentAddress.fromJson(e as Json)),
        to: readList(j['to'], (e) => AgentAddress.fromJson(e as Json)),
        subject: j['subject'] as String,
        date: j['date'] as String,
        receivedAt: j['received_at'] as String,
        snippet: j['snippet'] as String,
        labels: readList(j['labels'], (e) => e as String),
      );

  /// The message id. It changes when the message is moved.
  final String id;

  /// The conversation the message belongs to, or null.
  final String? threadId;

  /// The folder: `inbox`, `archive`, `trash` or `junk`.
  final String folder;

  /// The sender.
  final List<AgentAddress> from;

  /// The To recipients.
  final List<AgentAddress> to;

  /// The subject.
  final String subject;

  /// The Date header.
  final String date;

  /// When the mailbox received it.
  final String receivedAt;

  /// The start of the text.
  final String snippet;

  /// The labels on the message.
  final List<String> labels;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'threadId': threadId,
        'folder': folder,
        'from': [for (final e in from) e.toJson()],
        'to': [for (final e in to) e.toJson()],
        'subject': subject,
        'date': date,
        'receivedAt': receivedAt,
        'snippet': snippet,
        'labels': labels,
      };
}

/// A link found in a message.
class AgentLink {
  /// Creates a [AgentLink].
  const AgentLink({
    required this.url,
    required this.text,
  });

  /// Reads a [AgentLink] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentLink.fromJson(Json j) => AgentLink(
        url: j['url'] as String,
        text: j['text'] as String,
      );

  /// The link target.
  final String url;

  /// The link text.
  final String text;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'url': url,
        'text': text,
      };
}

/// An attachment of a message.
class AgentAttachment {
  /// Creates a [AgentAttachment].
  const AgentAttachment({
    required this.id,
    required this.filename,
    required this.contentType,
    required this.size,
  });

  /// Reads a [AgentAttachment] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentAttachment.fromJson(Json j) => AgentAttachment(
        id: j['id'] as String,
        filename: j['filename'] as String,
        contentType: j['content_type'] as String,
        size: (j['size'] as num).toInt(),
      );

  /// The attachment id.
  final String id;

  /// The file name.
  final String filename;

  /// The content type.
  final String contentType;

  /// The size in bytes.
  final int size;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'filename': filename,
        'contentType': contentType,
        'size': size,
      };
}

/// One message with its bodies, links and attachments.
class AgentMessage {
  /// Creates a [AgentMessage].
  const AgentMessage({
    required this.id,
    required this.threadId,
    required this.folder,
    required this.from,
    required this.to,
    required this.subject,
    required this.date,
    required this.receivedAt,
    required this.snippet,
    required this.labels,
    required this.cc,
    required this.text,
    required this.html,
    required this.links,
    required this.attachments,
  });

  /// Reads a [AgentMessage] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentMessage.fromJson(Json j) => AgentMessage(
        id: j['id'] as String,
        threadId: j['thread_id'] == null ? null : j['thread_id'] as String,
        folder: j['folder'] as String,
        from: readList(j['from'], (e) => AgentAddress.fromJson(e as Json)),
        to: readList(j['to'], (e) => AgentAddress.fromJson(e as Json)),
        subject: j['subject'] as String,
        date: j['date'] as String,
        receivedAt: j['received_at'] as String,
        snippet: j['snippet'] as String,
        labels: readList(j['labels'], (e) => e as String),
        cc: readList(j['cc'], (e) => AgentAddress.fromJson(e as Json)),
        text: j['text'] == null ? null : j['text'] as String,
        html: j['html'] == null ? null : j['html'] as String,
        links: readList(j['links'], (e) => AgentLink.fromJson(e as Json)),
        attachments: readList(
            j['attachments'], (e) => AgentAttachment.fromJson(e as Json)),
      );

  /// The message id. It changes when the message is moved.
  final String id;

  /// The conversation the message belongs to, or null.
  final String? threadId;

  /// The folder: `inbox`, `archive`, `trash` or `junk`.
  final String folder;

  /// The sender.
  final List<AgentAddress> from;

  /// The To recipients.
  final List<AgentAddress> to;

  /// The subject.
  final String subject;

  /// The Date header.
  final String date;

  /// When the mailbox received it.
  final String receivedAt;

  /// The start of the text.
  final String snippet;

  /// The labels on the message.
  final List<String> labels;

  /// The Cc recipients.
  final List<AgentAddress> cc;

  /// The plain text body, or null.
  final String? text;

  /// The HTML body, or null.
  final String? html;

  /// The links in the message.
  final List<AgentLink> links;

  /// The attachments.
  final List<AgentAttachment> attachments;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'threadId': threadId,
        'folder': folder,
        'from': [for (final e in from) e.toJson()],
        'to': [for (final e in to) e.toJson()],
        'subject': subject,
        'date': date,
        'receivedAt': receivedAt,
        'snippet': snippet,
        'labels': labels,
        'cc': [for (final e in cc) e.toJson()],
        'text': text,
        'html': html,
        'links': [for (final e in links) e.toJson()],
        'attachments': [for (final e in attachments) e.toJson()],
      };
}

/// One page of messages.
class AgentMessagePage {
  /// Creates a [AgentMessagePage].
  const AgentMessagePage({
    required this.messages,
    required this.nextCursor,
  });

  /// Reads a [AgentMessagePage] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentMessagePage.fromJson(Json j) => AgentMessagePage(
        messages:
            readList(j['data'], (e) => AgentMessageSummary.fromJson(e as Json)),
        nextCursor:
            j['next_cursor'] == null ? null : j['next_cursor'] as String,
      );

  /// The messages on this page.
  final List<AgentMessageSummary> messages;

  /// Pass this as `cursor` for the next page, or null at the end.
  final String? nextCursor;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'messages': [for (final e in messages) e.toJson()],
        'nextCursor': nextCursor,
      };
}

/// The answer to sending from a mailbox.
class AgentSendResult {
  /// Creates a [AgentSendResult].
  const AgentSendResult({
    required this.messageId,
    required this.threadKey,
    required this.to,
  });

  /// Reads a [AgentSendResult] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentSendResult.fromJson(Json j) => AgentSendResult(
        messageId: j['message_id'] as String,
        threadKey: j['thread_key'] as String,
        to: readList(j['to'], (e) => e as String),
      );

  /// The id of the sent message.
  final String messageId;

  /// The conversation key.
  final String threadKey;

  /// The recipients.
  final List<String> to;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'messageId': messageId,
        'threadKey': threadKey,
        'to': to,
      };
}

/// The answer to moving a message.
class AgentMoved {
  /// Creates a [AgentMoved].
  const AgentMoved({
    required this.id,
    required this.folder,
  });

  /// Reads a [AgentMoved] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentMoved.fromJson(Json j) => AgentMoved(
        id: j['id'] as String,
        folder: j['folder'] as String,
      );

  /// The new message id.
  final String id;

  /// The folder it is in now.
  final String folder;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'folder': folder,
      };
}

/// The answer to changing labels.
class AgentLabelled {
  /// Creates a [AgentLabelled].
  const AgentLabelled({
    required this.id,
    required this.labels,
  });

  /// Reads a [AgentLabelled] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentLabelled.fromJson(Json j) => AgentLabelled(
        id: j['id'] as String,
        labels: readList(j['labels'], (e) => e as String),
      );

  /// The message id.
  final String id;

  /// The labels now on the message.
  final List<String> labels;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'labels': labels,
      };
}

/// A conversation as listed.
class AgentThreadSummary {
  /// Creates a [AgentThreadSummary].
  const AgentThreadSummary({
    required this.id,
    required this.subject,
    required this.participants,
    required this.messageCount,
    required this.lastMessageAt,
    required this.labels,
    required this.snippet,
  });

  /// Reads a [AgentThreadSummary] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentThreadSummary.fromJson(Json j) => AgentThreadSummary(
        id: j['id'] as String,
        subject: j['subject'] as String,
        participants: readList(
            j['participants'], (e) => AgentAddress.fromJson(e as Json)),
        messageCount: (j['message_count'] as num).toInt(),
        lastMessageAt: j['last_message_at'] as String,
        labels: readList(j['labels'], (e) => e as String),
        snippet: j['snippet'] as String,
      );

  /// The conversation id.
  final String id;

  /// The subject.
  final String subject;

  /// Everyone in the conversation.
  final List<AgentAddress> participants;

  /// How many messages it has.
  final int messageCount;

  /// When the latest message arrived.
  final String lastMessageAt;

  /// The labels on the conversation.
  final List<String> labels;

  /// The start of the latest message.
  final String snippet;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'subject': subject,
        'participants': [for (final e in participants) e.toJson()],
        'messageCount': messageCount,
        'lastMessageAt': lastMessageAt,
        'labels': labels,
        'snippet': snippet,
      };
}

/// One conversation with its messages.
class AgentThread {
  /// Creates a [AgentThread].
  const AgentThread({
    required this.id,
    required this.subject,
    required this.participants,
    required this.messageCount,
    required this.lastMessageAt,
    required this.labels,
    required this.messages,
  });

  /// Reads a [AgentThread] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentThread.fromJson(Json j) => AgentThread(
        id: j['id'] as String,
        subject: j['subject'] as String,
        participants: readList(
            j['participants'], (e) => AgentAddress.fromJson(e as Json)),
        messageCount: (j['message_count'] as num).toInt(),
        lastMessageAt: j['last_message_at'] as String,
        labels: readList(j['labels'], (e) => e as String),
        messages: readList(
            j['messages'], (e) => AgentMessageSummary.fromJson(e as Json)),
      );

  /// The conversation id.
  final String id;

  /// The subject.
  final String subject;

  /// Everyone in the conversation.
  final List<AgentAddress> participants;

  /// How many messages it has.
  final int messageCount;

  /// When the latest message arrived.
  final String lastMessageAt;

  /// The labels on the conversation.
  final List<String> labels;

  /// The messages, without bodies.
  final List<AgentMessageSummary> messages;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'subject': subject,
        'participants': [for (final e in participants) e.toJson()],
        'messageCount': messageCount,
        'lastMessageAt': lastMessageAt,
        'labels': labels,
        'messages': [for (final e in messages) e.toJson()],
      };
}

/// One page of conversations.
class AgentThreadPage {
  /// Creates a [AgentThreadPage].
  const AgentThreadPage({
    required this.threads,
    required this.nextCursor,
  });

  /// Reads a [AgentThreadPage] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentThreadPage.fromJson(Json j) => AgentThreadPage(
        threads:
            readList(j['data'], (e) => AgentThreadSummary.fromJson(e as Json)),
        nextCursor:
            j['next_cursor'] == null ? null : j['next_cursor'] as String,
      );

  /// The conversations on this page.
  final List<AgentThreadSummary> threads;

  /// Pass this as `cursor` for the next page, or null at the end.
  final String? nextCursor;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'threads': [for (final e in threads) e.toJson()],
        'nextCursor': nextCursor,
      };
}

/// Allow and block patterns for one direction of mail.
class RuleList {
  /// Creates a [RuleList].
  const RuleList({
    required this.allow,
    required this.block,
  });

  /// Reads a [RuleList] from the decoded JSON the API sent. Unknown properties are ignored.
  factory RuleList.fromJson(Json j) => RuleList(
        allow: readList(j['allow'], (e) => e as String),
        block: readList(j['block'], (e) => e as String),
      );

  /// Patterns that are always allowed.
  final List<String> allow;

  /// Patterns that are always refused.
  final List<String> block;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'allow': allow,
        'block': block,
      };
}

/// The rules of a mailbox.
class AgentRules {
  /// Creates a [AgentRules].
  const AgentRules({
    required this.inbound,
    required this.outbound,
  });

  /// Reads a [AgentRules] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentRules.fromJson(Json j) => AgentRules(
        inbound: RuleList.fromJson(j['inbound'] as Json),
        outbound: RuleList.fromJson(j['outbound'] as Json),
      );

  /// Rules for mail the mailbox receives.
  final RuleList inbound;

  /// Rules for mail the mailbox sends.
  final RuleList outbound;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'inbound': inbound.toJson(),
        'outbound': outbound.toJson(),
      };
}

/// The sending policy of a mailbox.
class AgentPolicy {
  /// Creates a [AgentPolicy].
  const AgentPolicy({
    required this.canSend,
    required this.paused,
    required this.sendDailyCap,
    required this.sentToday,
    required this.threadReplyCap,
    required this.replyToAutomated,
    required this.rules,
  });

  /// Reads a [AgentPolicy] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentPolicy.fromJson(Json j) => AgentPolicy(
        canSend: j['can_send'] as bool,
        paused: j['paused'] as bool,
        sendDailyCap: (j['send_daily_cap'] as num).toInt(),
        sentToday: (j['sent_today'] as num).toInt(),
        threadReplyCap: (j['thread_reply_cap'] as num).toInt(),
        replyToAutomated: j['reply_to_automated'] as bool,
        rules: AgentRules.fromJson(j['rules'] as Json),
      );

  /// Whether the mailbox may send at all.
  final bool canSend;

  /// Whether sending is paused.
  final bool paused;

  /// Messages it may send per day.
  final int sendDailyCap;

  /// Messages sent today.
  final int sentToday;

  /// Replies it may send per conversation.
  final int threadReplyCap;

  /// Whether it may answer automated mail.
  final bool replyToAutomated;

  /// The allow and block rules.
  final AgentRules rules;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'canSend': canSend,
        'paused': paused,
        'sendDailyCap': sendDailyCap,
        'sentToday': sentToday,
        'threadReplyCap': threadReplyCap,
        'replyToAutomated': replyToAutomated,
        'rules': rules.toJson(),
      };
}

/// An agent webhook endpoint.
class AgentWebhook {
  /// Creates a [AgentWebhook].
  const AgentWebhook({
    required this.id,
    required this.url,
    required this.description,
    required this.events,
    required this.mailboxes,
    required this.enabled,
    required this.disabledReason,
    required this.secretHint,
    required this.createdAt,
  });

  /// Reads a [AgentWebhook] from the decoded JSON the API sent. Unknown properties are ignored.
  factory AgentWebhook.fromJson(Json j) => AgentWebhook(
        id: j['id'] as String,
        url: j['url'] as String,
        description:
            j['description'] == null ? null : j['description'] as String,
        events: readList(j['events'], (e) => e as String),
        mailboxes: j['mailboxes'] as String,
        enabled: j['enabled'] as bool,
        disabledReason: j['disabled_reason'] == null
            ? null
            : j['disabled_reason'] as String,
        secretHint: j['secret_hint'] as String,
        createdAt: j['created_at'] as String,
      );

  /// The endpoint id.
  final String id;

  /// Where deliveries are sent.
  final String url;

  /// A note, or null.
  final String? description;

  /// The events it receives.
  final List<String> events;

  /// Which mailboxes it covers, for example `all`.
  final String mailboxes;

  /// Whether deliveries are being sent.
  final bool enabled;

  /// Why it was disabled, or null.
  final String? disabledReason;

  /// The last characters of the signing secret.
  final String secretHint;

  /// When the endpoint was created.
  final String createdAt;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'url': url,
        'description': description,
        'events': events,
        'mailboxes': mailboxes,
        'enabled': enabled,
        'disabledReason': disabledReason,
        'secretHint': secretHint,
        'createdAt': createdAt,
      };
}

/// A new agent webhook endpoint. The [secret] that signs its deliveries is in this answer only.
class CreatedAgentWebhook {
  /// Creates a [CreatedAgentWebhook].
  const CreatedAgentWebhook({
    required this.id,
    required this.url,
    required this.description,
    required this.events,
    required this.mailboxes,
    required this.enabled,
    required this.disabledReason,
    required this.secretHint,
    required this.createdAt,
    required this.secret,
  });

  /// Reads a [CreatedAgentWebhook] from the decoded JSON the API sent. Unknown properties are ignored.
  factory CreatedAgentWebhook.fromJson(Json j) => CreatedAgentWebhook(
        id: j['id'] as String,
        url: j['url'] as String,
        description:
            j['description'] == null ? null : j['description'] as String,
        events: readList(j['events'], (e) => e as String),
        mailboxes: j['mailboxes'] as String,
        enabled: j['enabled'] as bool,
        disabledReason: j['disabled_reason'] == null
            ? null
            : j['disabled_reason'] as String,
        secretHint: j['secret_hint'] as String,
        createdAt: j['created_at'] as String,
        secret: j['secret'] as String,
      );

  /// The endpoint id.
  final String id;

  /// Where deliveries are sent.
  final String url;

  /// A note, or null.
  final String? description;

  /// The events it receives.
  final List<String> events;

  /// Which mailboxes it covers, for example `all`.
  final String mailboxes;

  /// Whether deliveries are being sent.
  final bool enabled;

  /// Why it was disabled, or null.
  final String? disabledReason;

  /// The last characters of the signing secret.
  final String secretHint;

  /// When the endpoint was created.
  final String createdAt;

  /// The signing secret, `whsec_...`.
  final String secret;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'url': url,
        'description': description,
        'events': events,
        'mailboxes': mailboxes,
        'enabled': enabled,
        'disabledReason': disabledReason,
        'secretHint': secretHint,
        'createdAt': createdAt,
        'secret': secret,
      };
}

/// One delivery attempt record of a webhook.
class WebhookDelivery {
  /// Creates a [WebhookDelivery].
  const WebhookDelivery({
    required this.id,
    required this.event,
    required this.status,
    required this.attempts,
    required this.lastStatus,
    required this.lastError,
    required this.lastAttemptAt,
    required this.nextAttemptAt,
    required this.deliveredAt,
    required this.createdAt,
  });

  /// Reads a [WebhookDelivery] from the decoded JSON the API sent. Unknown properties are ignored.
  factory WebhookDelivery.fromJson(Json j) => WebhookDelivery(
        id: j['id'] as String,
        event: j['event'] as String,
        status: j['status'] as String,
        attempts: (j['attempts'] as num).toInt(),
        lastStatus:
            j['last_status'] == null ? null : (j['last_status'] as num).toInt(),
        lastError: j['last_error'] == null ? null : j['last_error'] as String,
        lastAttemptAt: j['last_attempt_at'] == null
            ? null
            : j['last_attempt_at'] as String,
        nextAttemptAt: j['next_attempt_at'] == null
            ? null
            : j['next_attempt_at'] as String,
        deliveredAt:
            j['delivered_at'] == null ? null : j['delivered_at'] as String,
        createdAt: j['created_at'] as String,
      );

  /// The delivery id.
  final String id;

  /// The event type.
  final String event;

  /// The delivery status.
  final String status;

  /// How many attempts were made.
  final int attempts;

  /// The HTTP status of the last attempt, or null.
  final int? lastStatus;

  /// The error of the last attempt, or null.
  final String? lastError;

  /// When the last attempt was made, or null.
  final String? lastAttemptAt;

  /// When the next attempt is due, or null.
  final String? nextAttemptAt;

  /// When it was delivered, or null.
  final String? deliveredAt;

  /// When the delivery was queued.
  final String createdAt;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'id': id,
        'event': event,
        'status': status,
        'attempts': attempts,
        'lastStatus': lastStatus,
        'lastError': lastError,
        'lastAttemptAt': lastAttemptAt,
        'nextAttemptAt': nextAttemptAt,
        'deliveredAt': deliveredAt,
        'createdAt': createdAt,
      };
}

/// One page of the delivery log.
class WebhookDeliveryPage {
  /// Creates a [WebhookDeliveryPage].
  const WebhookDeliveryPage({
    required this.deliveries,
    required this.total,
  });

  /// Reads a [WebhookDeliveryPage] from the decoded JSON the API sent. Unknown properties are ignored.
  factory WebhookDeliveryPage.fromJson(Json j) => WebhookDeliveryPage(
        deliveries:
            readList(j['data'], (e) => WebhookDelivery.fromJson(e as Json)),
        total: (j['total'] as num).toInt(),
      );

  /// The deliveries on this page.
  final List<WebhookDelivery> deliveries;

  /// How many deliveries the log holds.
  final int total;

  /// This value as JSON with the SDK's camelCase names. A property the API left out is left out.
  Json toJson() => {
        'deliveries': [for (final e in deliveries) e.toJson()],
        'total': total,
      };
}
