/// A decoded JSON object.
typedef Json = Map<String, Object?>;

/// Reads a JSON array into an unmodifiable list, reading each element with [read].
List<T> readList<T>(Object? value, T Function(Object? element) read) =>
    List<T>.unmodifiable((value as List<Object?>).map(read));

/// Reads a JSON object whose values are all strings into an unmodifiable map.
Map<String, String> readStringMap(Object? value) =>
    Map<String, String>.unmodifiable(
      (value as Json).map((key, entry) => MapEntry(key, entry as String)),
    );
