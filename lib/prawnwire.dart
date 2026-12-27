/// The official Dart client for the Prawnwire email API.
///
/// Create a [Prawnwire] client with your API key and call its resources, for example
/// `client.emails.send(...)`. Every failure is a [PrawnwireException]. [Webhooks] verifies the
/// signature of the events Prawnwire posts to your server.
library;

export 'src/client.dart' show Prawnwire;
export 'src/exception.dart' show PrawnwireException;
export 'src/inputs.dart';
export 'src/json.dart' show Json;
export 'src/models.dart';
export 'src/newsletters.dart';
export 'src/opt.dart' show Opt;
export 'src/resources.dart';
export 'src/results.dart';
export 'src/transport.dart' show defaultBaseUrl, defaultTimeout;
export 'src/webhooks.dart' show Webhooks;
