import 'dart:math' as math;

import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class ReportEndpoint extends Endpoint {
  static const double nearbyRadiusKm = 10;

  static const String demoCitizenEmail = 'demo-citizen@civiclens.invalid';

  static const String demoAdminEmail = 'demo-admin@civiclens.invalid';

  static const String demoPasswordMarker = 'DEMO_LOGIN_ONLY';

  Future<UserAccount> _requireAccount(Session session) async {
    final auth = session.authenticated;

    if (auth == null) {
      throw StateError('Authentication required.');
    }

    final userId = UuidValue.fromString(auth.userIdentifier);

    final account = await UserAccount.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(userId),
    );

    if (account == null) {
      throw StateError('Account not found.');
    }

    return account;
  }

  bool _isDemoAccount(UserAccount account) {
    if (account.passwordHash != demoPasswordMarker) {
      return false;
    }

    return (account.email == demoCitizenEmail && account.role == 'citizen') ||
        (account.email == demoAdminEmail && account.role == 'admin');
  }

  bool _isDemoAdmin(UserAccount account) {
    return _isDemoAccount(account) && account.role == 'admin';
  }

  Future<UserAccount> _requireAdmin(Session session) async {
    final account = await _requireAccount(session);

    if (account.role != 'admin') {
      throw StateError('Access denied: administrators only.');
    }

    return account;
  }

  Report _withoutPhoto(Report report) {
    // Restore existing demo evidence for reliable hackathon previews.
    // Genuine report photos remain excluded from list responses.
    if (report.isDemo) return report;
    return report.copyWith(photoBase64: null);
  }

  Future<Report> createReport(
    Session session,
    String title,
    String description,
    String category,
    String location,
    String? photoBase64,
    double? latitude,
    double? longitude,
  ) async {
    final account = await _requireAccount(session);

    if (title.trim().isEmpty ||
        description.trim().isEmpty ||
        category.trim().isEmpty ||
        location.trim().isEmpty) {
      throw ArgumentError('All fields are required.');
    }

    return Report.db.insertRow(
      session,
      Report(
        title: title.trim(),
        description: description.trim(),
        category: category.trim(),
        location: location.trim(),
        status: 'Pending',
        isDemo: _isDemoAccount(account),
        createdAt: DateTime.now().toUtc(),
        photoBase64: photoBase64,
        latitude: latitude,
        longitude: longitude,
      ),
    );
  }

  Future<List<Report>> getReports(Session session) async {
    final account = await _requireAdmin(session);

    final reports = _isDemoAdmin(account)
        ? await Report.db.find(
            session,
            where: (t) => t.isDemo.equals(true),
          )
        : await Report.db.find(session);

    return reports.map(_withoutPhoto).toList();
  }

  Future<List<Report>> getNearbyReports(
    Session session,
    double latitude,
    double longitude,
  ) async {
    final account = await _requireAccount(session);

    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180) {
      throw ArgumentError('Invalid coordinates.');
    }

    // Demo citizens can see all shared hackathon demo reports,
    // including reports outside the default demo location or without GPS.
    if (_isDemoAccount(account) && account.role == 'citizen') {
      final reports = await Report.db.find(
        session,
        where: (t) => t.isDemo.equals(true),
      );
      return reports.map(_withoutPhoto).toList();
    }

    // Genuine citizens retain location-based visibility.
    final latDelta = nearbyRadiusKm / 111.0;
    final isDemo = _isDemoAccount(account);

    final candidates = await Report.db.find(
      session,
      where: (t) =>
          t.isDemo.equals(isDemo) &
          t.latitude.notEquals(null) &
          t.longitude.notEquals(null) &
          (t.latitude >= latitude - latDelta) &
          (t.latitude <= latitude + latDelta),
    );

    return candidates
        .where((report) {
          final lat = report.latitude;
          final lon = report.longitude;

          if (lat == null || lon == null) return false;

          return _distanceKm(latitude, longitude, lat, lon) <= nearbyRadiusKm;
        })
        .map(_withoutPhoto)
        .toList();
  }

  Future<String?> getReportPhoto(
    Session session,
    int reportId,
    double? latitude,
    double? longitude,
  ) async {
    final account = await _requireAccount(session);
    final report = await Report.db.findById(session, reportId);

    if (report == null) {
      throw StateError('Report not found or access denied.');
    }

    if (_isDemoAdmin(account) && !report.isDemo) {
      throw StateError('Report not found or access denied.');
    }

    if (account.role != 'admin') {
      // Genuine citizen photo access requires a stronger authorization model.
      // Client-supplied GPS coordinates are not proof of physical presence.
      if (!_isDemoAccount(account)) {
        throw StateError('Report not found or access denied.');
      }

      if (report.isDemo != _isDemoAccount(account) ||
          latitude == null ||
          longitude == null ||
          !latitude.isFinite ||
          !longitude.isFinite ||
          latitude.abs() > 90 ||
          longitude.abs() > 180 ||
          report.latitude == null ||
          report.longitude == null ||
          _distanceKm(
                latitude,
                longitude,
                report.latitude!,
                report.longitude!,
              ) >
              nearbyRadiusKm) {
        throw StateError('Report not found or access denied.');
      }
    }

    return report.photoBase64;
  }

  double _distanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    double radians(double value) => value * math.pi / 180;

    final dLat = radians(lat2 - lat1);
    final dLon = radians(lon2 - lon1);

    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(radians(lat1)) *
            math.cos(radians(lat2)) *
            math.pow(math.sin(dLon / 2), 2);

    final clamped = (a as num).toDouble().clamp(0.0, 1.0);

    return 6371 * 2 * math.asin(math.sqrt(clamped));
  }

  Future<Report> updateStatus(
    Session session,
    int reportId,
    String newStatus,
  ) async {
    final account = await _requireAdmin(session);

    const allowedStatuses = [
      'Pending',
      'In Progress',
      'Resolved',
    ];

    if (!allowedStatuses.contains(newStatus)) {
      throw ArgumentError('Invalid report status.');
    }

    final report = await Report.db.findById(session, reportId);

    if (report == null || (_isDemoAdmin(account) && !report.isDemo)) {
      throw StateError('Report not found or access denied.');
    }

    report.status = newStatus;

    return Report.db.updateRow(session, report);
  }
}
