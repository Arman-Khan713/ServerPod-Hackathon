import '../services/report_access.dart';
import 'report_details_screen.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import '../client.dart';
import '../utils/report_priority.dart';

class AllReportsScreen extends StatefulWidget {
  const AllReportsScreen({super.key});

  @override
  State<AllReportsScreen> createState() => _AllReportsScreenState();
}

class _AllReportsScreenState extends State<AllReportsScreen> {
  String searchQuery = '';
  String selectedStatus = 'All';
  String selectedCategory = 'All';
  late Future<List<dynamic>> reportsFuture;

  @override
  void initState() {
    super.initState();
    reportsFuture = fetchVisibleReports();
  }

  Future<void> refreshReports() async {
    setState(() {
      reportsFuture = fetchVisibleReports();
    });
    await reportsFuture;
  }

  Future<void> changeStatus(int reportId, String status) async {
    try {
      await client.report.updateStatus(reportId, status);

      await refreshReports();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated to $status'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Resolved':
        return Colors.green;
      case 'In Progress':
        return Colors.purple;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        title: const Text(
          'All Reports',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF246B50),
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: refreshReports,
        child: FutureBuilder<List<dynamic>>(
          future: reportsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 100),
                  Center(child: Text('Error: ${snapshot.error}')),
                ],
              );
            }

            final reports = snapshot.data ?? [];
            final filteredReports = reports.where((report) {
              final matchesSearch =
                  report.title.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  ) ||
                  report.location.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  );

              final matchesStatus =
                  selectedStatus == 'All' || report.status == selectedStatus;

              final matchesCategory =
                  selectedCategory == 'All' ||
                  report.category == selectedCategory;

              return matchesSearch && matchesStatus && matchesCategory;
            }).toList();

            if (reports.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 130),
                  Icon(Icons.inbox_outlined, size: 65, color: Colors.grey),
                  SizedBox(height: 15),
                  Center(
                    child: Text(
                      'No reports yet',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Submitted issues will appear here.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                ],
              );
            }

            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by title or location...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 15),
                DropdownButtonFormField<String>(
                  initialValue: selectedStatus,
                  decoration: InputDecoration(
                    labelText: 'Filter by Status',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'All', child: Text('All Statuses')),
                    DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                    DropdownMenuItem(
                      value: 'In Progress',
                      child: Text('In Progress'),
                    ),
                    DropdownMenuItem(
                      value: 'Resolved',
                      child: Text('Resolved'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedStatus = value!;
                    });
                  },
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'Filter by Category',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'All',
                      child: Text('All Categories'),
                    ),
                    DropdownMenuItem(value: 'Roads', child: Text('Roads')),
                    DropdownMenuItem(
                      value: 'Water Supply',
                      child: Text('Water Supply'),
                    ),
                    DropdownMenuItem(
                      value: 'Electricity',
                      child: Text('Electricity'),
                    ),
                    DropdownMenuItem(value: 'Garbage', child: Text('Garbage')),
                    DropdownMenuItem(
                      value: 'Street Lights',
                      child: Text('Street Lights'),
                    ),
                    DropdownMenuItem(
                      value: 'Drainage',
                      child: Text('Drainage'),
                    ),
                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
                    });
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  '${filteredReports.length} Reports Found',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF174B38),
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Track the status of community issues.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 18),

                ...filteredReports.map((report) {
                  final color = statusColor(report.status);
                  final priority = ReportPriority.calculate(
                    category: report.category,
                    status: report.status,
                    createdAt: report.createdAt,
                  );

                  final priorityColor = switch (priority.level) {
                    PriorityLevel.high => Colors.red.shade700,
                    PriorityLevel.medium => Colors.orange.shade800,
                    PriorityLevel.low => Colors.green.shade700,
                  };

                  return Card(
                    color: Colors.white,
                    elevation: 1,
                    margin: const EdgeInsets.only(bottom: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFE7EDE9)),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReportDetailsScreen(
                              report: report,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    report.title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF174B38),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    report.status,
                                    style: TextStyle(
                                      color: color,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Tooltip(
                                message: priority.reason,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: priorityColor.withValues(
                                      alpha: 0.10,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: priorityColor.withValues(
                                        alpha: 0.25,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.flag_rounded,
                                        color: priorityColor,
                                        size: 15,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        '${priority.label} Priority',
                                        style: TextStyle(
                                          color: priorityColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              report.description,
                              style: const TextStyle(
                                color: Colors.black87,
                                height: 1.4,
                              ),
                            ),
                            if (report.photoBase64 != null &&
                                report.photoBase64!.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.memory(
                                  base64Decode(report.photoBase64!),
                                  width: double.infinity,
                                  height: 180,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Text(
                                      'Unable to load report photo',
                                    );
                                  },
                                ),
                              ),
                            ],
                            const SizedBox(height: 15),
                            const Divider(),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.category_outlined,
                                  size: 17,
                                  color: Color(0xFF246B50),
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    report.category,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 9),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 17,
                                  color: Color(0xFF246B50),
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    report.location,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

                            if (currentRole == 'admin') ...[
                              const Text(
                                'Update Status',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF174B38),
                                ),
                              ),

                              const SizedBox(height: 8),

                              DropdownButtonFormField<String>(
                                initialValue: report.status,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Pending',
                                    child: Text('Pending'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'In Progress',
                                    child: Text('In Progress'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Resolved',
                                    child: Text('Resolved'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null && value != report.status) {
                                    changeStatus(report.id!, value);
                                  }
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}
