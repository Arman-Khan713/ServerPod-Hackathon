import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import '../client.dart';
import '../services/report_access.dart';
import '../utils/report_priority.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

class ReportDetailsScreen extends StatefulWidget {
  final Report report;

  const ReportDetailsScreen({
    super.key,
    required this.report,
  });

  @override
  State<ReportDetailsScreen> createState() => _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  late final Future<String?> _photoFuture;

  @override
  void initState() {
    super.initState();

    _photoFuture = widget.report.photoBase64 != null
        ? Future.value(widget.report.photoBase64)
        : _loadPhoto();
  }

  Future<String?> _loadPhoto() async {
    final id = widget.report.id;

    if (id == null) return null;

    double? latitude;
    double? longitude;

    if (currentRole != 'admin') {
      final isDemo = await client.account.isDemoCitizen();

      if (isDemo) {
        latitude = 22.7196;
        longitude = 75.8577;
      } else {
        final position = await Geolocator.getCurrentPosition();
        latitude = position.latitude;
        longitude = position.longitude;
      }
    }

    return client.report.getReportPhoto(
      id,
      latitude,
      longitude,
    );
  }

  static const Color green = Color(0xFF246B50);
  static const Color darkGreen = Color(0xFF174B38);
  static const Color background = Color(0xFFF4F7F5);

  Color get statusColor {
    switch (widget.report.status) {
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
    final priority = ReportPriority.calculate(
      category: widget.report.category,
      status: widget.report.status,
      createdAt: widget.report.createdAt,
    );

    final priorityColor = switch (priority.level) {
      PriorityLevel.high => Colors.red.shade700,
      PriorityLevel.medium => Colors.orange.shade800,
      PriorityLevel.low => Colors.green.shade700,
    };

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
                          widget.report.title,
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
                            widget.report.status,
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

                // ISSUE TRACKING TIMELINE
                _sectionTitle('Issue Tracking Timeline'),

                _buildTimeline(),

                const SizedBox(height: 20),

                // EXPLAINABLE SMART PRIORITY
                _sectionTitle('Smart Priority'),

                Card(
                  elevation: 1,
                  color: priorityColor.withValues(alpha: 0.06),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: priorityColor.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              color: priorityColor,
                              size: 24,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${priority.label} Priority',
                              style: TextStyle(
                                color: priorityColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Why this priority?',
                          style: TextStyle(
                            color: darkGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          priority.reason,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Row(
                          children: [
                            Icon(
                              Icons.auto_awesome_outlined,
                              color: green,
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Automatically assessed using report category, status and age.',
                                style: TextStyle(
                                  color: green,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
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
                  widget.report.category,
                ),

                _detailCard(
                  Icons.location_on_outlined,
                  'Address / Location',
                  widget.report.location,
                ),

                _detailCard(
                  Icons.description_outlined,
                  'Description',
                  widget.report.description,
                ),

                _detailCard(
                  Icons.calendar_today_outlined,
                  'Reported On',
                  widget.report.createdAt.toLocal().toString().substring(0, 16),
                ),

                const SizedBox(height: 12),

                // PHOTO EVIDENCE
                _sectionTitle('Photo Evidence'),

                FutureBuilder<String?>(
                  future: _photoFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(28),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return _emptyCard(
                        Icons.broken_image_outlined,
                        'Unable to load photograph.',
                      );
                    }

                    final photo = snapshot.data;

                    if (photo == null || photo.isEmpty) {
                      return _emptyCard(
                        Icons.image_not_supported_outlined,
                        'No photograph was uploaded.',
                      );
                    }

                    return _buildPhoto(photo);
                  },
                ),

                const SizedBox(height: 18),

                // GPS INFORMATION
                _sectionTitle('GPS Location'),

                if (widget.report.latitude != null &&
                    widget.report.longitude != null) ...[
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
                            'Latitude: ${widget.report.latitude!.toStringAsFixed(6)}',
                          ),
                          const SizedBox(height: 8),
                          SelectableText(
                            'Longitude: ${widget.report.longitude!.toStringAsFixed(6)}',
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
                            widget.report.latitude!,
                            widget.report.longitude!,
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
                                  widget.report.latitude!,
                                  widget.report.longitude!,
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
                    'GPS coordinates were not available for this widget.report.',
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

  int get _currentTrackingStage {
    switch (widget.report.status) {
      case 'Resolved':
        return 3;
      case 'In Progress':
        return 2;
      default:
        return 1;
    }
  }

  Widget _buildTimeline() {
    final current = _currentTrackingStage;
    final progress = (current + 1) / 4;

    final stages = [
      (
        title: 'Report Submitted',
        description: 'Your civic issue was successfully recorded.',
        icon: Icons.assignment_turned_in_outlined,
      ),
      (
        title: 'Pending Review',
        description: 'Waiting for civic attention.',
        icon: Icons.hourglass_top_rounded,
      ),
      (
        title: 'In Progress',
        description: 'The issue is being addressed.',
        icon: Icons.engineering_outlined,
      ),
      (
        title: 'Resolved',
        description: 'The issue has been marked as resolved.',
        icon: Icons.task_alt_rounded,
      ),
    ];

    final submitted = widget.report.createdAt.toLocal();
    final submittedText =
        '${submitted.day.toString().padLeft(2, '0')}/'
        '${submitted.month.toString().padLeft(2, '0')}/'
        '${submitted.year}  '
        '${submitted.hour.toString().padLeft(2, '0')}:'
        '${submitted.minute.toString().padLeft(2, '0')}';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.route_rounded,
                  color: green,
                  size: 26,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Track Your Issue',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: green.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${(progress * 100).round()}%',
                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(10),
              backgroundColor: Colors.grey.shade200,
              color: green,
            ),

            const SizedBox(height: 8),

            Text(
              '${current + 1} of 4 stages reached',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 22),

            for (int i = 0; i < stages.length; i++)
              _timelineStage(
                title: stages[i].title,
                description: stages[i].description,
                icon: stages[i].icon,
                isCompleted: i < current,
                isCurrent: i == current,
                isLast: i == stages.length - 1,
                timestamp: i == 0 ? submittedText : null,
              ),

            const Divider(height: 24),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: green,
                  size: 17,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Timeline reflects the latest recorded status. '
                    'Only the submission time is stored.',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _timelineStage({
    required String title,
    required String description,
    required IconData icon,
    required bool isCompleted,
    required bool isCurrent,
    required bool isLast,
    String? timestamp,
  }) {
    final active = isCompleted || isCurrent;
    final stageColor = active ? green : Colors.grey.shade500;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 42,
            child: Column(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: active
                        ? green.withValues(alpha: 0.12)
                        : Colors.grey.shade100,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCurrent ? green : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    isCompleted ? Icons.check_rounded : icon,
                    color: stageColor,
                    size: 21,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isCompleted
                          ? green.withValues(alpha: 0.65)
                          : Colors.grey.shade300,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: active ? darkGreen : Colors.grey.shade600,
                          ),
                        ),
                      ),
                      if (isCurrent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: green.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'CURRENT',
                            style: TextStyle(
                              color: green,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: TextStyle(
                      color: active
                          ? Colors.grey.shade700
                          : Colors.grey.shade500,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  if (timestamp != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      timestamp,
                      style: const TextStyle(
                        color: green,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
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

  Widget _buildPhoto(String photo) {
    try {
      final bytes = base64Decode(photo);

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
