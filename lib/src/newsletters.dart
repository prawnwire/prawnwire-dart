import 'convert.dart';
import 'opt.dart';
import 'transport.dart';

/// Your own templates, for sending with [EmailsResource.sendWithTemplate]. Needs the `templates` scope.
class TemplatesResource {
  /// Creates the resource. Use [Prawnwire.templates].
  TemplatesResource(this._t);

  final Transport _t;

  /// List templates.
  Future<Map<String, Object?>> list(
          {int? count, int? offset, String? templateType}) =>
      _t.send(
        'GET',
        '/templates',
        query: {'Count': count, 'Offset': offset, 'TemplateType': templateType},
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Create a template.
  Future<Map<String, Object?>> create(
          {String? name,
          Opt<String?>? alias,
          String? subject,
          String? htmlBody,
          String? textBody}) =>
      _t.send(
        'POST',
        '/templates',
        body: bodyOf({
          'Name': name,
          'Alias': alias,
          'Subject': subject,
          'HtmlBody': htmlBody,
          'TextBody': textBody
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Validate template content.
  Future<Map<String, Object?>> validate(
          {String? subject,
          String? htmlBody,
          String? textBody,
          Map<String, Object?>? testRenderModel}) =>
      _t.send(
        'POST',
        '/templates/validate',
        body: bodyOf({
          'Subject': subject,
          'HtmlBody': htmlBody,
          'TextBody': textBody,
          'TestRenderModel': testRenderModel
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Counts for a template.
  Future<Map<String, Object?>> stats(String templateIdOrAlias) => _t.send(
        'GET',
        '/templates/${encodeComponent(templateIdOrAlias)}/stats',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Get a template.
  Future<Map<String, Object?>> get(String templateIdOrAlias) => _t.send(
        'GET',
        '/templates/${encodeComponent(templateIdOrAlias)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Edit a template.
  Future<Map<String, Object?>> edit(String templateIdOrAlias,
          {String? name,
          Opt<String?>? alias,
          String? subject,
          String? htmlBody,
          String? textBody}) =>
      _t.send(
        'PUT',
        '/templates/${encodeComponent(templateIdOrAlias)}',
        body: bodyOf({
          'Name': name,
          'Alias': alias,
          'Subject': subject,
          'HtmlBody': htmlBody,
          'TextBody': textBody
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Delete a template.
  Future<Map<String, Object?>> delete(String templateIdOrAlias) => _t.send(
        'DELETE',
        '/templates/${encodeComponent(templateIdOrAlias)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Events about your contacts. They start flows and show in a contact's history.
class EventsResource {
  /// Creates the resource. Use [Prawnwire.events].
  EventsResource(this._t);

  final Transport _t;

  /// Send an event about a contact.
  Future<Map<String, Object?>> send(
          {String? idempotencyKey,
          required String name,
          String? email,
          String? userId,
          Map<String, Object?>? properties,
          Map<String, Object?>? fields,
          Map<String, Object?>? lists,
          String? consentStatement,
          String? occurredAt}) =>
      _t.send(
        'POST',
        '/events',
        headers: {
          if (idempotencyKey != null) 'Idempotency-Key': idempotencyKey
        },
        body: bodyOf({
          'name': name,
          'email': email,
          'user_id': userId,
          'properties': properties,
          'fields': fields,
          'lists': lists,
          'consent_statement': consentStatement,
          'occurred_at': occurredAt
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Record up to 1,000 events.
  Future<List<Object?>> batch(List<Map<String, Object?>> events) => _t.send(
        'POST',
        '/events/batch',
        body: {'events': wireKeys(events)},
        parse: (json) => parseGeneric(json) as List<Object?>,
      );

  /// List event names.
  Future<List<Object?>> names() => _t.send(
        'GET',
        '/events/names',
        parse: (json) => parseGeneric(json) as List<Object?>,
      );

  /// Declare an event name and its property types.
  Future<Map<String, Object?>> declare(
          {required String name, Map<String, Object?>? properties}) =>
      _t.send(
        'POST',
        '/events/names',
        body: bodyOf({'name': name, 'properties': properties}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Saved segments of a list.
class SegmentsResource {
  /// Creates the resource. Use [Prawnwire.segments].
  SegmentsResource(this._t);

  final Transport _t;

  /// A list's segments.
  Future<List<Object?>> list({String? listId}) => _t.send(
        'GET',
        '/segments',
        query: {'list_id': listId},
        parse: (json) => parseGeneric(json) as List<Object?>,
      );

  /// Save a segment.
  Future<Map<String, Object?>> create(
          {required String listId,
          required String name,
          required Map<String, Object?> criteria}) =>
      _t.send(
        'POST',
        '/segments',
        body: bodyOf({'list_id': listId, 'name': name, 'criteria': criteria}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Count who criteria match, before saving.
  Future<Map<String, Object?>> count(
          {required String listId, required Map<String, Object?> criteria}) =>
      _t.send(
        'POST',
        '/segments/count',
        body: bodyOf({'list_id': listId, 'criteria': criteria}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Change a segment.
  Future<Map<String, Object?>> update(String segmentId,
          {String? name, Map<String, Object?>? criteria}) =>
      _t.send(
        'PATCH',
        '/segments/${encodeComponent(segmentId)}',
        body: bodyOf({'name': name, 'criteria': criteria}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Delete a segment no campaign, flow or goal uses.
  Future<Map<String, Object?>> delete(String segmentId) => _t.send(
        'DELETE',
        '/segments/${encodeComponent(segmentId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Signup forms.
class FormsResource {
  /// Creates the resource. Use [Prawnwire.forms].
  FormsResource(this._t);

  final Transport _t;

  /// Signup forms, each with its address.
  Future<List<Object?>> list() => _t.send(
        'GET',
        '/forms',
        parse: (json) => parseGeneric(json) as List<Object?>,
      );

  /// Create a signup form.
  Future<Map<String, Object?>> create(
          {required String listId,
          required String formSlug,
          List<Object?>? fields,
          List<Object?>? allowedOrigins,
          required String confirmationSubject,
          String? title,
          List<Object?>? extraListIds}) =>
      _t.send(
        'POST',
        '/forms',
        body: bodyOf({
          'list_id': listId,
          'form_slug': formSlug,
          'fields': fields,
          'allowed_origins': wireKeys(allowedOrigins),
          'confirmation_subject': confirmationSubject,
          'title': title,
          'extra_list_ids': wireKeys(extraListIds)
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Change a signup form.
  Future<Map<String, Object?>> update(String formId,
          {List<Object?>? fields,
          List<Object?>? allowedOrigins,
          String? confirmationSubject,
          String? title,
          List<Object?>? extraListIds}) =>
      _t.send(
        'PATCH',
        '/forms/${encodeComponent(formId)}',
        body: bodyOf({
          'fields': fields,
          'allowed_origins': wireKeys(allowedOrigins),
          'confirmation_subject': confirmationSubject,
          'title': title,
          'extra_list_ids': wireKeys(extraListIds)
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Delete a signup form.
  Future<Map<String, Object?>> delete(String formId) => _t.send(
        'DELETE',
        '/forms/${encodeComponent(formId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Goals a campaign is measured against.
class GoalsResource {
  /// Creates the resource. Use [Prawnwire.goals].
  GoalsResource(this._t);

  final Transport _t;

  /// Goals.
  Future<List<Object?>> list() => _t.send(
        'GET',
        '/goals',
        parse: (json) => parseGeneric(json) as List<Object?>,
      );

  /// Create a goal.
  Future<Map<String, Object?>> create(
          {required String name,
          String? segmentId,
          required Map<String, Object?> rule,
          required int windowDays}) =>
      _t.send(
        'POST',
        '/goals',
        body: bodyOf({
          'name': name,
          'segment_id': segmentId,
          'rule': rule,
          'window_days': windowDays
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Change a goal.
  Future<Map<String, Object?>> update(String goalId,
          {String? name,
          String? segmentId,
          Map<String, Object?>? rule,
          int? windowDays}) =>
      _t.send(
        'PATCH',
        '/goals/${encodeComponent(goalId)}',
        body: bodyOf({
          'name': name,
          'segment_id': segmentId,
          'rule': rule,
          'window_days': windowDays
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Delete a goal.
  Future<Map<String, Object?>> delete(String goalId) => _t.send(
        'DELETE',
        '/goals/${encodeComponent(goalId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Folders for campaigns, flows and components.
class FoldersResource {
  /// Creates the resource. Use [Prawnwire.folders].
  FoldersResource(this._t);

  final Transport _t;

  /// Folders of a kind.
  Future<List<Object?>> list({String? kind}) => _t.send(
        'GET',
        '/folders',
        query: {'kind': kind},
        parse: (json) => parseGeneric(json) as List<Object?>,
      );

  /// Create a folder.
  Future<Map<String, Object?>> create(
          {required String kind, required String name}) =>
      _t.send(
        'POST',
        '/folders',
        body: bodyOf({'kind': kind, 'name': name}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Rename a folder.
  Future<Map<String, Object?>> rename(String folderId,
          {required String name}) =>
      _t.send(
        'PATCH',
        '/folders/${encodeComponent(folderId)}',
        body: bodyOf({'name': name}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Delete a folder; its items stay.
  Future<Map<String, Object?>> delete(String folderId) => _t.send(
        'DELETE',
        '/folders/${encodeComponent(folderId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Move an item into a folder, or out.
  Future<Map<String, Object?>> move(
          {required String kind,
          required String itemId,
          required String folderId}) =>
      _t.send(
        'POST',
        '/folders/move',
        body: bodyOf({'kind': kind, 'item_id': itemId, 'folder_id': folderId}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Newsletter campaigns.
class CampaignsResource {
  /// Creates the resource. Use [Prawnwire.campaigns].
  CampaignsResource(this._t);

  final Transport _t;

  /// List campaigns, newest first.
  Future<Map<String, Object?>> list({int? limit, int? offset}) => _t.send(
        'GET',
        '/campaigns',
        query: {'limit': limit, 'offset': offset},
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Create a draft.
  Future<Map<String, Object?>> create(
          {required String listId,
          String? segmentId,
          String? templateId,
          required String subject,
          required String fromLabel,
          required String fromName,
          String? replyTo,
          bool? linkTracking,
          bool? openTracking,
          String? sendTiming,
          int? sendLocalMinute,
          Map<String, Object?>? blocks,
          String? markup,
          String? html,
          String? text}) =>
      _t.send(
        'POST',
        '/campaigns',
        body: bodyOf({
          'list_id': listId,
          'segment_id': segmentId,
          'template_id': templateId,
          'subject': subject,
          'from_label': fromLabel,
          'from_name': fromName,
          'reply_to': replyTo,
          'link_tracking': linkTracking,
          'open_tracking': openTracking,
          'send_timing': sendTiming,
          'send_local_minute': sendLocalMinute,
          'blocks': blocks,
          'markup': markup,
          'html': html,
          'text': text
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// A campaign with its body.
  Future<Map<String, Object?>> get(String campaignId) => _t.send(
        'GET',
        '/campaigns/${encodeComponent(campaignId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Edit a draft, naming the revision it edits.
  Future<Map<String, Object?>> update(String campaignId,
          {required int revision,
          String? listId,
          String? segmentId,
          String? templateId,
          String? subject,
          String? fromLabel,
          String? fromName,
          String? replyTo,
          bool? linkTracking,
          bool? openTracking,
          String? sendTiming,
          int? sendLocalMinute,
          Map<String, Object?>? blocks,
          String? markup,
          String? html,
          String? text}) =>
      _t.send(
        'PATCH',
        '/campaigns/${encodeComponent(campaignId)}',
        body: bodyOf({
          'revision': revision,
          'list_id': listId,
          'segment_id': segmentId,
          'template_id': templateId,
          'subject': subject,
          'from_label': fromLabel,
          'from_name': fromName,
          'reply_to': replyTo,
          'link_tracking': linkTracking,
          'open_tracking': openTracking,
          'send_timing': sendTiming,
          'send_local_minute': sendLocalMinute,
          'blocks': blocks,
          'markup': markup,
          'html': html,
          'text': text
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Copy a campaign into a new draft.
  Future<Map<String, Object?>> duplicate(String campaignId) => _t.send(
        'POST',
        '/campaigns/${encodeComponent(campaignId)}/duplicate',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Send a draft to its checks.
  Future<Map<String, Object?>> submit(String campaignId, {String? sendAt}) =>
      _t.send(
        'POST',
        '/campaigns/${encodeComponent(campaignId)}/submit',
        body: bodyIfAny({'send_at': sendAt}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Send a draft to its checks, to start at a set time.
  Future<Map<String, Object?>> schedule(String campaignId,
          {required String sendAt}) =>
      _t.send(
        'POST',
        '/campaigns/${encodeComponent(campaignId)}/schedule',
        body: bodyOf({'send_at': sendAt}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Pause a scheduled or sending campaign.
  Future<Map<String, Object?>> pause(String campaignId) => _t.send(
        'POST',
        '/campaigns/${encodeComponent(campaignId)}/pause',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Continue a campaign you paused.
  Future<Map<String, Object?>> resume(String campaignId) => _t.send(
        'POST',
        '/campaigns/${encodeComponent(campaignId)}/resume',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Stop a campaign for good.
  Future<Map<String, Object?>> cancel(String campaignId) => _t.send(
        'POST',
        '/campaigns/${encodeComponent(campaignId)}/cancel',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Where a campaign stands and how it did.
  Future<Map<String, Object?>> report(String campaignId) => _t.send(
        'GET',
        '/campaigns/${encodeComponent(campaignId)}/report',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Attach a goal to a campaign before it sends, or detach it.
  Future<Map<String, Object?>> attachGoal(String campaignId,
          {required String goalId}) =>
      _t.send(
        'POST',
        '/campaigns/${encodeComponent(campaignId)}/goal',
        body: bodyOf({'goal_id': goalId}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Automated flows.
class FlowsResource {
  /// Creates the resource. Use [Prawnwire.flows].
  FlowsResource(this._t);

  final Transport _t;

  /// List flows.
  Future<List<Object?>> list({String? listId}) => _t.send(
        'GET',
        '/flows',
        query: {'list_id': listId},
        parse: (json) => parseGeneric(json) as List<Object?>,
      );

  /// Create a flow, off.
  Future<Map<String, Object?>> create(
          {required String listId,
          required String name,
          required Map<String, Object?> trigger,
          bool? reentry,
          int? reentryDays,
          String? segmentId,
          String? audience,
          required List<Object?> steps}) =>
      _t.send(
        'POST',
        '/flows',
        body: bodyOf({
          'list_id': listId,
          'name': name,
          'trigger': trigger,
          'reentry': reentry,
          'reentry_days': reentryDays,
          'segment_id': segmentId,
          'audience': audience,
          'steps': steps
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// A flow with its steps and each email's sends.
  Future<Map<String, Object?>> get(String flowId) => _t.send(
        'GET',
        '/flows/${encodeComponent(flowId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Edit a flow, naming the revision it edits.
  Future<Map<String, Object?>> update(String flowId,
          {required int revision,
          String? name,
          Map<String, Object?>? trigger,
          bool? reentry,
          int? reentryDays,
          String? segmentId,
          String? audience,
          List<Object?>? steps}) =>
      _t.send(
        'PATCH',
        '/flows/${encodeComponent(flowId)}',
        body: bodyOf({
          'revision': revision,
          'name': name,
          'trigger': trigger,
          'reentry': reentry,
          'reentry_days': reentryDays,
          'segment_id': segmentId,
          'audience': audience,
          'steps': steps
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Copy a flow, off.
  Future<Map<String, Object?>> duplicate(String flowId) => _t.send(
        'POST',
        '/flows/${encodeComponent(flowId)}/duplicate',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Turn a flow on.
  Future<Map<String, Object?>> turnOn(String flowId) => _t.send(
        'POST',
        '/flows/${encodeComponent(flowId)}/turn-on',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Turn a flow off.
  Future<Map<String, Object?>> turnOff(String flowId) => _t.send(
        'POST',
        '/flows/${encodeComponent(flowId)}/turn-off',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Pause a flow, keeping every run where it is.
  Future<Map<String, Object?>> pause(String flowId) => _t.send(
        'POST',
        '/flows/${encodeComponent(flowId)}/pause',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Resume a paused flow.
  Future<Map<String, Object?>> resume(String flowId) => _t.send(
        'POST',
        '/flows/${encodeComponent(flowId)}/resume',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// End every run of a flow.
  Future<Map<String, Object?>> stop(String flowId) => _t.send(
        'POST',
        '/flows/${encodeComponent(flowId)}/stop',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Add contacts who already match.
  Future<Map<String, Object?>> backfill(String flowId,
          {required Map<String, Object?> scope, bool? dryRun}) =>
      _t.send(
        'POST',
        '/flows/${encodeComponent(flowId)}/backfill',
        body: bodyOf({'scope': scope, 'dry_run': dryRun}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Runs, each step's results and each split test's lanes.
  Future<Map<String, Object?>> report(String flowId) => _t.send(
        'GET',
        '/flows/${encodeComponent(flowId)}/report',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Render, check and test an email before it goes out.
class NewslettersResource {
  /// Creates the resource. Use [Prawnwire.newsletters].
  NewslettersResource(this._t);

  final Transport _t;

  /// Render an email as one reader gets it.
  Future<Map<String, Object?>> render(
          {String? campaignId,
          String? templateId,
          Map<String, Object?>? blocks,
          String? markup,
          String? html,
          String? subject,
          String? listId,
          Map<String, Object?>? contact,
          Map<String, Object?>? sample}) =>
      _t.send(
        'POST',
        '/newsletters/render',
        body: bodyOf({
          'campaign_id': campaignId,
          'template_id': templateId,
          'blocks': blocks,
          'markup': markup,
          'html': html,
          'subject': subject,
          'list_id': listId,
          'contact': wireKeys(contact),
          'sample': wireKeys(sample)
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Run the pre-send checks.
  Future<Map<String, Object?>> check(
          {String? campaignId,
          String? templateId,
          Map<String, Object?>? blocks,
          String? markup,
          String? html,
          String? subject,
          String? listId,
          String? kind}) =>
      _t.send(
        'POST',
        '/newsletters/check',
        body: bodyOf({
          'campaign_id': campaignId,
          'template_id': templateId,
          'blocks': blocks,
          'markup': markup,
          'html': html,
          'subject': subject,
          'list_id': listId,
          'kind': kind
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Send a test copy of a campaign to the team.
  Future<Map<String, Object?>> test(
          {required String campaignId, required List<Object?> recipients}) =>
      _t.send(
        'POST',
        '/newsletters/test',
        body: bodyOf(
            {'campaign_id': campaignId, 'recipients': wireKeys(recipients)}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Email themes.
class ThemesResource {
  /// Creates the resource. Use [Prawnwire.themes].
  ThemesResource(this._t);

  final Transport _t;

  /// List themes.
  Future<List<Object?>> list() => _t.send(
        'GET',
        '/themes',
        parse: (json) => parseGeneric(json) as List<Object?>,
      );

  /// Create a theme.
  Future<Map<String, Object?>> create(
          {required String name, required Map<String, Object?> style}) =>
      _t.send(
        'POST',
        '/themes',
        body: bodyOf({'name': name, 'style': style}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Change a theme and restyle the emails built with it.
  Future<Map<String, Object?>> update(String themeId,
          {String? name, Map<String, Object?>? style}) =>
      _t.send(
        'PATCH',
        '/themes/${encodeComponent(themeId)}',
        body: bodyOf({'name': name, 'style': style}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Delete a theme.
  Future<Map<String, Object?>> delete(String themeId) => _t.send(
        'DELETE',
        '/themes/${encodeComponent(themeId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Make a theme the one new emails start with.
  Future<Map<String, Object?>> setDefault(String themeId) => _t.send(
        'POST',
        '/themes/${encodeComponent(themeId)}/default',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Reusable blocks for emails.
class ComponentsResource {
  /// Creates the resource. Use [Prawnwire.components].
  ComponentsResource(this._t);

  final Transport _t;

  /// List components.
  Future<List<Object?>> list({String? folderId}) => _t.send(
        'GET',
        '/components',
        query: {'folder_id': folderId},
        parse: (json) => parseGeneric(json) as List<Object?>,
      );

  /// Create a component.
  Future<Map<String, Object?>> create(
          {required String name, required List<Object?> blocks}) =>
      _t.send(
        'POST',
        '/components',
        body: bodyOf({'name': name, 'blocks': blocks}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// A component and where it is used.
  Future<Map<String, Object?>> get(String componentId) => _t.send(
        'GET',
        '/components/${encodeComponent(componentId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Change a component and its unedited copies.
  Future<Map<String, Object?>> update(String componentId,
          {String? name,
          List<Object?>? blocks,
          bool? confirm,
          required int revision}) =>
      _t.send(
        'PATCH',
        '/components/${encodeComponent(componentId)}',
        body: bodyOf({
          'name': name,
          'blocks': blocks,
          'confirm': confirm,
          'revision': revision
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Delete a component.
  Future<Map<String, Object?>> delete(String componentId) => _t.send(
        'DELETE',
        '/components/${encodeComponent(componentId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Email footers.
class FootersResource {
  /// Creates the resource. Use [Prawnwire.footers].
  FootersResource(this._t);

  final Transport _t;

  /// List footers.
  Future<List<Object?>> list() => _t.send(
        'GET',
        '/footers',
        parse: (json) => parseGeneric(json) as List<Object?>,
      );

  /// Create a footer.
  Future<Map<String, Object?>> create(
          {required String name,
          String? placement,
          required List<Object?> listBlocks,
          required List<Object?> allBlocks}) =>
      _t.send(
        'POST',
        '/footers',
        body: bodyOf({
          'name': name,
          'placement': placement,
          'list_blocks': listBlocks,
          'all_blocks': allBlocks
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Change a footer and the emails that use it.
  Future<Map<String, Object?>> update(String footerId,
          {String? name,
          String? placement,
          List<Object?>? listBlocks,
          List<Object?>? allBlocks,
          required int revision}) =>
      _t.send(
        'PATCH',
        '/footers/${encodeComponent(footerId)}',
        body: bodyOf({
          'name': name,
          'placement': placement,
          'list_blocks': listBlocks,
          'all_blocks': allBlocks,
          'revision': revision
        }),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Delete a footer.
  Future<Map<String, Object?>> delete(String footerId) => _t.send(
        'DELETE',
        '/footers/${encodeComponent(footerId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Make a footer the organization's default.
  Future<Map<String, Object?>> setDefault(String footerId) => _t.send(
        'POST',
        '/footers/${encodeComponent(footerId)}/default',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// Images for emails.
class AssetsResource {
  /// Creates the resource. Use [Prawnwire.assets].
  AssetsResource(this._t);

  final Transport _t;

  /// Page the image library, newest first.
  Future<Map<String, Object?>> list({int? limit, int? offset}) => _t.send(
        'GET',
        '/assets',
        query: {'limit': limit, 'offset': offset},
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Upload an image, prepared for email.
  Future<Map<String, Object?>> upload(
          {required String name, required String alt, required String data}) =>
      _t.send(
        'POST',
        '/assets',
        body: bodyOf({'name': name, 'alt': alt, 'data': data}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Change an image's name or alt text.
  Future<Map<String, Object?>> update(String assetId,
          {String? name, String? alt}) =>
      _t.send(
        'PATCH',
        '/assets/${encodeComponent(assetId)}',
        body: bodyOf({'name': name, 'alt': alt}),
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );

  /// Remove an image from the library.
  Future<Map<String, Object?>> delete(String assetId) => _t.send(
        'DELETE',
        '/assets/${encodeComponent(assetId)}',
        parse: (json) => parseGeneric(json) as Map<String, Object?>,
      );
}

/// The addresses a list can send from.
class SendingAddressesResource {
  /// Creates the resource. Use [Prawnwire.sendingAddresses].
  SendingAddressesResource(this._t);

  final Transport _t;

  /// The addresses Prawnwire sends from.
  Future<List<Object?>> list() => _t.send(
        'GET',
        '/sending-addresses',
        parse: (json) => parseGeneric(json) as List<Object?>,
      );
}
