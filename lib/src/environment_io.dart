import 'dart:io' show Platform;

/// Reads an environment variable of the running process.
String? readEnvironment(String name) => Platform.environment[name];
