import 'dart:io';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_argon2/serverpod_argon2.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';

class AccountEndpoint extends Endpoint {
  Future<bool> register(
    Session session,
    String name,
    String email,
    String password,
  ) async {
    final cleanEmail = email.trim().toLowerCase();

    // Reserved exclusively for internally managed demo accounts.
    if (cleanEmail.endsWith('@civiclens.invalid')) {
      return false;
    }

    if (name.trim().isEmpty || cleanEmail.isEmpty || password.length < 8) {
      throw ArgumentError(
        'Name, email and a password of at least 8 characters are required.',
      );
    }

    final existing = await UserAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(cleanEmail),
    );

    if (existing != null) return false;

    final argon2 = await Argon2.load();
    final passwordHash = argon2.hash(password);

    return session.db.transaction((transaction) async {
      final duplicate = await UserAccount.db.findFirstRow(
        session,
        where: (t) => t.email.equals(cleanEmail),
        transaction: transaction,
      );

      if (duplicate != null) return false;

      final authUser = await AuthServices.instance.authUsers.create(
        session,
        transaction: transaction,
      );

      await UserAccount.db.insertRow(
        session,
        UserAccount(
          name: name.trim(),
          email: cleanEmail,
          passwordHash: passwordHash,
          createdAt: DateTime.now().toUtc(),
          role: 'citizen',
          authUserId: authUser.id,
        ),
        transaction: transaction,
      );

      return true;
    });
  }

  Future<AuthSuccess?> login(
    Session session,
    String email,
    String password,
  ) async {
    final cleanEmail = email.trim().toLowerCase();

    final account = await UserAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(cleanEmail),
    );

    if (account == null) return null;

    final argon2 = await Argon2.load();

    if (!argon2.verify(password, account.passwordHash)) {
      return null;
    }

    return session.db.transaction((transaction) async {
      final lockedAccount = await UserAccount.db.findById(
        session,
        account.id!,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );

      if (lockedAccount == null) {
        return null;
      }

      var authUserId = lockedAccount.authUserId;

      // Safely link accounts created before the RBAC migration.
      if (authUserId == null) {
        final authUser = await AuthServices.instance.authUsers.create(
          session,
          transaction: transaction,
        );

        authUserId = authUser.id;
        lockedAccount.authUserId = authUserId;

        await UserAccount.db.updateRow(
          session,
          lockedAccount,
          transaction: transaction,
        );
      }

      return AuthServices.instance.tokenManager.issueToken(
        session,
        authUserId: authUserId,
        method: 'civiclens_password',
        transaction: transaction,
      );
    });
  }

  Future<AuthSuccess?> demoLogin(
    Session session,
    String role,
  ) async {
    if (session.serverpod.runMode != 'development') {
      throw StateError('Demo login is disabled.');
    }

    if (Platform.environment['CIVICLENS_DEMO_ENABLED'] != 'true') {
      throw StateError('Demo login is disabled.');
    }

    if (role != 'citizen' && role != 'admin') {
      throw ArgumentError('Invalid demo role.');
    }

    final roleSwitch = role == 'admin'
        ? 'CIVICLENS_ADMIN_DEMO_ENABLED'
        : 'CIVICLENS_CITIZEN_DEMO_ENABLED';

    if (Platform.environment[roleSwitch] != 'true') {
      return null;
    }

    final email = role == 'admin'
        ? 'demo-admin@civiclens.invalid'
        : 'demo-citizen@civiclens.invalid';

    return session.db.transaction((transaction) async {
      var account = await UserAccount.db.findFirstRow(
        session,
        where: (t) => t.email.equals(email),
        transaction: transaction,
      );

      if (account == null) {
        final authUser = await AuthServices.instance.authUsers.create(
          session,
          transaction: transaction,
        );

        account = await UserAccount.db.insertRow(
          session,
          UserAccount(
            name: role == 'admin' ? 'Demo Authority' : 'Demo Citizen',
            email: email,
            passwordHash: 'DEMO_LOGIN_ONLY',
            createdAt: DateTime.now().toUtc(),
            role: role,
            authUserId: authUser.id,
          ),
          transaction: transaction,
        );
      }

      if (account.role != role ||
          account.authUserId == null ||
          account.passwordHash != 'DEMO_LOGIN_ONLY') {
        throw StateError('Invalid demo account configuration.');
      }

      return AuthServices.instance.tokenManager.issueToken(
        session,
        authUserId: account.authUserId!,
        method: 'civiclens_demo',
        transaction: transaction,
      );
    });
  }

  Future<bool> isDemoCitizen(Session session) async {
    final authentication = session.authenticated;

    if (authentication == null) {
      throw StateError('Authentication required.');
    }

    final authUserId = UuidValue.fromString(
      authentication.userIdentifier,
    );

    final account = await UserAccount.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(authUserId),
    );

    return account != null &&
        account.role == 'citizen' &&
        account.email == 'demo-citizen@civiclens.invalid' &&
        account.passwordHash == 'DEMO_LOGIN_ONLY';
  }

  Future<String> getRole(Session session) async {
    final authentication = session.authenticated;

    if (authentication == null) {
      throw StateError('Authentication required.');
    }

    final authUserId = UuidValue.fromString(
      authentication.userIdentifier,
    );

    final account = await UserAccount.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(authUserId),
    );

    if (account == null) {
      throw StateError('Account not found.');
    }

    return account.role;
  }
}
