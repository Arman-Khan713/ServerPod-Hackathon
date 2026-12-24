import 'package:flutter/material.dart';
import '../client.dart';
import '../utils/report_priority.dart';
import 'report_details_screen.dart';

class AuthorityDashboardScreen extends StatefulWidget {
  const AuthorityDashboardScreen({super.key});

  @override
  State<AuthorityDashboardScreen> createState() =>
      _AuthorityDashboardScreenState();
}

class _AuthorityDashboardScreenState extends State<AuthorityDashboardScreen> {
  static const green = Color(0xFF246B50);
  static const darkGreen = Color(0xFF174B38);

  late Future<List<dynamic>> reportsFuture;

  @override
  void initState() {
    super.initState();
    reportsFuture = client.report.getReports();
  }

  Future<void> refreshReports() async {
    final future = client.report.getReports();

    setState(() {
      reportsFuture = future;
    });

    await future;
  }

  int priorityRank(PriorityLevel level) => switch (level) {
    PriorityLevel.high => 0,
    PriorityLevel.medium => 1,
    PriorityLevel.low => 2,
  };

  Color priorityColor(PriorityLevel level) => switch (level) {
    PriorityLevel.high => Colors.red.shade700,
    PriorityLevel.medium => Colors.orange.shade800,
    PriorityLevel.low => Colors.green.shade700,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        title: const Text('Authority Dashboard'),
        backgroundColor: green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: refreshReports,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: TextButton.icon(
                onPressed: refreshReports,
                icon: const Icon(Icons.refresh),
                label: const Text('Unable to load reports. Retry'),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: green),
            );
          }

          final reports = snapshot.data!;
          final now = DateTime.now();

          final active = reports.where((r) => r.status != 'Resolved').toList();

          final high = active
              .where(
                (r) =>
                    ReportPriority.calculate(
                      category: r.category,
                      status: r.status,
                      createdAt: r.createdAt,
                      now: now,
                    ).level ==
                    PriorityLevel.high,
              )
              .length;

          final medium = active
              .where(
                (r) =>
                    ReportPriority.calculate(
                      category: r.category,
                      status: r.status,
                      createdAt: r.createdAt,
                      now: now,
                    ).level ==
                    PriorityLevel.medium,
              )
              .length;

          final low = active
              .where(
                (r) =>
                    ReportPriority.calculate(
                      category: r.category,
                      status: r.status,
                      createdAt: r.createdAt,
                      now: now,
                    ).level ==
                    PriorityLevel.low,
              )
              .length;

          final pending = reports.where((r) => r.status == 'Pending').length;

          final resolved = reports.where((r) => r.status == 'Resolved').length;

          final resolutionRate = reports.isEmpty
              ? 0
              : (resolved / reports.length * 100).round();

          active.sort((a, b) {
            final aPriority = ReportPriority.calculate(
              category: a.category,
              status: a.status,
              createdAt: a.createdAt,
              now: now,
            );
            final bPriority = ReportPriority.calculate(
              category: b.category,
              status: b.status,
              createdAt: b.createdAt,
              now: now,
            );

            final rank = priorityRank(
              aPriority.level,
            ).compareTo(priorityRank(bPriority.level));

            return rank != 0 ? rank : a.createdAt.compareTo(b.createdAt);
          });

          return RefreshIndicator(
            onRefresh: refreshReports,
            color: green,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Civic Issue Command Center',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Prioritize community issues using live report data.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 22),

                GridView.count(
                  crossAxisCount: MediaQuery.sizeOf(context).width < 600
                      ? 2
                      : 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  children: [
                    statCard('High Priority', high, Colors.red.shade700),
                    statCard('Medium Priority', medium, Colors.orange.shade800),
                    statCard('Low Priority', low, green),
                    statCard('Pending', pending, Colors.blue.shade700),
                    statCard('Resolved', resolved, green),
                    statCard('Total Reports', reports.length, darkGreen),
                  ],
                ),

                const SizedBox(height: 20),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Resolution Overview',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: darkGreen,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('$resolutionRate% resolved'),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: resolutionRate / 100,
                          color: green,
                          backgroundColor: const Color(0xFFE2E8E4),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Action Queue',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Highest priority first, oldest first within the same priority.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 14),

                if (active.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('No unresolved issues.'),
                    ),
                  ),

                ...active.map((report) {
                  final priority = ReportPriority.calculate(
                    category: report.category,
                    status: report.status,
                    createdAt: report.createdAt,
                    now: now,
                  );

                  final color = priorityColor(priority.level);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: Icon(Icons.flag_rounded, color: color),
                      title: Text(
                        report.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${report.category} • ${report.status}\n'
                        '${report.location}',
                      ),
                      isThreeLine: true,
                      trailing: Text(
                        priority.label,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReportDetailsScreen(report: report),
                          ),
                        );
                      },
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget statCard(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(color: color, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
