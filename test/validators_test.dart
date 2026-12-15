import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/validation/validators.dart';

void main() {
  group('Validators.otp', () {
    test('accepts six digits', () => expect(Validators.otp('481516'), isNull));
    test('rejects empty', () => expect(Validators.otp(''), isNotNull));
    test('rejects letters', () => expect(Validators.otp('48a516'), isNotNull));
    test('rejects short codes', () => expect(Validators.otp('4815'), isNotNull));
    test('rejects long codes', () => expect(Validators.otp('4815161'), isNotNull));
  });

  group('Validators.identityFile', () {
    test('accepts jpg, png and pdf', () {
      expect(Validators.identityFile(name: 'id.jpg', sizeBytes: 1000), isNull);
      expect(Validators.identityFile(name: 'ID.PNG', sizeBytes: 1000), isNull);
      expect(Validators.identityFile(name: 'p.pdf', sizeBytes: 1000), isNull);
    });

    test('rejects other types', () {
      expect(Validators.identityFile(name: 'id.gif', sizeBytes: 1000), isNotNull);
      expect(Validators.identityFile(name: 'noextension', sizeBytes: 1000), isNotNull);
    });

    test('allows exactly 5 MB and rejects anything bigger', () {
      const limit = Validators.maxIdentityFileBytes;
      expect(Validators.identityFile(name: 'a.jpg', sizeBytes: limit), isNull);
      expect(Validators.identityFile(name: 'a.jpg', sizeBytes: limit + 1), isNotNull);
    });

    test('rejects empty files', () {
      expect(Validators.identityFile(name: 'a.jpg', sizeBytes: 0), isNotNull);
    });
  });
}
