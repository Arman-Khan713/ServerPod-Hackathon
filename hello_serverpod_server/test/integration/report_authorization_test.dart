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

    test('New demo reports appear for citizen and authority', () async {
      final citizen = await createAccount(
        'Demo Citizen',
        'demo-citizen@civiclens.invalid',
        'citizen',
        true,
      );

      final admin = await createAccount(
        'Demo Authority',
        'demo-admin@civiclens.invalid',
        'admin',
        true,
      );

      final created = await endpoints.report.createReport(
        loginAs(citizen),
        'New demo pothole',
        'Freshly submitted report',
        'Roads',
        'Outside Indore',
        null,
        26.2165554,
        78.1459996,
      );

      final withoutGps = await endpoints.report.createReport(
        loginAs(citizen),
        'New demo report without GPS',
        'Report without coordinates',
        'Roads',
        'Test location',
        null,
        null,
        null,
      );

      final genuine = await seedReport('Private genuine report', false);

      final citizenReports = await endpoints.report.getNearbyReports(
        loginAs(citizen),
        22.7196,
        75.8577,
      );

      final adminReports = await endpoints.report.getReports(
        loginAs(admin),
      );

      final expectedIds = {created.id, withoutGps.id};

      expect(created.isDemo, isTrue);
      expect(withoutGps.isDemo, isTrue);

      expect(
        citizenReports.map((r) => r.id).toSet(),
        expectedIds,
      );

      expect(
        adminReports.map((r) => r.id).toSet(),
        expectedIds,
      );

      expect(
        citizenReports.any((r) => r.id == genuine.id),
        isFalse,
      );

      expect(
        adminReports.any((r) => r.id == genuine.id),
        isFalse,
      );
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

    Future<Report> seedPhotoReport(
      String title,
      bool isDemo,
    ) async {
      return Report.db.insertRow(
        sessionBuilder.build(),
        Report(
          title: title,
          description: 'Photo authorization test',
          category: 'Roads',
          location: 'Indore',
          status: 'Pending',
          isDemo: isDemo,
          createdAt: DateTime.now().toUtc(),
          photoBase64: 'TEST_PHOTO_DATA',
          latitude: 22.7196,
          longitude: 75.8577,
        ),
      );
    }

    test('Demo authority receives existing inline photo', () async {
      final admin = await createAccount(
        'Demo Admin',
        'demo-admin@civiclens.invalid',
        'admin',
        true,
      );

      await seedPhotoReport('Existing demo evidence', true);

      final reports = await endpoints.report.getReports(
        loginAs(admin),
      );

      final report = reports.singleWhere(
        (r) => r.title == 'Existing demo evidence',
      );

      expect(report.photoBase64, 'TEST_PHOTO_DATA');
    });

    test('Demo citizen receives nearby existing inline photo', () async {
      final citizen = await createAccount(
        'Demo Citizen',
        'demo-citizen@civiclens.invalid',
        'citizen',
        true,
      );

      await seedPhotoReport('Nearby demo evidence', true);

      final reports = await endpoints.report.getNearbyReports(
        loginAs(citizen),
        22.7196,
        75.8577,
      );

      final report = reports.singleWhere(
        (r) => r.title == 'Nearby demo evidence',
      );

      expect(report.photoBase64, 'TEST_PHOTO_DATA');
    });

    test('Unauthenticated user cannot access photo', () async {
      final report = await seedPhotoReport('Protected', false);

      await expectLater(
        endpoints.report.getReportPhoto(
          sessionBuilder,
          report.id!,
          null,
          null,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Demo admin can access demo photo', () async {
      final admin = await createAccount(
        'Demo Authority',
        'demo-admin@civiclens.invalid',
        'admin',
        true,
      );

      final report = await seedPhotoReport('Demo', true);

      final photo = await endpoints.report.getReportPhoto(
        loginAs(admin),
        report.id!,
        null,
        null,
      );

      expect(photo, 'TEST_PHOTO_DATA');
    });

    test('Demo admin cannot access genuine photo', () async {
      final admin = await createAccount(
        'Demo Authority',
        'demo-admin@civiclens.invalid',
        'admin',
        true,
      );

      final report = await seedPhotoReport('Genuine', false);

      await expectLater(
        endpoints.report.getReportPhoto(
          loginAs(admin),
          report.id!,
          null,
          null,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Genuine admin can access genuine photo', () async {
      final admin = await createAccount(
        'Authority',
        'authority@test.invalid',
        'admin',
        false,
      );

      final report = await seedPhotoReport('Genuine', false);

      final photo = await endpoints.report.getReportPhoto(
        loginAs(admin),
        report.id!,
        null,
        null,
      );

      expect(photo, 'TEST_PHOTO_DATA');
    });

    test('Demo citizen can access nearby demo photo', () async {
      final citizen = await createAccount(
        'Demo Citizen',
        'demo-citizen@civiclens.invalid',
        'citizen',
        true,
      );

      final report = await seedPhotoReport('Demo', true);

      final photo = await endpoints.report.getReportPhoto(
        loginAs(citizen),
        report.id!,
        22.7196,
        75.8577,
      );

      expect(photo, 'TEST_PHOTO_DATA');
    });

    test('Demo citizen cannot access genuine photo', () async {
      final citizen = await createAccount(
        'Demo Citizen',
        'demo-citizen@civiclens.invalid',
        'citizen',
        true,
      );

      final report = await seedPhotoReport('Genuine', false);

      await expectLater(
        endpoints.report.getReportPhoto(
          loginAs(citizen),
          report.id!,
          22.7196,
          75.8577,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Genuine citizen cannot access photo with matching GPS', () async {
      final citizen = await createAccount(
        'Citizen',
        'citizen@test.invalid',
        'citizen',
        false,
      );

      final report = await seedPhotoReport('Protected', false);

      await expectLater(
        endpoints.report.getReportPhoto(
          loginAs(citizen),
          report.id!,
          22.7196,
          75.8577,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Citizen cannot access distant photo', () async {
      final citizen = await createAccount(
        'Citizen',
        'citizen@test.invalid',
        'citizen',
        false,
      );

      final report = await seedPhotoReport('Distant', false);

      await expectLater(
        endpoints.report.getReportPhoto(
          loginAs(citizen),
          report.id!,
          23.2599,
          77.4126,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Citizen cannot access photo without coordinates', () async {
      final citizen = await createAccount(
        'Citizen',
        'citizen@test.invalid',
        'citizen',
        false,
      );

      final report = await seedPhotoReport('Protected', false);

      await expectLater(
        endpoints.report.getReportPhoto(
          loginAs(citizen),
          report.id!,
          null,
          null,
        ),
        throwsA(isA<StateError>()),
      );
    });
  }, ephemeralDatabase: true);
}
