
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

class ReportDetailsScreen extends StatelessWidget {
  final Report report;

  const ReportDetailsScreen({
    super.key,
    required this.report,
  });

  static const Color green = Color(0xFF246B50);
  static const Color darkGreen = Color(0xFF174B38);
  static const Color background = Color(0xFFF4F7F5);

  Color get statusColor {
    switch (report.status) {
      case 'Resolved':
        return Colors.green;
      case 'In Progress':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Report Details'),
        backgroundColor: green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 750),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // REPORT HEADER
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.report_problem_outlined,
                          color: green,
                          size: 35,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          report.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: darkGreen,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withAlpha(25),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            report.status,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // REPORT INFORMATION
                _sectionTitle('Report Information'),

                _detailCard(
                  Icons.category_outlined,
                  'Category',
                  report.category,
                ),

                _detailCard(
                  Icons.location_on_outlined,
                  'Address / Location',
                  report.location,
                ),

                _detailCard(
                  Icons.description_outlined,
                  'Description',
                  report.description,
                ),

                _detailCard(
                  Icons.calendar_today_outlined,
                  'Reported On',
                  report.createdAt.toLocal().toString().substring(0, 16),
                ),

                const SizedBox(height: 12),

                // PHOTO EVIDENCE
                _sectionTitle('Photo Evidence'),

                if (report.photoBase64 != null &&
                    report.photoBase64!.isNotEmpty)
                  _buildPhoto()
                else
                  _emptyCard(
                    Icons.image_not_supported_outlined,
                    'No photograph was uploaded.',
                  ),

                const SizedBox(height: 18),

                // GPS INFORMATION
                _sectionTitle('GPS Location'),

                if (report.latitude != null &&
                    report.longitude != null) ...[
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.gps_fixed,
                                color: green,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'GPS Coordinates Captured',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: darkGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SelectableText(
                            'Latitude: ${report.latitude!.toStringAsFixed(6)}',
                          ),
                          const SizedBox(height: 8),
                          SelectableText(
                            'Longitude: ${report.longitude!.toStringAsFixed(6)}',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // INTERACTIVE MAP
                  _sectionTitle('Issue Location on Map'),

                  Card(
                    clipBehavior: Clip.antiAlias,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SizedBox(
                      height: 300,
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: LatLng(
                            report.latitude!,
                            report.longitude!,
                          ),
                          initialZoom: 16,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'civic_lens_lite',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(
                                  report.latitude!,
                                  report.longitude!,
                                ),
                                width: 55,
                                height: 55,
                                child: const Icon(
                                  Icons.location_on,
                                  color: Colors.red,
                                  size: 48,
                                ),
                              ),
                            ],
                          ),
                          ExpandableAttributionLayer(
  backgroundColor: Colors.white,
  foregroundColor: Color(0xFF174B38),
  expandedBuilder: (context) => const Padding(
    padding: EdgeInsets.all(8),
    child: Text(
      '© OpenStreetMap contributors',
      style: TextStyle(fontSize: 12),
    ),
  ),
),
                        ],
                      ),
                    ),
                  ),
                ] else
                  _emptyCard(
                    Icons.location_off_outlined,
                    'GPS coordinates were not available for this report.',
                  ),

                const SizedBox(height: 30),

                Center(
                  child: Text(
                    'CivicLens Lite • Making Communities Better',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ),

                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 5),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
          color: darkGreen,
        ),
      ),
    );
  }

  Widget _detailCard(
    IconData icon,
    String heading,
    String value,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: green, size: 23),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    heading,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: green,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 15),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    try {
      final bytes = base64Decode(report.photoBase64!);

      return Card(
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        child: Image.memory(
          bytes,
          width: double.infinity,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Padding(
              padding: EdgeInsets.all(25),
              child: Text('Unable to display photograph.'),
            );
          },
        ),
      );
    } catch (_) {
      return _emptyCard(
        Icons.broken_image_outlined,
        'The uploaded photograph could not be decoded.',
      );
    }
  }

  Widget _emptyCard(IconData icon, String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
