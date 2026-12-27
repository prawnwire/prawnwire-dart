# Changelog

## 0.2.0

Every change is additive, except that a `Contact` now has `userId` and `language`. The conformance suite is now 267 cases.

- Sending with templates: `emails.sendWithTemplate` and `emails.sendBatchWithTemplates`, with `TemplateMessage`.
- `templates.list`, `create`, `get`, `edit`, `delete`, `stats` and `validate`.
- `events`, `segments`, `forms`, `goals`, `folders`, `campaigns`, `flows`, `newsletters`, `themes`, `footers`, `components`, `assets` and
  `sendingAddresses` resources, `lists.get`, `create`, `update`, `delete` and `setFooter`, `fields.create` and `delete`,
  `contacts.batch`, `delete`, `suppression` and `suppressionRemove`, and `suppressions.settings` and `updateSettings`.
- Contacts are found by `userId`: `contacts.upsert` takes `userId`, `language` and `subscribed`, and `contacts.list`, `addTag` and
  `removeTag` take `userId`.

## 0.1.0

First release.

- `Prawnwire` client with `emails`, `suppressions`, `contacts`, `lists`, `fields`, `tags`, `hooks`, `plans`, `domains`, `members`, `agentMailboxes` (with `messages` and `threads`) and `agentWebhooks`, and `me()`: all 46 operations of the API.
- Typed models for every answer. Unknown properties and unknown enum values are accepted.
- One error type, `PrawnwireException`, with `status`, `code`, `message` and `retryAfter`.
- `Webhooks.verifySignature` for the `Prawnwire-Signature` header.
- Uses only `package:http` and `package:crypto`, and imports `dart:io` nowhere but a conditionally imported file, so it compiles for the web too.
