
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CompassApp());
}

class CompassApp extends StatelessWidget {
  const CompassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Compass',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5946B8),
        ),
        fontFamily: 'Roboto',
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

class _MyApplicationsPageState
    extends State<MyApplicationsPage> {

  String selectedFilter = 'All';

  final List<Map<String, String>> applications = [
    {
      'name': 'USM Financial Assistance',
      'organization': 'Universiti Sains Malaysia',
      'date': '10 December 2026',
      'status': 'Under Review',
    },
    {
      'name': 'Yayasan Scholarship',
      'organization': 'Yayasan Negeri',
      'date': '5 December 2026',
      'status': 'Submitted',
    },
    {
      'name': 'Academic Excellence Award',
      'organization': 'Education Foundation',
      'date': '1 December 2026',
      'status': 'Approved',
    },
  ];

  Color statusColor(String status) {
    switch (status) {
      case 'Approved':
        return const Color(0xFF15803D);
      case 'Under Review':
        return const Color(0xFFB45309);
      case 'Rejected':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFF2563EB);
    }
  }

  Color statusBackground(String status) {
    switch (status) {
      case 'Approved':
        return const Color(0xFFDCFCE7);
      case 'Under Review':
        return const Color(0xFFFEF3C7);
      case 'Rejected':
        return const Color(0xFFFEE2E2);
      default:
        return const Color(0xFFDBEAFE);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredApplications = selectedFilter == 'All'
        ? applications
        : applications.where((application) {
            return application['status'] == selectedFilter;
          }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Applications',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF25213B),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none,
              color: Color(0xFF5946B8),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                'Track your scholarship applications',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 22),

              // Summary cards
              Row(
                children: [
                  summaryCard('Total', '3', const Color(0xFF5946B8)),
                  const SizedBox(width: 10),
                  summaryCard('Pending', '2', const Color(0xFFD97706)),
                  const SizedBox(width: 10),
                  summaryCard('Approved', '1', const Color(0xFF15803D)),
                ],
              ),

              const SizedBox(height: 28),

              const Text(
                'Your Applications',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              // Filter buttons
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    'All',
                    'Submitted',
                    'Under Review',
                    'Approved',
                    'Rejected',
                  ].map((filter) {
                    final isSelected = selectedFilter == filter;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() {
                            selectedFilter = filter;
                          });
                        },
                        selectedColor: const Color(0xFF5946B8),
                        backgroundColor: const Color(0xFFF0EDFA),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF5946B8),
                          fontWeight: FontWeight.w600,
                        ),
                        showCheckmark: false,
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 18),

              // Application list
              ...filteredApplications.map((application) {
                return applicationCard(application);
              }),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF5946B8),
        foregroundColor: Colors.white,
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('New Application'),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        selectedItemColor: const Color(0xFF5946B8),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            label: 'Scholarships',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description_outlined),
            label: 'Applications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget summaryCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget applicationCard(Map<String, String> application) {
    final status = application['status']!;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEAF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            application['name']!,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            application['organization']!,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(
                application['date']!,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusBackground(status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: statusColor(status),
                  ),
                ),
              ),

              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ApplicationDetailsPage(
                        application: application,
                      ),
                    ),
                  );
                },
                child: const Text(
                  'View Details →',
                  style: TextStyle(
                    color: Color(0xFF5946B8),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ApplicationDetailsPage extends StatelessWidget {
  final Map<String, String> application;

  const ApplicationDetailsPage({
    super.key,
    required this.application,
  });

  Color getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return const Color(0xFF15803D);
      case 'Under Review':
        return const Color(0xFFD97706);
      case 'Rejected':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFF2563EB);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = application['status']!;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),

      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Application Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF25213B),
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Application information
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SCHOLARSHIP INFORMATION',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF5946B8),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    application['name']!,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    application['organization']!,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),

                  const Divider(height: 30),

                  detailRow(
                    Icons.calendar_today_outlined,
                    'Submission Date',
                    application['date']!,
                  ),

                  const SizedBox(height: 18),

                  detailRow(
                    Icons.info_outline,
                    'Application Status',
                    status,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Status section
            const Text(
              'Application Progress',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  progressItem(
                    'Application Submitted',
                    'Your application has been submitted.',
                    true,
                  ),

                  progressItem(
                    'Under Review',
                    'Your application is being reviewed.',
                    status == 'Under Review' ||
                        status == 'Approved',
                  ),

                  progressItem(
                    'Final Decision',
                    status == 'Approved'
                        ? 'Your application has been approved.'
                        : status == 'Rejected'
                            ? 'Your application was rejected.'
                            : 'Waiting for the final decision.',
                    status == 'Approved' ||
                        status == 'Rejected',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Document checklist
            const Text(
              'Document Checklist',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  documentItem('Student Identification', true),
                  documentItem('Academic Transcript', true),
                  documentItem('Proof of Income', false),
                  documentItem('Bank Statement', false),
                ],
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Tracking details displayed above.',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5946B8),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('View Tracking Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget detailRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF5946B8)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget progressItem(
    String title,
    String description,
    bool completed,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            completed
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            color: completed
                ? const Color(0xFF15803D)
                : Colors.grey,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget documentItem(String title, bool uploaded) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(
            uploaded
                ? Icons.check_circle
                : Icons.cancel_outlined,
            color: uploaded
                ? const Color(0xFF15803D)
                : const Color(0xFFDC2626),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          Text(
            uploaded ? 'Uploaded' : 'Missing',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: uploaded
                  ? const Color(0xFF15803D)
                  : const Color(0xFFDC2626),
            ),
          ),
        ],
      ),
    );
  }
}
