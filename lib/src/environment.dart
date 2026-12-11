// The conditional export keeps `dart:io` out of the library on platforms that have none, such as the web.
export 'environment_stub.dart' if (dart.library.io) 'environment_io.dart';
