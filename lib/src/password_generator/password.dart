import 'package:cryptography_utils/src/password_generator/password_generator_config.dart';
import 'package:equatable/equatable.dart';

/// [Password] stores details of a generated password and its configuration.
class Password extends Equatable {
  /// The generated password in plaintext, including any checksum (if exists).
  final String password;

  /// The number of random characters in the password (checksum NOT included).
  final int randomCharacterCount;

  /// The number of characters in the checksum (if exists).
  final int checksumCharacterCount;

  /// The Password Generator configuration used to generate the [password].
  final PasswordGeneratorConfig passwordGeneratorConfig;

  const Password({
    required this.password,
    required this.passwordGeneratorConfig,
    required this.randomCharacterCount,
    required this.checksumCharacterCount,
  });

  /// The entropy in bits, calculated from [randomCharacterCount] and the configured bits per character.
  /// Checksum characters contribute zero bits of entropy.
  double get entropy => randomCharacterCount * passwordGeneratorConfig.bitsPerCharacter;

  @override
  List<Object?> get props => <Object?>[password, randomCharacterCount, checksumCharacterCount, passwordGeneratorConfig];
}
