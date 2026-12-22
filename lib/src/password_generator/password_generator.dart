import 'dart:convert';
import 'dart:math';

import 'package:cryptography_utils/src/hash/sha/sha256/sha256.dart';
import 'package:cryptography_utils/src/password_generator/character_set.dart';
import 'package:cryptography_utils/src/password_generator/password.dart';
import 'package:cryptography_utils/src/password_generator/password_characters_config.dart';
import 'package:cryptography_utils/src/password_generator/password_generator_config.dart';
import 'package:equatable/equatable.dart';

/// [PasswordGenerator] generates a password using the alphabet and checksum settings in [passwordGeneratorConfig].
class PasswordGenerator extends Equatable {
  static const int _bitsPerChecksumCharacter = 6;
  static const int _byteBitLength = 8;
  static const int _checksumCharacterMask = 0x3f;
  static const int _hashWindowBitLength = 16;

  /// The alphabet and checksum settings used by [generate].
  final PasswordGeneratorConfig passwordGeneratorConfig;

  /// Creates a generator with the supplied [passwordGeneratorConfig].
  const PasswordGenerator(this.passwordGeneratorConfig);

  /// Creates a generator that uses the 94 printable ASCII characters excluding spaces.
  PasswordGenerator.ascii() : this(PasswordGeneratorConfig.ascii());

  /// Creates a generator that uses the 64-character SIP-2 alphabet and appends a checksum.
  PasswordGenerator.sip2() : this(PasswordGeneratorConfig.sip2());

  /// Creates a generator using the character categories enabled in [settings].
  PasswordGenerator.advanced(PasswordCharactersConfig settings) : this(PasswordGeneratorConfig.advanced(settings));

  /// Generates a [Password] with [passwordLength] total characters, including any checksum suffix.
  ///
  /// SIP-2 derives the suffix from the first six or twelve bits of the SHA-256 digest of the random text.
  ///
  /// Throws [ArgumentError] for lengths below two with checksums enabled or below one with checksums disabled.
  Password generate(int passwordLength, {List<int>? additionalEntropy}) {
    int minPasswordLength = passwordGeneratorConfig.checksumEnabled ? 2 : 1;
    if (passwordLength < minPasswordLength) {
      throw ArgumentError('Invalid password length: $passwordLength. It should never be lower than $minPasswordLength');
    }

    int checksumCharacterCount = passwordGeneratorConfig.checksumCharactersForLength(passwordLength);
    int randomCharacterCount = passwordLength - checksumCharacterCount;
    String randomPassword = _generateRandomPassword(randomCharacterCount, additionalEntropy);
    String checksumString = passwordGeneratorConfig.checksumEnabled ? _generateChecksum(randomPassword, checksumCharacterCount) : '';
    String password = '$randomPassword$checksumString';

    return Password(
      password: password,
      randomCharacterCount: randomCharacterCount,
      checksumCharacterCount: checksumCharacterCount,
      passwordGeneratorConfig: passwordGeneratorConfig,
    );
  }

  static String _generateChecksum(String randomPassword, int checksumCharacterCount) {
    List<int> hashBytes = Sha256().convert(utf8.encode(randomPassword)).byteList;
    StringBuffer checksumStringBuffer = StringBuffer();

    for (int checksumCharacterIndex = 0; checksumCharacterIndex < checksumCharacterCount; checksumCharacterIndex++) {
      int checksumCharacterValue = _readSixBitValue(hashBytes, checksumCharacterIndex);
      checksumStringBuffer.write(CharacterSet.sip2[checksumCharacterValue]);
    }

    return checksumStringBuffer.toString();
  }

  String _generateRandomPassword(int randomCharacterCount, List<int>? additionalEntropy) {
    StringBuffer passwordStringBuffer = StringBuffer();
    String characterSet = passwordGeneratorConfig.allowedCharacters;
    Random random = Random.secure();
    List<int> offsets = additionalEntropy ?? const <int>[];
    int offsetIndex = 0;

    for (int characterIndex = 0; characterIndex < randomCharacterCount; characterIndex++) {
      bool blockExhaustedBool = offsets.isNotEmpty && offsetIndex == offsets.length;
      if (blockExhaustedBool) {
        offsets = Sha256().convert(offsets).byteList;
        offsetIndex = 0;
      }

      // Rotating a uniform draw preserves its distribution for any alphabet size.
      int offset = offsets.isEmpty ? 0 : offsets[offsetIndex++];
      int index = (random.nextInt(characterSet.length) + offset) % characterSet.length;
      passwordStringBuffer.write(characterSet[index]);
    }

    return passwordStringBuffer.toString();
  }

  static int _readSixBitValue(List<int> bytes, int checksumCharacterIndex) {
    int bitOffset = checksumCharacterIndex * _bitsPerChecksumCharacter;
    int byteOffset = bitOffset ~/ _byteBitLength;
    int bitOffsetInWindow = bitOffset - (byteOffset * _byteBitLength);
    int hashWindow = (bytes[byteOffset] << _byteBitLength) | bytes[byteOffset + 1];
    int rightShift = _hashWindowBitLength - bitOffsetInWindow - _bitsPerChecksumCharacter;

    return (hashWindow >> rightShift) & _checksumCharacterMask;
  }

  @override
  List<Object?> get props => <Object?>[passwordGeneratorConfig];
}
