// lib/core/encryption/aes_encryption_service.dart

import 'package:encrypt/encrypt.dart' as encrypt;

/// A service responsible for AES-256 encryption and decryption.
/// This is a critical security component for protecting patient data at rest.
///
/// The key used for encryption is derived from the ASHA worker's PIN,
/// a device-specific ID, and a static app salt. The key is managed by the
/// AuthController and passed to this service, ensuring this service itself
-/// does not store any keys.
class AESEncryptionService {
  /// Encrypts a plaintext string using a provided key.
  ///
  /// @param plaintext The string to encrypt (e.g., patient name, visit notes).
  /// @param keyString A 32-character string to be used as the encryption key.
  /// @returns A Base64 encoded string representing the encrypted data.
  String encrypt(String plaintext, String keyString) {
    final key = encrypt.Key.fromUtf8(keyString);
    final iv = encrypt.IV.fromLength(16); // Initialization Vector
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encrypted = encrypter.encrypt(plaintext, iv: iv);
    // Prepend the IV to the encrypted text for use during decryption
    return '${iv.base64}:${encrypted.base64}';
  }

  /// Decrypts a Base64 encoded string using a provided key.
  ///
  /// @param ciphertext The Base64 string to decrypt, with the IV prepended.
  /// @param keyString A 32-character string that was used for encryption.
  /// @returns The original plaintext string.
  String decrypt(String ciphertext, String keyString) {
    try {
      final key = encrypt.Key.fromUtf8(keyString);
      final parts = ciphertext.split(':');
      final iv = encrypt.IV.fromBase64(parts[0]);
      final encryptedData = encrypt.Encrypted.fromBase64(parts[1]);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      return encrypter.decrypt(encryptedData, iv: iv);
    } catch (e) {
      // Handle potential decryption errors, e.g., wrong key
      print('Decryption failed: $e');
      return 'DECRYPTION_ERROR';
    }
  }
}