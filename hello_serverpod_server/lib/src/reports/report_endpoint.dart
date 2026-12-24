
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class ReportEndpoint extends Endpoint {
  // Submit a new civic issue.
  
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
      createdAt: DateTime.now().toUtc(),
      photoBase64: photoBase64,
      latitude: latitude,
      longitude: longitude,
    ),
  );
}


  // Get all civic reports.
  Future<List<Report>> getReports(Session session) async {
    return Report.db.find(session);
  }

  // Update the status of a report.
  Future<Report> updateStatus(
    Session session,
    int reportId,
    String newStatus,
  ) async {
    const allowedStatuses = [
      'Pending',
      'In Progress',
      'Resolved',
    ];

    if (!allowedStatuses.contains(newStatus)) {
      throw ArgumentError('Invalid report status.');
    }

    final report = await Report.db.findById(session, reportId);

    if (report == null) {
      throw Exception('Report not found.');
    }

    report.status = newStatus;

    return Report.db.updateRow(session, report);
  }
}
