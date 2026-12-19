import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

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
      'status': 'In Review',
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
    'In Review',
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
  
  double applicationProgress(String status) {
    switch (status) {
      case 'Submitted':
        return 0.33;
      case 'In Review':
        return 0.67;
      case 'Approved':
      case 'Rejected':
        return 1.0;
      default:
        return 0.0;
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Submitted':
        return const Color(0xFF4355B9);

      case 'In Review':
        return const Color(0xFFD97706);

      case 'Approved':
        return const Color(0xFF0DAB9B);

      case 'Rejected':
        return const Color(0xFFDC2626);

      default:
        return const Color(0xFF7D8799);
    }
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
        onPressed: () async {
          final result = await Navigator.push<Map<String, dynamic>>(
            context,
            MaterialPageRoute(
              builder: (context) => const NewApplicationPage(),
            ),
          );

          if (!mounted) return;

          if (result != null) {
            setState(() {
              applications.insert(0, result);
              selectedStatus = 'All';
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Application submitted successfully!'),
                backgroundColor: Color(0xFF0DAB9B),
              ),
            );
          }
        },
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
                  applications.length.toString(),
                  'Applied',
                  Icons.description_outlined,
                  const Color(0xFF4355B9),
                ),
                const SizedBox(width: 10),
                summaryCard(
                  applications.where((a) =>
                    a['status'] == 'In review'
                  ).length.toString(),
                  'In review',
                  Icons.access_time,
                  const Color(0xFFD97706),
                ),
                const SizedBox(width: 10),
                summaryCard(
                  applications.where((a) =>
                    a['status'] == 'Approved'
                  ).length.toString(),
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
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ApplicationDetailsPage(
                        application: application,
                      ),
                    ),
                  );
                },
                child: applicationCard(
                  application['name'],
                  application['organization'],
                  application['status'],
                  statusColor(application['status']),
                  applicationProgress(application['status']),
                  application['documents'],
                  application['deadline'],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class NewApplicationPage extends StatefulWidget {
  const NewApplicationPage({super.key});

  @override
  State<NewApplicationPage> createState() =>
      _NewApplicationPageState();
}

class _NewApplicationPageState extends State<NewApplicationPage> {

  final _formKey = GlobalKey<FormState>();

  String? selectedScholarship;

  final Map<String, PlatformFile?> documents = {
    'Student Identification': null,
    'Academic Transcript': null,
    'Proof of Income': null,
    'Bank Statement': null,
  };

  final nameController = TextEditingController();
  final studentIdController = TextEditingController();
  final emailController = TextEditingController();
  final cgpaController = TextEditingController();

  final List<String> scholarships = [
    'JPA Scholarship',
    'Yayasan Khazanah',
    'PETRONAS Scholarship',
  ];

  @override
  void dispose() {
    nameController.dispose();
    studentIdController.dispose();
    emailController.dispose();
    cgpaController.dispose();
    super.dispose();
  }

  Future<void> pickDocument(String documentType) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result.isNotEmpty && mounted) {
      setState(() {
        documents[documentType] = result.first;
      });
    }
  }

  Widget documentUpload(String title) {
    final file = documents[title];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        children: [
          Icon(
            file != null
                ? Icons.check_circle
                : Icons.description_outlined,
            color: file != null
                ? const Color(0xFF0DAB9B)
                : const Color(0xFF4355B9),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF172448),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  file?.name ?? 'PDF, JPG or PNG',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF7D8799),
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () => pickDocument(title),
            icon: Icon(
              file != null
                  ? Icons.edit_outlined
                  : Icons.upload_file,
              color: const Color(0xFF4355B9),
            ),
          ),
        ],
      ),
    );
  }

  Widget inputField(
    String label,
    String hint,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    }) {
      return Padding(
       padding: const EdgeInsets.only(bottom: 18), 
       child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
            ),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }

          if (label == 'Email Address') {
            final emailRegex = RegExp(
              r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
            );

            if (!emailRegex.hasMatch(value.trim())) {
              return 'Please enter a valid email address';
            }
          }

          if (label == 'CGPA') {
            final cgpa = double.tryParse(value.trim());

            if (cgpa == null || cgpa < 0 || cgpa > 4.00) {
              return 'Please enter a valid CGPA (0.00 - 4.00)';
            }
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Application'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Apply for a scholarship',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172448),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Complete your information and upload '
                'the required documents.',
                style: TextStyle(
                  color: Color(0xFF7D8799),
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Scholarship Selection',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172448),
                ),
              ),

              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                initialValue: selectedScholarship,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Select scholarship',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: scholarships.map((scholarship) {
                  return DropdownMenuItem(
                    value: scholarship,
                    child: Text(scholarship),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedScholarship = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a scholarship';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 28),

              const Text(
                'Student Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172448),
                ),
              ),

              const SizedBox(height: 16),

              inputField(
                'Full Name',
                'Enter your full name',
                nameController,
              ),

              inputField(
                'Student ID',
                'Enter your student ID',
                studentIdController,
              ),

              inputField(
                'Email Address',
                'Enter your email',
                emailController,
                keyboardType: TextInputType.emailAddress,
              ),

              inputField(
                'CGPA',
                'Enter your CGPA',
                cgpaController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Required Documents',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172448),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Upload the required supporting documents.',
                style: TextStyle(
                  color: Color(0xFF7D8799),
                ),
              ),

              const SizedBox(height: 16),

              ...documents.keys.map(
                (title) => documentUpload(title),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4355B9),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }

                    if (documents.values.any((file) => file == null)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please upload all required documents.',
                          ),
                        ),
                      );
                      return;
                    }

                    final result = await Navigator.push<Map<String, dynamic>>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ApplicationReviewPage(
                          scholarship: selectedScholarship!,
                          name: nameController.text,
                          studentId: studentIdController.text,
                          email: emailController.text,
                          cgpa: cgpaController.text,
                          documents: documents,
                        ),
                      ),
                    );

                    if (!context.mounted) return;

                    if (result != null) {
                      Navigator.pop(context, result);
                    }
                  },
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class ApplicationReviewPage extends StatelessWidget {
  final String scholarship;
  final String name;
  final String studentId;
  final String email;
  final String cgpa;
  final Map<String, PlatformFile?> documents;

  const ApplicationReviewPage({
    super.key,
    required this.scholarship,
    required this.name,
    required this.studentId,
    required this.email,
    required this.cgpa,
    required this.documents,
  });

  Widget reviewItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF7D8799),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF172448),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Application'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Review your application',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please verify your information before submitting.',
              style: TextStyle(
                color: Color(0xFF7D8799),
              ),
            ),
            const SizedBox(height: 24),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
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
                  reviewItem('Scholarship', scholarship),
                  reviewItem('Full Name', name),
                  reviewItem('Student ID', studentId),
                  reviewItem('Email Address', email),
                  reviewItem('CGPA', cgpa),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Uploaded Documents',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),

            const SizedBox(height: 12),

            ...documents.entries.map((entry) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.check_circle,
                  color: Color(0xFF0DAB9B),
                ),
                title: Text(entry.key),
                subtitle: Text(
                  entry.value?.name ?? 'Not uploaded',
                ),
              );
            }),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4355B9),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (dialogContext) {
                      return AlertDialog(
                        title: const Text('Confirm Submission'),
                        content: const Text(
                          'Are you sure you want to submit this application?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                            },
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(dialogContext);

                              final newApplication = <String, dynamic>{
                                'name': scholarship,
                                'submissionDate':
                                    '${DateTime.now().day.toString().padLeft(2, '0')}/'
                                    '${DateTime.now().month.toString().padLeft(2, '0')}/'
                                    '${DateTime.now().year}',
                                'organization': switch (scholarship) {
                                  'JPA Scholarship' => 'Jabatan Perkhidmatan Awam',
                                  'Yayasan Khazanah' => 'Yayasan Khazanah',
                                  'PETRONAS Scholarship' => 'PETRONAS',
                                  _ => 'Not available',
                                },
                                'status': 'Submitted',
                                'color': const Color(0xFF4355B9),
                                'progress': 0.40,
                                'documents': '${documents.values.where((file) => file != null).length} of ${documents.length} documents',
                                'deadline': 'Not available',
                                'studentName': name,
                                'studentId': studentId,
                                'email': email,
                                'cgpa': cgpa,
                                'uploadedDocuments': documents.map(
                                  (key, value) => MapEntry(key, value?.name),
                                ),
                              };

                              Navigator.pop(context, newApplication);
                            },
                            child: const Text('Confirm'),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: const Text(
                  'Submit Application',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class ApplicationDetailsPage extends StatelessWidget {
  final Map<String, dynamic> application;

  const ApplicationDetailsPage({
    super.key,
    required this.application,
  });

  Widget timelineItem(
    String title,
    String description,
    bool completed, {
    bool isLast = false,
  }) {
    final color = completed
        ? const Color(0xFF0DAB9B)
        : const Color(0xFFCBD5E1);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              completed
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: color,
              size: 26,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 48,
                color: color,
              ),
          ],
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF172448),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF7D8799),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget detailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF7D8799),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF172448),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uploadedDocuments =
        application['uploadedDocuments'] as Map?;

    final status = application['status'];

    final isUnderReview =
        status == 'In Review' ||
        status == 'Approved' ||
        status == 'Rejected';

    final isCompleted =
        status == 'Approved' ||
        status == 'Rejected';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              application['name'],
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              application['organization'],
              style: const TextStyle(
                color: Color(0xFF7D8799),
              ),
            ),

            const SizedBox(height: 24),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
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
                  detailItem(
                    'Application Status',
                    application['status'],
                  ),
                  detailItem(
                    'Submission Date',
                    application['submissionDate'] ?? 'Not available',
                  ),
                  detailItem(
                    'Full Name',
                    application['studentName'] ?? 'Not available',
                  ),
                  detailItem(
                    'Student ID',
                    application['studentId'] ?? 'Not available',
                  ),
                  detailItem(
                    'Email Address',
                    application['email'] ?? 'Not available',
                  ),
                  detailItem(
                    'CGPA',
                    application['cgpa'] ?? 'Not available',
                  ),
                  detailItem(
                    'Deadline',
                    application['deadline'] ?? 'Not available',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Application Progress',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFE5E7EB),
                ),
              ),
              child: Column(
                children: [
                  timelineItem(
                    'Submitted',
                    'Application successfully submitted.',
                    true,
                  ),

                  timelineItem(
                    'In Review',
                    isUnderReview
                        ? 'Application review stage reached.'
                        : 'Waiting for application review.',
                    isUnderReview,
                  ),

                  timelineItem(
                    'Final Decision',
                    status == 'Approved'
                        ? 'Your application has been approved.'
                        : status == 'Rejected'
                            ? 'Your application has been rejected.'
                            : 'Waiting for final decision.',
                    isCompleted,
                    isLast: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Uploaded Documents',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),

            const SizedBox(height: 12),

            if (uploadedDocuments == null ||
                uploadedDocuments.isEmpty)
              const Text('No document details available.')
            else
              ...uploadedDocuments.entries.map((entry) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.description_outlined,
                    color: Color(0xFF0DAB9B),
                  ),
                  title: Text(entry.key.toString()),
                  subtitle: Text(
                    entry.value?.toString() ?? 'Not uploaded',
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}