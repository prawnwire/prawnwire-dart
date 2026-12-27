import 'json.dart';
import 'opt.dart';

/// The naming rules the Templates and Newsletters calls share (conformance README, 2.1): names are
/// camelCase here and snake_case or PascalCase on the wire, and a few keys carry user data or free
/// form documents whose own names are never touched.

/// Values under these keys keep their own names, nested keys included.
const _verbatim = {
  'fields', 'metadata', 'properties', 'templateModel', 'testRenderModel', //
  'suggestedTemplateModel', 'blocks', 'trigger', 'config', 'scope', 'criteria',
  'rule', 'style', 'listBlocks', 'allBlocks', 'goal', 'lanes', 'steps', 'lists',
  'event', 'email',
};

String _camel(String key) {
  if (RegExp(r'^[A-Z]').hasMatch(key)) {
    final lower = key[0].toLowerCase() + key.substring(1);
    return lower.endsWith('ID')
        ? '${lower.substring(0, lower.length - 2)}Id'
        : lower;
  }
  if (!key.contains('_')) return key;
  final parts = key.split('_');
  return parts.first +
      parts
          .skip(1)
          .map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1))
          .join();
}

String _snake(String key) =>
    key.replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

/// An answer with camelCase names. A body with `data` and nothing else is that `data`.
Object? parseGeneric(Object? json) {
  if (json is Map && json.length == 1 && json.containsKey('data')) {
    json = json['data'];
  }
  return _rename(json, _camel);
}

Object? _rename(Object? value, String Function(String) name) {
  if (value is List) return [for (final item in value) _rename(item, name)];
  if (value is! Map) return value;
  return {
    for (final entry in value.entries)
      name(entry.key as String): _verbatim.contains(_camel(entry.key as String))
          ? entry.value
          : _rename(entry.value, name),
  };
}

/// A value from the caller with snake_case names: the items of a batch, or an object that has
/// named properties.
Object? wireKeys(Object? value) => _rename(value, _snake);

/// The body of the arguments the caller gave: `null` is left out, `Opt` sends its value (`null`
/// included).
Json bodyOf(Map<String, Object?> entries) => {
      for (final entry in entries.entries)
        if (entry.value is Opt)
          entry.key: (entry.value as Opt).value
        else if (entry.value != null)
          entry.key: entry.value,
    };

/// Like [bodyOf], but no body at all when the caller gave nothing.
Json? bodyIfAny(Map<String, Object?> entries) {
  final body = bodyOf(entries);
  return body.isEmpty ? null : body;
}
