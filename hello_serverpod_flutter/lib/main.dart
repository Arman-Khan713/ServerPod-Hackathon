
import 'package:flutter/material.dart';
import 'client.dart';
import 'screens/login_screen.dart';
import 'screens/all_reports_screen.dart';
import 'screens/issue_map_screen.dart';
import 'screens/report_form_screen.dart';

const green = Color(0xFF246B50);
const darkGreen = Color(0xFF174B38);
const background = Color(0xFFF4F7F5);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const CivicLensApp());
}

class CivicLensApp extends StatelessWidget {
  const CivicLensApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CivicLens Lite',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: background,
        fontFamily: 'Roboto',
      ),
      home: LoginScreen(
        onLogin: (context) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const DashboardScreen(),
            ),
          );
        },
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<dynamic>> reportsFuture;

  @override
  void initState() {
    super.initState();
    reportsFuture = client.report.getReports();
  }

  Future<void> refreshReports() async {
    setState(() {
      reportsFuture = client.report.getReports();
    });
    await reportsFuture;
  }

  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => LoginScreen(
          onLogin: (context) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const DashboardScreen(),
              ),
            );
          },
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: green,
          onRefresh: refreshReports,
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 24,
            ),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // TOP NAVIGATION
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [green, darkGreen],
                              ),
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                  color: green.withValues(alpha: 0.20),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.location_city_rounded,
                              color: Colors.white,
                              size: 27,
                            ),
                          ),
                          const SizedBox(width: 13),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CivicLens Lite',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                    color: darkGreen,
                                  ),
                                ),
                                Text(
                                  'Community Issue Management',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: refreshReports,
                            tooltip: 'Refresh',
                            style: IconButton.styleFrom(
                              foregroundColor: green,
                              backgroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.refresh_rounded),
                          ),
                          const SizedBox(width: 7),
                          IconButton.filledTonal(
                            onPressed: logout,
                            tooltip: 'Logout',
                            style: IconButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                              backgroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.logout_rounded),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // WELCOME BANNER
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF287A59),
                              Color(0xFF123D2E),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: darkGreen.withValues(alpha: 0.18),
                              blurRadius: 22,
                              offset: const Offset(0, 9),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -12,
                              top: 10,
                              child: Icon(
                                Icons.location_city_rounded,
                                size: 115,
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.waving_hand_rounded,
                                      color: Color(0xFFFFD580),
                                      size: 18,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'WELCOME TO CIVICLENS',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 11,
                                        letterSpacing: 1.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Building better\ncommunities, together.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 27,
                                    height: 1.25,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Report civic issues. Track progress.\nMake a difference in your community.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    height: 1.5,
                                  ),
                                ),
                                SizedBox(height: 20),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.volunteer_activism_rounded,
                                      color: Color(0xFFFFD580),
                                      size: 17,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Your voice matters.',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // DASHBOARD HEADING
                      const Text(
                        'Dashboard Overview',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF24352D),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Here is what is happening in your community.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // STATISTICS
                      FutureBuilder<List<dynamic>>(
                        future: reportsFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(30),
                                child: CircularProgressIndicator(
                                  color: green,
                                ),
                              ),
                            );
                          }

                          if (snapshot.hasError) {
                            return Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                'Could not load reports: ${snapshot.error}',
                                style: const TextStyle(color: Colors.red),
                              ),
                            );
                          }

                          final reports = snapshot.data ?? [];

                          final pending = reports
                              .where((r) => r.status == 'Pending')
                              .length;

                          final progress = reports
                              .where((r) => r.status == 'In Progress')
                              .length;

                          final resolved = reports
                              .where((r) => r.status == 'Resolved')
                              .length;

                         
return LayoutBuilder(
  builder: (context, constraints) {
    final wide = constraints.maxWidth > 650;

    final cardWidth = wide
        ? (constraints.maxWidth - 36) / 4
        : (constraints.maxWidth - 12) / 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _statCard(
              'Total Reports',
              reports.length,
              Icons.assignment_rounded,
              const Color(0xFF3979C9),
              cardWidth,
            ),
            _statCard(
              'Pending',
              pending,
              Icons.hourglass_top_rounded,
              const Color(0xFFE69A32),
              cardWidth,
            ),
            _statCard(
              'In Progress',
              progress,
              Icons.autorenew_rounded,
              const Color(0xFF8963C7),
              cardWidth,
            ),
            _statCard(
              'Resolved',
              resolved,
              Icons.check_circle_rounded,
              const Color(0xFF26966B),
              cardWidth,
            ),
          ],
        ),
        const SizedBox(height: 32),
        _analyticsSection(reports),
      ],
    );
  },
);

                        },
                      ),

                      const SizedBox(height: 34),

                      // QUICK ACTIONS
                      const Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF24352D),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Take action and help improve your surroundings.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // REPORT ISSUE CARD
                      _actionCard(
                        icon: Icons.add_location_alt_rounded,
                        title: 'Report a New Issue',
                        subtitle: 'Let us know about a civic problem.',
                        color: green,
                        onTap: () async {
                          final submitted = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const ReportFormScreen(),
                            ),
                          );

                          if (submitted == true) {
                            await refreshReports();
                          }
                        },
                      ),

                      const SizedBox(height: 13),

                      // VIEW REPORTS CARD
                      _actionCard(
                        icon: Icons.fact_check_rounded,
                        title: 'View All Reports',
                        subtitle: 'Explore and track reported issues.',
                        color: const Color(0xFF3979C9),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AllReportsScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 13),

// INTERACTIVE ISSUE MAP CARD
_actionCard(
  icon: Icons.map_rounded,
  title: 'Interactive Issue Map',
  subtitle: 'Explore civic issues across the map.',
  color: const Color(0xFF8B5CF6),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const IssueMapScreen(),
      ),
    );
  },
),

const SizedBox(height: 13),
                      const SizedBox(height: 35),

                      // FOOTER
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 45,
                              height: 3,
                              decoration: BoxDecoration(
                                color: green.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            const SizedBox(height: 13),
                            const Text(
                              'CivicLens Lite',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: darkGreen,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Making communities better, together.',
                              style: TextStyle(
                                color: Colors.black45,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  // ANALYTICS SECTION
Widget _analyticsSection(List<dynamic> reports) {
  final Map<String, int> categoryCounts = {};
  final Map<String, int> areaCounts = {};

  for (final report in reports) {
    final category = report.category.toString();
    final area = report.location.toString().trim();

    categoryCounts[category] =
        (categoryCounts[category] ?? 0) + 1;

    final areaName = area.isEmpty ? 'Unknown Location' : area;

    areaCounts[areaName] =
        (areaCounts[areaName] ?? 0) + 1;
  }

  final categories = categoryCounts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final areas = areaCounts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Community Analytics',
        style: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.bold,
          color: Color(0xFF24352D),
        ),
      ),
      const SizedBox(height: 5),
      const Text(
        'Understand civic issues across reported locations.',
        style: TextStyle(
          fontSize: 13,
          color: Colors.black54,
        ),
      ),
      const SizedBox(height: 18),

      _analyticsCard(
        title: 'Issues by Category',
        icon: Icons.pie_chart_rounded,
        data: categories,
        color: const Color(0xFF3979C9),
      ),

      const SizedBox(height: 16),

      _analyticsCard(
        title: 'Reports by Area',
        icon: Icons.location_city_rounded,
        data: areas,
        color: green,
      ),
    ],
  );
}

// ANALYTICS CARD
Widget _analyticsCard({
  required String title,
  required IconData icon,
  required List<MapEntry<String, int>> data,
  required Color color,
}) {
  final maxCount = data.isEmpty
      ? 1
      : data.first.value;

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: const Color(0xFFE8EEE9)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        if (data.isEmpty)
          const Text(
            'No data available yet.',
            style: TextStyle(color: Colors.black54),
          )
        else
          ...data.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${entry.value}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: entry.value / maxCount,
                      minHeight: 9,
                      backgroundColor: color.withValues(alpha: 0.10),
                      valueColor:
                          AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    ),
  );
}
  // STATISTICS CARD
  Widget _statCard(
    String title,
    int count,
    IconData icon,
    Color color,
    double width,
  ) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: const Color(0xFFE8EEE9),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: color,
              size: 23,
            ),
          ),
          const SizedBox(height: 17),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // QUICK ACTION CARD
  Widget _actionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: const Color(0xFFE8EEE9),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 25,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF24352D),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: color,
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
