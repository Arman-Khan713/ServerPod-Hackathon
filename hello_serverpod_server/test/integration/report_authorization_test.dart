import 'package:hello_serverpod_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('CivicLens report authorization', (
    sessionBuilder,
    endpoints,
  ) {
    const demoMarker = 'DEMO_LOGIN_ONLY';

    Future<UserAccount> createAccount(
      String name,
      String email,
      String role,
      bool demo,
    ) async {
      return UserAccount.db.insertRow(
        sessionBuilder.build(),
        UserAccount(
          name: name,
          email: email,
          passwordHash: demo ? demoMarker : 'TEST_ONLY_HASH',
          role: role,
          createdAt: DateTime.now().toUtc(),
          authUserId: const Uuid().v4obj(),
        ),
      );
    }

    TestSessionBuilder loginAs(UserAccount account) {
      return sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          account.authUserId!.toString(),
          <Scope>{},
        ),
      );
    }

    Future<Report> seedReport(
      String title,
      bool isDemo,
    ) async {
      return Report.db.insertRow(
        sessionBuilder.build(),
        Report(
          title: title,
          description: 'Authorization test report',
          category: 'Roads',
          location: 'Indore',
          status: 'Pending',
          isDemo: isDemo,
          createdAt: DateTime.now().toUtc(),
          latitude: 22.7196,
          longitude: 75.8577,
        ),
      );
    }

    test('Unauthenticated user cannot create report', () async {
      await expectLater(
        endpoints.report.createReport(
          sessionBuilder,
          'Unauthorized',
          'Should be rejected',
          'Roads',
          'Indore',
          null,
          null,
          null,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Citizen cannot list all reports', () async {
      final citizen = await createAccount(
        'Citizen',
        'citizen@test.invalid',
        'citizen',
        false,
      );

      await expectLater(
        endpoints.report.getReports(loginAs(citizen)),
        throwsA(isA<StateError>()),
      );
    });

    test('Citizen cannot update report status', () async {
      final citizen = await createAccount(
        'Citizen',
        'citizen@test.invalid',
        'citizen',
        false,
      );

      final report = await seedReport('Protected report', false);

      await expectLater(
        endpoints.report.updateStatus(
          loginAs(citizen),
          report.id!,
          'Resolved',
        ),
        throwsA(isA<StateError>()),
      );

      final unchanged = await Report.db.findById(
        sessionBuilder.build(),
        report.id!,
      );

      expect(unchanged!.status, 'Pending');
    });

    test('Demo admin cannot modify genuine reports', () async {
      final admin = await createAccount(
        'Demo Authority',
        'demo-admin@civiclens.invalid',
        'admin',
        true,
      );

      final report = await seedReport('Genuine report', false);

      await expectLater(
        endpoints.report.updateStatus(
          loginAs(admin),
          report.id!,
          'Resolved',
        ),
        throwsA(isA<StateError>()),
      );

      final unchanged = await Report.db.findById(
        sessionBuilder.build(),
        report.id!,
      );

      expect(unchanged!.status, 'Pending');
    });

    test('Demo admin sees only demo reports', () async {
      final admin = await createAccount(
        'Demo Authority',
        'demo-admin@civiclens.invalid',
        'admin',
        true,
      );

      await seedReport('Demo report', true);
      await seedReport('Genuine report', false);

      final reports = await endpoints.report.getReports(
        loginAs(admin),
      );

      expect(reports, hasLength(1));
      expect(reports.single.isDemo, isTrue);
      expect(reports.single.title, 'Demo report');
    });

    test('Demo citizen sees only nearby demo reports', () async {
      final citizen = await createAccount(
        'Demo Citizen',
        'demo-citizen@civiclens.invalid',
        'citizen',
        true,
      );

      await seedReport('Nearby demo report', true);
      await seedReport('Nearby genuine report', false);

      final reports = await endpoints.report.getNearbyReports(
        loginAs(citizen),
        22.7196,
        75.8577,
      );

      expect(reports, hasLength(1));
      expect(reports.single.isDemo, isTrue);
      expect(reports.single.title, 'Nearby demo report');
    });

    test('Genuine admin sees demo and genuine reports', () async {
      final admin = await createAccount(
        'Authority',
        'authority@test.invalid',
        'admin',
        false,
      );

      await seedReport('Demo report', true);
      await seedReport('Genuine report', false);

      final reports = await endpoints.report.getReports(
        loginAs(admin),
      );

      expect(reports, hasLength(2));
      expect(reports.map((r) => r.isDemo).toSet(), {true, false});
    });
  }, ephemeralDatabase: true);
}
