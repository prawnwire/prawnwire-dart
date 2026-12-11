/// Tells "not given" from "given as `null`" where the API treats them differently.
///
/// A parameter of type `Opt<String?>?` has three states: `null` means leave it out, `Opt(null)`
/// sends an explicit JSON `null`, and `Opt('x')` sends a value. In an answer the same type says
/// whether a property was there at all.
class Opt<T> {
  /// Wraps [value], which may be `null`.
  const Opt(this.value);

  /// The wrapped value.
  final T value;
}
