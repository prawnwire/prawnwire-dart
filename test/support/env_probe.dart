import 'package:prawnwire/prawnwire.dart';

/// Builds a client from the real process environment and says what happened.
void main() {
  try {
    Prawnwire();
    print('ok');
  } on PrawnwireException catch (error) {
    print(error.code);
  }
}
