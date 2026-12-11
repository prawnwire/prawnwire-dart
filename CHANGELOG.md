# Changelog

## 0.1.0

First release.

- `Prawnwire` client with `emails`, `suppressions`, `contacts`, `lists`, `fields`, `tags`, `hooks`, `plans`, `domains`, `members`, `agentMailboxes` (with `messages` and `threads`) and `agentWebhooks`, and `me()`: all 46 operations of the API.
- Typed models for every answer. Unknown properties and unknown enum values are accepted.
- One error type, `PrawnwireException`, with `status`, `code`, `message` and `retryAfter`.
- `Webhooks.verifySignature` for the `Prawnwire-Signature` header.
- Uses only `package:http` and `package:crypto`, and imports `dart:io` nowhere but a conditionally imported file, so it compiles for the web too.
