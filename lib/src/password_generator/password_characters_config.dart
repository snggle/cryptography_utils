import 'package:cryptography_utils/src/password_generator/character_set.dart';
import 'package:equatable/equatable.dart';

/// [PasswordCharactersConfig] selects the character categories for a custom password alphabet.
class PasswordCharactersConfig extends Equatable {
  /// Whether to include lowercase ASCII letters.
  final bool lowercase;

  /// Whether to include uppercase ASCII letters.
  final bool uppercase;

  /// Whether to include ASCII decimal digits.
  final bool numbers;

  /// Whether to include the 32 printable ASCII special characters.
  final bool special;

  PasswordCharactersConfig({
    this.lowercase = true,
    this.uppercase = true,
    this.numbers = true,
    this.special = true,
  }) {
    if (lowercase == false && uppercase == false && numbers == false && special == false) {
      throw ArgumentError('At least one character category must be enabled.');
    }
  }

  /// The combined alphabet, or a list of allowed characters, based on [CharacterSet] options selected in [PasswordCharactersConfig].
  String get allowedCharacters {
    return <String>[
      if (lowercase) CharacterSet.lowercase,
      if (uppercase) CharacterSet.uppercase,
      if (numbers) CharacterSet.numbers,
      if (special) CharacterSet.special,
    ].join();
  }

  /// The number of characters in [allowedCharacters].
  int get allowedCharactersLength => allowedCharacters.length;

  PasswordCharactersConfig copyWith({
    bool? lowercase,
    bool? uppercase,
    bool? numbers,
    bool? special,
  }) {
    return PasswordCharactersConfig(
      lowercase: lowercase ?? this.lowercase,
      uppercase: uppercase ?? this.uppercase,
      numbers: numbers ?? this.numbers,
      special: special ?? this.special,
    );
  }

  @override
  List<Object?> get props => <Object?>[lowercase, uppercase, numbers, special];
}
