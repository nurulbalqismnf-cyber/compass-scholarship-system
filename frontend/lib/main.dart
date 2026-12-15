import 'package:flutter/material.dart';

void main() {
  runApp(const CompassApp());
}

class CompassApp extends StatelessWidget {
  const CompassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Compass',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4355B9),
          primary: const Color(0xFF4355B9),
          secondary: const Color(0xFF0DAB9B),
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F8FA),
          foregroundColor: Color(0xFF172448),
          elevation: 0,
        ),
      ),
      home: const MyApplicationsPage(),
    );
  }
}

class MyApplicationsPage extends StatelessWidget {
  const MyApplicationsPage({super.key});

  Widget summaryCard(
    String count,
    String label,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE5E7EB),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(
              count,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF7D8799),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget applicationCard(
    String name,
    String organization,
    String status,
    Color statusColor,
    double progress,
    String documents,
    String deadline,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF0F8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.school_outlined,
                  color: Color(0xFF4355B9),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF172448),
                      ),
                    ),
                    Text(
                      organization,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF7D8799),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Application progress',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF7D8799),
                ),
              ),
              Text('${(progress * 100).round()}%'),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: const Color(0xFFE9EDF3),
            color: const Color(0xFF0DAB9B),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.description_outlined,
                size: 16,
                color: Color(0xFF7D8799),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  documents,
                  style: const TextStyle(fontSize: 11),
                ),
              ),
              const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: Color(0xFF7D8799),
              ),
              const SizedBox(width: 5),
              Text(
                deadline,
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF4355B9),
        unselectedItemColor: const Color(0xFF7D8799),
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            label: 'Applications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.explore_outlined,
              color: Color(0xFF172448),
              size: 30,
            ),
            SizedBox(width: 10),
            Text(
              'COMPASS',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'STAY ORGANISED',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF7D8799),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'My applications',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Follow each application, check documents '
              'and stay ahead of deadlines.',
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: Color(0xFF7D8799),
              ),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                summaryCard(
                  '5',
                  'Applied',
                  Icons.description_outlined,
                  const Color(0xFF4355B9),
                ),
                const SizedBox(width: 10),
                summaryCard(
                  '2',
                  'In review',
                  Icons.access_time,
                  const Color(0xFFD97706),
                ),
                const SizedBox(width: 10),
                summaryCard(
                  '1',
                  'Approved',
                  Icons.check_circle_outline,
                  const Color(0xFF0DAB9B),
                ),
              ],
            ),
            const SizedBox(height: 28),

            const Text(
              'Your applications',
              style: TextStyle(
                fontSize: 20,
               fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),

            const SizedBox(height: 16),

            applicationCard(
              'JPA Scholarship',
              'Jabatan Perkhidmatan Awam',
              'In review',
              const Color(0xFFD97706),
              0.65,
              '3 of 4 documents',
              '20 Dec 2026',
            ),

            applicationCard(
              'Yayasan Khazanah',
              'Khazanah Nasional',
              'Submitted',
              const Color(0xFF4355B9),
              0.40,
              '4 of 4 documents',
              '28 Dec 2026',
            ),

            applicationCard(
              'PETRONAS Scholarship',
              'PETRONAS',
              'Approved',
              const Color(0xFF0DAB9B),
              1.0,
              '4 of 4 documents',
              'Completed',
            ),
          ],
        ),
      ),
    );
  }
}