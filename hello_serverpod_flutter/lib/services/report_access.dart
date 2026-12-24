import 'package:geolocator/geolocator.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';
import 'package:flutter/foundation.dart';
import '../client.dart';

String currentRole = 'citizen';

Future<void> loadCurrentRole() async {
  currentRole = await client.account.getRole();
  debugPrint('CivicLens authenticated role: $currentRole');
}

Future<List<Report>> fetchVisibleReports() async {
  if (currentRole == 'admin') {
    return client.report.getReports();
  }

  // Use a simulated location only for the authenticated demo citizen.
  final isDemoCitizen = await client.account.isDemoCitizen();

  if (isDemoCitizen) {
    return client.report.getNearbyReports(
      22.7196,
      75.8577,
    );
  }

  final enabled = await Geolocator.isLocationServiceEnabled();

  if (!enabled) {
    throw Exception('Enable location services to view nearby reports.');
  }

  var permission = await Geolocator.checkPermission();

  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw Exception('Location permission is required for nearby reports.');
  }

  final position = await Geolocator.getCurrentPosition();

  return client.report.getNearbyReports(
    position.latitude,
    position.longitude,
  );
}
