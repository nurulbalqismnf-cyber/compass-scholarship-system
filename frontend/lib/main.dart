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

class MyApplicationsPage extends StatefulWidget {
  const MyApplicationsPage({super.key});

  @override
  State<MyApplicationsPage> createState() =>
      _MyApplicationsPageState();
}

class _MyApplicationsPageState extends State<MyApplicationsPage> {
  String selectedStatus = 'All';

  final List<Map<String, dynamic>> applications = [
    {
      'name': 'JPA Scholarship',
      'organization': 'Jabatan Perkhidmatan Awam',
      'status': 'In review',
      'color': const Color(0xFFD97706),
      'progress': 0.65,
      'documents': '3 of 4 documents',
      'deadline': '20 Dec 2026',
    },
    {
      'name': 'Yayasan Khazanah',
      'organization': 'Khazanah Nasional',
      'status': 'Submitted',
      'color': const Color(0xFF4355B9),
      'progress': 0.40,
      'documents': '4 of 4 documents',
      'deadline': '28 Dec 2026',
    },
    {
      'name': 'PETRONAS Scholarship',
      'organization': 'PETRONAS',
      'status': 'Approved',
      'color': const Color(0xFF0DAB9B), 
      'progress': 1.0,
      'documents': '4 of 4 documents',
      'deadline': 'Completed',
    },
  ];

  List<Map<String, dynamic>> get filteredApplications {
    if (selectedStatus == 'All') {
      return applications;
    }

    return applications.where((application) {
      return application['status'] == selectedStatus;
    }).toList();
  }

  final List<String> statuses = [
    'All',
    'Submitted',
    'In review',
    'Approved',
    'Rejected',
  ];
  
  Widget statusFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: statuses.map((status) {
          final isSelected = selectedStatus == status;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(status),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: const Color(0xFF4355B9),
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected
                    ? Colors.white
                    : const Color(0xFF7D8799),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              side: const BorderSide(
                color: Color(0xFFE5E7EB),
              ),
              onSelected: (value) {
                setState(() {
                  selectedStatus = status;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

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
    Color color,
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
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: color,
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: const Color(0xFF4355B9),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New application'),
      ),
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

            statusFilter(),

            const SizedBox(height: 16),

            if (filteredApplications.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Text(
                    'No applications found.',
                    style: TextStyle(
                      color: Color(0xFF7D8799),
                    ),
                  ),
                ),
              ),
            ...filteredApplications.map((application) {
              return applicationCard(
                application['name'],
                application['organization'],
                application['status'],
                application['color'],
                application['progress'],
                application['documents'],
                application['deadline'],
              );
            }),
          ],
        ),
      ),
    );
  }
}