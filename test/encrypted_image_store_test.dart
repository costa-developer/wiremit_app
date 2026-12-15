import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/security/secure_image_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late EncryptedImageStore store;
  final secret = Uint8List.fromList(utf8.encode('PASSPORT-IMAGE-BYTES-1234567890'));

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    dir = await Directory.systemTemp.createTemp('wm_identity_test');
    store = EncryptedImageStore(directory: () async => dir);
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('reads back exactly what was saved', () async {
    await store.save('document', secret);
    expect(await store.read('document'), secret);
  });

  test('the file on disk does not contain the plain image bytes', () async {
    await store.save('document', secret);
    final raw = await File('${dir.path}/document.enc').readAsBytes();
    expect(latin1.decode(raw).contains('PASSPORT-IMAGE-BYTES'), isFalse);
    // nonce (12) + ciphertext + auth tag (16)
    expect(raw.length, secret.length + 12 + 16);
  });

  test('reading a missing image returns null', () async {
    expect(await store.read('selfie'), isNull);
  });

  test('delete removes one image and keeps the other', () async {
    await store.save('document', secret);
    await store.save('selfie', secret);
    await store.delete('document');
    expect(await store.read('document'), isNull);
    expect(await store.read('selfie'), secret);
  });

  test('deleteAll removes every image', () async {
    await store.save('document', secret);
    await store.save('selfie', secret);
    await store.deleteAll();
    expect(await store.read('document'), isNull);
    expect(await store.read('selfie'), isNull);
  });
}
