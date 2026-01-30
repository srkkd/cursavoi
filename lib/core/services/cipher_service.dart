import 'package:encrypt/encrypt.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'dart:convert';
import 'dart:typed_data';

class CipherService {
  late final Key _key;
  late final IV _iv;
  late final Encrypter _encrypter;

  CipherService() {
    // Hardcoded key for this coursework (normally use env var or secure storage)
    // Key length must be 32 chars for AES-256
    const keyString = 'Sisembaev7Sisembaev7Sisembaev777'; 
    _key = Key.fromUtf8(keyString);
    _iv = IV.fromLength(16);
    _encrypter = Encrypter(AES(_key));
  }

  String encrypt(String plainText) {
    if (plainText.isEmpty) return plainText;
    return _encrypter.encrypt(plainText, iv: _iv).base64;
  }

  String decrypt(String encryptedText) {
    if (encryptedText.isEmpty) return encryptedText;
    try {
      return _encrypter.decrypt64(encryptedText, iv: _iv);
    } catch (e) {
      // Return raw if decryption fails (e.g. legacy data or wrong key)
      return encryptedText;
    }
  }

  // Password utilities for per-note locking
  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = crypto.sha256.convert(bytes);
    return digest.toString();
  }

  Encrypter _encrypterForPassword(String password) {
    // Derive 32-byte key from password using SHA-256
    final digest = crypto.sha256.convert(utf8.encode(password));
    final key = Key(Uint8List.fromList(digest.bytes));
    return Encrypter(AES(key));
  }

  String encryptWithPassword(String plainText, String password) {
    if (plainText.isEmpty) return plainText;
    final enc = _encrypterForPassword(password);
    return enc.encrypt(plainText, iv: _iv).base64;
  }

  String decryptWithPassword(String encryptedText, String password) {
    if (encryptedText.isEmpty) return encryptedText;
    try {
      final enc = _encrypterForPassword(password);
      return enc.decrypt64(encryptedText, iv: _iv);
    } catch (e) {
      return encryptedText;
    }
  }
}
