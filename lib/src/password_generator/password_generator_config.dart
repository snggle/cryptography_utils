import 'dart:math';

import 'package:cryptography_utils/src/password_generator/character_set.dart';
import 'package:cryptography_utils/src/password_generator/password_characters_config.dart';
import 'package:equatable/equatable.dart';

/// [PasswordGeneratorConfig] defines the alphabet and checksum policy for a [PasswordGenerator].
class PasswordGeneratorConfig extends Equatable {
  /// As per SNGGLE SIP-2 proposal, passwords with length of up to 20 characters (inclusive) have only 1 checksum character.
  static const int _maxLengthWithOneChecksumCharacter = 20;

  /// Whether generated passwords include a checksum suffix.
  final bool checksumEnabled;

  /// The custom character settings for Advanced, or `null` for ASCII and SIP-2.
  final PasswordCharactersConfig? passwordCharactersConfig;

  const PasswordGeneratorConfig._({required this.checksumEnabled, this.passwordCharactersConfig});

  /// Uses the 94 printable ASCII characters excluding spaces and disables the checksum.
  factory PasswordGeneratorConfig.ascii() {
    return const PasswordGeneratorConfig._(checksumEnabled: false);
  }

  /// Uses the 64-character SNGGLE SIP-2 alphabet and enables the checksum.
  factory PasswordGeneratorConfig.sip2() {
    return const PasswordGeneratorConfig._(checksumEnabled: true);
  }

  /// Uses the combined alphabet from [passwordCharactersConfig] and disables the checksum.
  factory PasswordGeneratorConfig.advanced(PasswordCharactersConfig passwordCharactersConfig) {
    return PasswordGeneratorConfig._(checksumEnabled: false, passwordCharactersConfig: passwordCharactersConfig);
  }

  /// The alphabet from which password characters are selected.
  String get allowedCharacters => passwordCharactersConfig?.allowedCharacters ?? (checksumEnabled ? CharacterSet.sip2 : CharacterSet.ascii);

  /// The number of characters in [allowedCharacters].
  int get allowedCharactersLength => allowedCharacters.length;

  /// The entropy in bits contributed by one uniformly drawn character.
  double get bitsPerCharacter {
    int characterCount = allowedCharactersLength;
    bool powerOfTwoBool = (characterCount & (characterCount - 1)) == 0;
    if (powerOfTwoBool) {
      return (characterCount.bitLength - 1).toDouble();
    }
    return log(characterCount) / ln2;
  }

  /// Returns the number of checksum characters for the total [passwordLength].
  /// Returns zero when checksums are disabled. SNGGLE SIP-2 uses one checksum character for total length of 20, and two checksum characters above it.
  int checksumCharactersForLength(int passwordLength) {
    if (checksumEnabled == false) {
      return 0;
    }
    return passwordLength <= _maxLengthWithOneChecksumCharacter ? 1 : 2;
  }

  /// Returns the shortest total password length (with checksum) that provides at least [targetEntropyBits] bits of entropy.
  /// The returned length includes checksum suffix. Only random characters contribute entropy.
  int minimumLengthForEntropy(int targetEntropyBits) {
    if (targetEntropyBits <= 0) {
      throw Exception('targetEntropyBits must be positive. Received: $targetEntropyBits.');
    }

    int randomCharacterCount = (targetEntropyBits / bitsPerCharacter).ceil();
    if (checksumEnabled == false) {
      return randomCharacterCount;
    }

    bool singleChecksumBool = randomCharacterCount < _maxLengthWithOneChecksumCharacter;
    int checksumCharacterCount = singleChecksumBool ? 1 : 2;
    int totalLength = randomCharacterCount + checksumCharacterCount;

    return totalLength;
  }

  @override
  List<Object?> get props => <Object?>[allowedCharacters, checksumEnabled, passwordCharactersConfig];
}
