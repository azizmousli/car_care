import 'package:flutter_test/flutter_test.dart';
import 'package:projet_flutter/features/auth/data/auth_repository.dart';

void main() {
  test('le hash du mot de passe dépend du sel', () {
    const password = 'secret1';
    final firstSalt = PasswordHasher.newSalt();
    final secondSalt = PasswordHasher.newSalt();

    expect(
      PasswordHasher.hash(password, firstSalt),
      PasswordHasher.hash(password, firstSalt),
    );
    expect(
      PasswordHasher.hash(password, firstSalt) ==
          PasswordHasher.hash(password, secondSalt),
      isFalse,
    );
  });
}
