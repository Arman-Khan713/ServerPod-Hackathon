import '../services/report_access.dart';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';


class IssueMapScreen extends StatefulWidget {
  const IssueMapScreen({super.key});

  @override
  State<IssueMapScreen> createState() => _IssueMapScreenState();
}

class _IssueMapScreenState extends State<IssueMapScreen> {
  late Future<List<dynamic>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() {
    _reportsFuture = fetchVisibleReports();
  }

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'roads':
        return Colors.orange;
      case 'water supply':
        return Colors.blue;
      case 'electricity':
        return Colors.amber;
      case 'garbage':
        return Colors.green;
      case 'street lights':
        return Colors.purple;
      case 'drainage':
        return Colors.brown;
      default:
        return Colors.red;
    }
  }

  void _showReportDetails(dynamic report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                report.title,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10, width: double.infinity),
              Text('Category: ${report.category}'),
              Text('Location: ${report.location}'),
              Text('Status: ${report.status}'),
              Text(report.description),
              const SizedBox(height: 8, width: double.infinity),
              Text(
                'GPS: ${report.latitude}, ${report.longitude}',
                style: const TextStyle(color: Colors.green),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Interactive Issue Map'),
        backgroundColor: const Color(0xFF246B50),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh map',
            onPressed: () {
              setState(_loadReports);
            },
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Could not load reports: ${snapshot.error}',
              ),
            );
          }

          final reports = snapshot.data ?? [];

          final gpsReports = reports.where((report) {
            return report.latitude != null &&
                report.longitude != null;
          }).toList();

          final center = gpsReports.isNotEmpty
              ? LatLng(
                  gpsReports.first.latitude!,
                  gpsReports.first.longitude!,
                )
              : const LatLng(20.5937, 78.9629);

          return Stack(
            children: [
              FlutterMap(
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: gpsReports.isNotEmpty ? 14 : 5,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'hello_serverpod_flutter',
                  ),
                  MarkerLayer(
                    markers: gpsReports.map((report) {
                      return Marker(
                        point: LatLng(
                          report.latitude!,
                          report.longitude!,
                        ),
                        width: 48,
                        height: 48,
                        child: GestureDetector(
                          onTap: () => _showReportDetails(report),
                          child: Icon(
                            Icons.location_on,
                            color: _categoryColor(report.category),
                            size: 42,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  SimpleAttributionLayer(
  builder: (context) => const Text(
    '© OpenStreetMap contributors',
  ),
),
                ],
              ),

              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      '${gpsReports.length} mapped issues '
                      'out of ${reports.length} total reports',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              if (gpsReports.isEmpty)
                const Center(
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No GPS-tagged reports yet.\n'
                        'Submit a report using Current Location.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
