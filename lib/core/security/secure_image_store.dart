import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

/// Where captured identity images are kept. Screens only see this interface.
abstract interface class SecureImageStore {
  Future<void> save(String name, Uint8List bytes);
  Future<Uint8List?> read(String name);
  Future<void> delete(String name);

  /// Removes every image and the encryption key.
  Future<void> deleteAll();
}

/// Encrypts every image with AES-256-GCM before it touches the disk.
/// The key is random, lives only in the platform secure storage (Android
/// Keystore, iOS Keychain), and is destroyed by [deleteAll]. Image bytes are
/// never logged.
class EncryptedImageStore implements SecureImageStore {
  EncryptedImageStore({
    required Future<Directory> Function() directory,
    FlutterSecureStorage? secureStorage,
  })  : _directory = directory,
        _storage = secureStorage ?? const FlutterSecureStorage();

  static const _keyName = 'wm_identity_image_key';
  static const _nonceLength = 12;
  static const _macLength = 16;

  final Future<Directory> Function() _directory;
  final FlutterSecureStorage _storage;
  final AesGcm _algorithm = AesGcm.with256bits();

  Future<SecretKey> _key() async {
    final stored = await _storage.read(key: _keyName);
    if (stored != null) return SecretKey(base64Decode(stored));
    final key = await _algorithm.newSecretKey();
    await _storage.write(
      key: _keyName,
      value: base64Encode(await key.extractBytes()),
    );
    return key;
  }

  Future<File> _file(String name) async {
    final dir = await _directory();
    return File('${dir.path}/$name.enc');
  }

  @override
  Future<void> save(String name, Uint8List bytes) async {
    final box = await _algorithm.encrypt(bytes, secretKey: await _key());
    final file = await _file(name);
    await file.parent.create(recursive: true);
    // nonce + ciphertext + auth tag in one file; no plaintext is written.
    await file.writeAsBytes(box.concatenation(), flush: true);
  }

  @override
  Future<Uint8List?> read(String name) async {
    final file = await _file(name);
    if (!await file.exists()) return null;
    final box = SecretBox.fromConcatenation(
      await file.readAsBytes(),
      nonceLength: _nonceLength,
      macLength: _macLength,
    );
    final clear = await _algorithm.decrypt(box, secretKey: await _key());
    return Uint8List.fromList(clear);
  }

  @override
  Future<void> delete(String name) async {
    final file = await _file(name);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> deleteAll() async {
    final dir = await _directory();
    if (await dir.exists()) await dir.delete(recursive: true);
    await _storage.delete(key: _keyName);
  }
}

final secureImageStoreProvider = Provider<SecureImageStore>((ref) {
  return EncryptedImageStore(
    directory: () async {
      final base = await getApplicationSupportDirectory();
      return Directory('${base.path}/wm_identity');
    },
  );
});
