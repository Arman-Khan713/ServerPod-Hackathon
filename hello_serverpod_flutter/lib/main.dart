import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'services/report_access.dart';
import 'package:flutter/material.dart';
import 'client.dart';
import 'screens/login_screen.dart';
import 'screens/all_reports_screen.dart';
import 'screens/authority_dashboard_screen.dart';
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
    reportsFuture = fetchVisibleReports();
  }

  Future<void> refreshReports() async {
    setState(() {
      reportsFuture = fetchVisibleReports();
    });
    await reportsFuture;
  }

  Future<void> logout() async {
    try {
      final signedOut = await client.auth.signOutDevice();

      if (!signedOut) {
        throw StateError('Unable to sign out.');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
      return;
    }

    currentRole = 'citizen';

    if (!mounted) return;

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
                      // ROLE INDICATOR
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 18),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: currentRole == 'admin'
                              ? const Color(0xFFEAF1FF)
                              : const Color(0xFFE5F4EB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: currentRole == 'admin'
                                ? const Color(0xFF3979C9)
                                : green,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              currentRole == 'admin'
                                  ? Icons.admin_panel_settings_rounded
                                  : Icons.people_alt_rounded,
                              color: currentRole == 'admin'
                                  ? const Color(0xFF3979C9)
                                  : green,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentRole == 'admin'
                                        ? 'Authority View'
                                        : 'Citizen View',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    currentRole == 'admin'
                                        ? 'Citywide issue management'
                                        : 'Nearby community issues',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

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

                      // PREMIUM CIVICLENS HERO
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF2D8060),
                              Color(0xFF246B50),
                              Color(0xFF123D2E),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(26),
                          boxShadow: [
                            BoxShadow(
                              color: darkGreen.withValues(alpha: 0.22),
                              blurRadius: 25,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -15,
                              bottom: -12,
                              child: Icon(
                                Icons.location_city_rounded,
                                size: 150,
                                color: Colors.white.withValues(alpha: 0.07),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.18,
                                      ),
                                    ),
                                  ),
                                  child: const Text(
                                    'CIVIC TECH FOR BETTER COMMUNITIES',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      letterSpacing: 1.1,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'See a problem.\nBe the change.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 31,
                                    height: 1.15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'Report civic issues, track their progress, '
                                  'and help build a cleaner, safer community.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    height: 1.55,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(
                                      alpha: 0.10,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.verified_user_outlined,
                                        color: Color(0xFFFFD580),
                                        size: 18,
                                      ),
                                      SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'Your community. Your voice.',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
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
                              builder: (context) => const ReportFormScreen(),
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
                              builder: (context) => const AllReportsScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 13),

                      // AUTHORITY DASHBOARD CARD
                      if (currentRole == 'admin') ...[
                        _actionCard(
                          icon: Icons.admin_panel_settings_rounded,
                          title: 'Authority Dashboard',
                          subtitle: 'Prioritize and monitor civic issues.',
                          color: const Color(0xFF246B50),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const AuthorityDashboardScreen(),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 13),
                      ],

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
                                color: Color(0xFF52645A),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            const SizedBox(height: 9),
                            const Text(
                              'REPORT  •  PRIORITIZE  •  TRACK',
                              style: TextStyle(
                                color: Color(0xFF246B50),
                                fontSize: 10,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w700,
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

  // PREMIUM COMMUNITY ANALYTICS
  Widget _analyticsSection(List<dynamic> reports) {
    final Map<String, int> categoryCounts = {};
    final Map<String, int> areaCounts = {};

    for (final report in reports) {
      final category = report.category.toString();
      final location = report.location.toString().trim();

      categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;

      final area = location.isEmpty ? 'Unknown Location' : location;

      areaCounts[area] = (areaCounts[area] ?? 0) + 1;
    }

    final categories = categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final areas = areaCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: green.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.insights_rounded,
                color: green,
                size: 27,
              ),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Community Analytics',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: darkGreen,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Understand what your community needs.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        if (reports.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF246B50),
                  Color(0xFF398365),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: green.withValues(alpha: 0.20),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.17),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'COMMUNITY SPOTLIGHT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Most reported issue',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  categories.first.key,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${categories.first.value} of ${reports.length} reports '
                  '(${(categories.first.value * 100 / reports.length).toStringAsFixed(1)}%)',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 15),
                Divider(
                  color: Colors.white.withValues(alpha: 0.25),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: Colors.white70,
                      size: 19,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Most reported location: ${areas.first.key}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],

        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 850;

            final categoryCard = _categoryAnalyticsCard(
              categories,
              reports.length,
            );

            final locationCard = _locationAnalyticsCard(areas);

            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: categoryCard),
                  const SizedBox(width: 18),
                  Expanded(child: locationCard),
                ],
              );
            }

            return Column(
              children: [
                categoryCard,
                const SizedBox(height: 16),
                locationCard,
              ],
            );
          },
        ),
      ],
    );
  }

  // CATEGORY COLOURS
  Color _categoryAnalyticsColor(String category) {
    switch (category) {
      case 'Roads':
        return const Color(0xFF246B50);
      case 'Water Supply':
        return const Color(0xFF5286D5);
      case 'Electricity':
        return const Color(0xFFF4A340);
      case 'Garbage':
        return const Color(0xFF9171D9);
      case 'Street Lights':
        return const Color(0xFFE87575);
      case 'Drainage':
        return const Color(0xFF35A7A0);
      case 'Other':
        return const Color(0xFF83929B);
      default:
        return const Color(0xFF64748B);
    }
  }

  // PREMIUM ANALYTICS CARD CONTAINER
  Widget _premiumAnalyticsContainer({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFFE8EEE9),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF174B38).withValues(alpha: 0.06),
            blurRadius: 22,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _analyticsHeading({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 22,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // DONUT CHART CARD
  Widget _categoryAnalyticsCard(
    List<MapEntry<String, int>> categories,
    int total,
  ) {
    return _premiumAnalyticsContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _analyticsHeading(
            icon: Icons.donut_large_rounded,
            title: 'Issue Breakdown',
            subtitle: 'Distribution by category',
            color: const Color(0xFF5286D5),
          ),

          const SizedBox(height: 25),

          if (total == 0)
            _analyticsEmptyState(
              Icons.pie_chart_outline_rounded,
              'No category reports yet.',
            )
          else ...[
            Center(
              child: SizedBox(
                width: 205,
                height: 205,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 205,
                      height: 205,
                      child: CustomPaint(
                        painter: CivicDonutPainter(
                          values: categories
                              .map((entry) => entry.value)
                              .toList(),
                          colors: categories
                              .map(
                                (entry) => _categoryAnalyticsColor(entry.key),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$total',
                          style: const TextStyle(
                            fontSize: 43,
                            height: 1.05,
                            fontWeight: FontWeight.w800,
                            color: darkGreen,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'TOTAL REPORTS',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.1,
                            color: Colors.black45,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 27),

            ...categories.map((entry) {
              final color = _categoryAnalyticsColor(entry.key);
              final percentage = entry.value * 100 / total;

              return Container(
                margin: const EdgeInsets.only(bottom: 9),
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F9F7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.key,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF34463D),
                        ),
                      ),
                    ),
                    Text(
                      '${entry.value}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: darkGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 52,
                      child: Text(
                        '${percentage.toStringAsFixed(1)}%',
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  // RANKED LOCATION CARDS
  Widget _locationAnalyticsCard(
    List<MapEntry<String, int>> areas,
  ) {
    const rankColors = [
      Color(0xFF246B50),
      Color(0xFF5286D5),
      Color(0xFF9171D9),
      Color(0xFFF4A340),
      Color(0xFF35A7A0),
    ];

    return _premiumAnalyticsContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _analyticsHeading(
            icon: Icons.location_on_rounded,
            title: 'Top Reported Locations',
            subtitle: 'Where attention is needed most',
            color: green,
          ),

          const SizedBox(height: 24),

          if (areas.isEmpty)
            _analyticsEmptyState(
              Icons.location_off_outlined,
              'No reported locations yet.',
            )
          else ...[
            for (var index = 0; index < areas.length && index < 5; index++)
              Builder(
                builder: (context) {
                  final entry = areas[index];
                  final color = rankColors[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: index == 0
                          ? green.withValues(alpha: 0.07)
                          : const Color(0xFFF7F9F7),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: index == 0
                            ? green.withValues(alpha: 0.20)
                            : const Color(0xFFEDF1EE),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 43,
                          height: 43,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${index + 1}'.padLeft(2, '0'),
                            style: TextStyle(
                              color: color,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.key,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: darkGreen,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                index == 0
                                    ? 'Highest reported location'
                                    : 'Reported location',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${entry.value}',
                              style: TextStyle(
                                color: color,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Text(
                              'reports',
                              style: TextStyle(
                                color: Colors.black45,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),

            if (areas.length > 5) ...[
              const SizedBox(height: 5),
              Center(
                child: Text(
                  'Showing top 5 of ${areas.length} locations',
                  style: const TextStyle(
                    color: Colors.black45,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _analyticsEmptyState(
    IconData icon,
    String message,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            icon,
            size: 45,
            color: green.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black45,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // PREMIUM STATISTICS CARD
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
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: color.withValues(alpha: 0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 47,
            height: 47,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 34,
              height: 1.05,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF52645A),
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
    final radius = BorderRadius.circular(20);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        border: Border.all(
          color: color.withValues(alpha: 0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 20,
            ),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: darkGreen,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.07),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: color,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// CUSTOM DONUT CHART - NO EXTERNAL PACKAGE
class CivicDonutPainter extends CustomPainter {
  final List<int> values;
  final List<Color> colors;

  CivicDonutPainter({
    required this.values,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<int>(
      0,
      (sum, value) => sum + value,
    );

    if (total <= 0 || values.length != colors.length) {
      return;
    }

    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    const strokeWidth = 25.0;
    final radius = (size.shortestSide - strokeWidth) / 2 - 4;

    final rect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    final backgroundPaint = Paint()
      ..color = const Color(0xFFEAF0EC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;

    canvas.drawCircle(
      center,
      radius,
      backgroundPaint,
    );

    var startAngle = -1.57079632679;
    const fullCircle = 6.28318530718;

    for (var index = 0; index < values.length; index++) {
      final sweep = fullCircle * values[index] / total;

      final gap = values.length > 1
          ? (sweep * 0.12).clamp(0.0, 0.035).toDouble()
          : 0.0;

      final paint = Paint()
        ..color = colors[index]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt
        ..isAntiAlias = true;

      canvas.drawArc(
        rect,
        startAngle + gap / 2,
        sweep - gap,
        false,
        paint,
      );

      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(
    covariant CivicDonutPainter oldDelegate,
  ) {
    return true;
  }
}
