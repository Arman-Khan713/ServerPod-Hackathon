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
  static const background = Color(0xFFF4F7F5);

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
    PriorityLevel.high => const Color(0xFFC43D3D),
    PriorityLevel.medium => const Color(0xFFB7791F),
    PriorityLevel.low => green,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.account_balance_rounded),
            SizedBox(width: 10),
            Flexible(
              child: Text(
                'Authority Dashboard',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh reports',
            onPressed: refreshReports,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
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
                label: const Text(
                  'Unable to load reports. Retry',
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                color: green,
              ),
            );
          }

          final reports = snapshot.data!;
          final now = DateTime.now();

          final active = reports.where((r) => r.status != 'Resolved').toList();

          PriorityLevel levelOf(dynamic report) {
            return ReportPriority.calculate(
              category: report.category,
              status: report.status,
              createdAt: report.createdAt,
              now: now,
            ).level;
          }

          final high = active
              .where(
                (r) => levelOf(r) == PriorityLevel.high,
              )
              .length;

          final medium = active
              .where(
                (r) => levelOf(r) == PriorityLevel.medium,
              )
              .length;

          final low = active
              .where(
                (r) => levelOf(r) == PriorityLevel.low,
              )
              .length;

          final pending = reports.where((r) => r.status == 'Pending').length;

          final resolved = reports.where((r) => r.status == 'Resolved').length;

          final resolutionRate = reports.isEmpty
              ? 0
              : (resolved / reports.length * 100).round();

          active.sort((a, b) {
            final rank =
                priorityRank(
                  levelOf(a),
                ).compareTo(
                  priorityRank(levelOf(b)),
                );

            return rank != 0 ? rank : a.createdAt.compareTo(b.createdAt);
          });

          return RefreshIndicator(
            color: green,
            onRefresh: refreshReports,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 850;

                return ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: wide ? 32 : 16,
                    vertical: 24,
                  ),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 1100,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _hero(
                              reports.length,
                              active.length,
                            ),

                            const SizedBox(height: 28),

                            const Text(
                              'Overview',
                              style: TextStyle(
                                color: darkGreen,
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                              ),
                            ),

                            const SizedBox(height: 6),

                            const Text(
                              'A live snapshot of community issues.',
                              style: TextStyle(
                                color: Colors.black54,
                              ),
                            ),

                            const SizedBox(height: 16),

                            GridView.count(
                              crossAxisCount: wide ? 3 : 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              childAspectRatio: wide ? 2.8 : 1.8,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              children: [
                                _statCard(
                                  'High Priority',
                                  high,
                                  const Color(0xFFC43D3D),
                                  Icons.priority_high_rounded,
                                ),
                                _statCard(
                                  'Medium Priority',
                                  medium,
                                  const Color(0xFFB7791F),
                                  Icons.flag_rounded,
                                ),
                                _statCard(
                                  'Low Priority',
                                  low,
                                  green,
                                  Icons.low_priority_rounded,
                                ),
                                _statCard(
                                  'Pending',
                                  pending,
                                  const Color(0xFF3266A8),
                                  Icons.pending_actions_rounded,
                                ),
                                _statCard(
                                  'Resolved',
                                  resolved,
                                  green,
                                  Icons.check_circle_outline_rounded,
                                ),
                                _statCard(
                                  'Total Reports',
                                  reports.length,
                                  darkGreen,
                                  Icons.analytics_outlined,
                                ),
                              ],
                            ),

                            const SizedBox(height: 24),

                            _resolutionCard(
                              resolutionRate,
                              resolved,
                              reports.length,
                            ),

                            const SizedBox(height: 30),

                            const Text(
                              'Action Queue',
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                color: darkGreen,
                              ),
                            ),

                            const SizedBox(height: 6),

                            const Text(
                              'Highest priority first, oldest first within the same priority.',
                              style: TextStyle(
                                color: Colors.black54,
                              ),
                            ),

                            const SizedBox(height: 16),

                            if (active.isEmpty) _emptyState(),

                            ...active.map((report) {
                              final priority = ReportPriority.calculate(
                                category: report.category,
                                status: report.status,
                                createdAt: report.createdAt,
                                now: now,
                              );

                              final color = priorityColor(priority.level);

                              return _reportCard(
                                report,
                                priority.label,
                                color,
                              );
                            }),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _hero(int total, int active) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF174B38),
            Color(0xFF246B50),
            Color(0xFF328367),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: darkGreen.withValues(alpha: 0.22),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.radar_rounded,
                  color: Color(0xFFBCE8D4),
                  size: 17,
                ),
                SizedBox(width: 7),
                Text(
                  'CIVICLENS LITE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Civic Issue\nCommand Center',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Prioritize community issues.\nTake action where it matters most.',
            style: TextStyle(
              color: Color(0xFFD9EFE5),
              fontSize: 15,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 22),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _heroChip(
                Icons.folder_open_rounded,
                '$total total reports',
              ),
              _heroChip(
                Icons.bolt_rounded,
                '$active active issues',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 17),
          const SizedBox(width: 7),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String title,
    int count,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: darkGreen.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 19),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 28,
              height: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _resolutionCard(
    int percentage,
    int resolved,
    int total,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE2EBE6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.trending_up_rounded,
                color: green,
              ),
              SizedBox(width: 10),
              Text(
                'Resolution Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: darkGreen,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            '$percentage%',
            style: const TextStyle(
              fontSize: 36,
              height: 1,
              fontWeight: FontWeight.w800,
              color: green,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '$resolved of $total reports resolved',
            style: const TextStyle(
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 16),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 11,
              value: percentage / 100,
              color: green,
              backgroundColor: const Color(0xFFE5EEE8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportCard(
    dynamic report,
    String priority,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2EBE6),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReportDetailsScreen(report: report),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.flag_rounded,
                        color: color,
                        size: 22,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        report.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: darkGreen,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          priority,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Text(
                  '${report.category} • ${report.status}',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 17,
                      color: green,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        report.location,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 15,
                      color: green,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            size: 42,
            color: green,
          ),
          SizedBox(height: 12),
          Text(
            'No unresolved issues.',
            style: TextStyle(
              color: darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'All reported issues are resolved.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
