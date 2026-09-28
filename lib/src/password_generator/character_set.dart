/// [CharacterSet] defines alphabets used by the password generator.
class CharacterSet {
  /// Lowercase ASCII letters.
  static const String lowercase = 'abcdefghijklmnopqrstuvwxyz';

  /// Uppercase ASCII letters.
  static const String uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  /// ASCII decimal digits.
  static const String numbers = '0123456789';

  /// The 32 printable ASCII special characters.
  static const String special = r'''!"#$%&'()*+,-./:;<=>?@[\]^_`{|}~''';

  /// The SIP-2 alphabet, in the order used to encode checksum values.
  static const String sip2 = '!+-0123456789=@ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';

  /// Printable ASCII characters from `!` through `~`, inclusive.
  static const String ascii = r'''!"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_`abcdefghijklmnopqrstuvwxyz{|}~''';
}
