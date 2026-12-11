import 'dart:typed_data';

import 'json.dart';
import 'models.dart';

/// The outcome of one message of `emails.sendBatch`. A refused message is a result, not an exception.
class BatchResult {
  /// Creates a result.
  const BatchResult({
    required this.ok,
    required this.errorCode,
    required this.message,
    this.to,
    this.submittedAt,
    this.messageId,
    this.messageStream,
    this.recipientResults,
  });

  /// Reads one element of the batch answer.
  factory BatchResult.fromJson(Json j) => BatchResult(
        ok: (j['ErrorCode'] as num).toInt() == 0,
        errorCode: (j['ErrorCode'] as num).toInt(),
        message: j['Message'] as String,
        to: j['To'] as String?,
        submittedAt: j['SubmittedAt'] as String?,
        messageId: j['MessageID'] as String?,
        messageStream: j['MessageStream'] as String?,
        recipientResults: j['RecipientResults'] == null
            ? null
            : readList(j['RecipientResults'],
                (e) => RecipientResult.fromJson(e as Json)),
      );

  /// True when the API accepted the message.
  final bool ok;

  /// `0` when accepted, else the API error code (`400`, `405`, `406`...).
  final int errorCode;

  /// A human readable status or reason.
  final String message;

  /// The recipients, for an accepted message.
  final String? to;

  /// When the message was accepted.
  final String? submittedAt;

  /// The message id, for an accepted message.
  final String? messageId;

  /// The stream a broadcast went out on.
  final String? messageStream;

  /// The outcome per recipient of a broadcast.
  final List<RecipientResult>? recipientResults;

  /// This value as JSON with the SDK's camelCase names. A property that is not set is left out.
  Json toJson() => {
        'ok': ok,
        if (to != null) 'to': to,
        if (submittedAt != null) 'submittedAt': submittedAt,
        if (messageId != null) 'messageId': messageId,
        'errorCode': errorCode,
        'message': message,
        if (messageStream != null) 'messageStream': messageStream,
        if (recipientResults != null)
          'recipientResults': [for (final r in recipientResults!) r.toJson()],
      };
}

/// The bytes of an attachment, with the type and file name the mailbox kept.
class AttachmentDownload {
  /// Creates a download.
  const AttachmentDownload(
      {required this.content, this.contentType, this.filename});

  /// The file content.
  final Uint8List content;

  /// The `Content-Type` of the file, or `null` when the API sent none.
  final String? contentType;

  /// The file name from `Content-Disposition`, or `null` when the API sent none.
  final String? filename;
}
