
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_argon2/serverpod_argon2.dart';

import '../generated/protocol.dart';

class AccountEndpoint extends Endpoint {
  Future<bool> register(
    Session session,
    String name,
    String email,
    String password,
  ) async {
    final cleanEmail = email.trim().toLowerCase();

    if (name.trim().isEmpty ||
        cleanEmail.isEmpty ||
        password.length < 8) {
      throw ArgumentError('Enter valid details. Password must be at least 8 characters.');
    }

    final existing = await UserAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(cleanEmail),
    );

    if (existing != null) {
      return false;
    }

    final argon2 = await Argon2.load();
    final passwordHash = argon2.hash(password);

    await UserAccount.db.insertRow(
      session,
      UserAccount(
        name: name.trim(),
        email: cleanEmail,
        passwordHash: passwordHash,
        createdAt: DateTime.now().toUtc(),
      ),
    );

    return true;
  }

  Future<bool> login(
    Session session,
    String email,
    String password,
  ) async {
    final cleanEmail = email.trim().toLowerCase();

    final account = await UserAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(cleanEmail),
    );

    if (account == null) {
      return false;
    }

    final argon2 = await Argon2.load();

    return argon2.verify(password, account.passwordHash);
  }
}
