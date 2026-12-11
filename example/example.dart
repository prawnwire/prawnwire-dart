import 'package:prawnwire/prawnwire.dart';

/// Sends an email, then makes a throwaway mailbox. Set PRAWNWIRE_API_KEY first.
Future<void> main() async {
  final client = Prawnwire();
  try {
    final sent = await client.emails.send(
      from: 'Ada <ada@example.com>',
      to: ['grace@example.org'],
      subject: 'Welcome',
      text: 'Hi Grace, welcome aboard.',
    );
    print('Accepted ${sent.messageId} at ${sent.submittedAt}');

    final mailbox = await client.agentMailboxes.create(
      localPart: 'walk-3',
      domain: 'example.com',
      name: 'Sign-up walk 3',
      kind: MailboxKind.throwaway,
      expiresIn: 3600,
    );
    print('Mailbox ${mailbox.address} is ${mailbox.status}');
  } on PrawnwireException catch (error) {
    print('Failed: ${error.status} ${error.code} ${error.message}');
  } finally {
    client.close();
  }
}
