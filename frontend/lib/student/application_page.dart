import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

import '../core/api_config.dart';

const Color primaryBlue = Color(0xFF4355B9);
const Color secondaryTeal = Color(0xFF0DAB9B);
const Color navy = Color(0xFF172448);
const Color grey = Color(0xFF7D8799);
const Color lightBorder = Color(0xFFE5E7EB);

class MyApplicationsPage extends StatefulWidget {
  const MyApplicationsPage({super.key});

  @override
  State<MyApplicationsPage> createState() =>
      _MyApplicationsPageState();
}

class _MyApplicationsPageState extends State<MyApplicationsPage> {
  String selectedStatus = 'All';

  List<Map<String, dynamic>> applications = [];
  bool isLoading = true;
  String? loadError;

  final List<String> statuses = [
    'All',
    'Submitted',
    'Shortlisted',
    'In Review',
    'Approved',
    'Rejected',
  ];

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  double _statusProgress(String status) {
    switch (status) {
      case 'Submitted':
        return 0.25;
      case 'Shortlisted':
        return 0.50;
      case 'In Review':
        return 0.75;
      case 'Approved':
      case 'Rejected':
        return 1.0;
      default:
        return 0.25;
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      case 'In Review':
        return Colors.orange;
      case 'Shortlisted':
        return secondaryTeal;
      default:
        return primaryBlue;
    }
  }

  Future<void> _loadApplications() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      loadError = null;
    });

    try {
      final res = await http
          .get(
            Uri.parse(
              '$baseUrl/students/$demoStudentId/applications',
            ),
          )
          .timeout(const Duration(seconds: 8));

      if (res.statusCode != 200) {
        throw Exception('Server error ${res.statusCode}');
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;

      final items = (data['applications'] as List).map((raw) {
        final m = raw as Map<String, dynamic>;
        final status =
            (m['tracking_status'] ?? 'Submitted').toString();

        return <String, dynamic>{
          'application_ID': m['application_ID'],
          'scholarship_ID': m['scholarship_ID'],
          'name': (m['title'] ?? 'Scholarship').toString(),
          'organization':
              (m['organization'] ?? 'Sponsor').toString(),
          'status': status,
          'date':
              (m['submission_date'] ?? 'Not available').toString(),
          'progress': _statusProgress(status),
          'color': statusColor(status),
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        applications = items;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError =
            'Could not load applications. Is the backend running?';
      });
    }
  }

  List<Map<String, dynamic>> get filteredApplications {
    if (selectedStatus == 'All') {
      return applications;
    }

    return applications
        .where((application) =>
            application['status'] == selectedStatus)
        .toList();
  }

  Future<void> openNewApplication() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NewApplicationPage(),
      ),
    );

    if (!mounted) return;

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        applications.insert(0, result);
      });
    }

    await _loadApplications();
  }

  Future<void> _openDetails(
    Map<String, dynamic> application,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ApplicationDetailsPage(
          application: application,
        ),
      ),
    );

    if (!mounted) return;
    await _loadApplications();
  }

  @override
  Widget build(BuildContext context) {
    final submitted = applications
        .where((a) => a['status'] == 'Submitted')
        .length;

    final shortlisted = applications
        .where((a) => a['status'] == 'Shortlisted')
        .length;

    final approved = applications
        .where((a) => a['status'] == 'Approved')
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Applications',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: isLoading ? null : _loadApplications,
            tooltip: 'Refresh applications',
            icon: const Icon(
              Icons.refresh,
              color: navy,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadApplications,
          color: primaryBlue,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Track your scholarship applications',
                  style: TextStyle(
                    color: grey,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'Submitted',
                        submitted.toString(),
                        primaryBlue,
                        Icons.send_outlined,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _summaryCard(
                        'Shortlisted',
                        shortlisted.toString(),
                        secondaryTeal,
                        Icons.star_outline,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _summaryCard(
                        'Approved',
                        approved.toString(),
                        Colors.green,
                        Icons.check_circle_outline,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                const Text(
                  'Your Applications',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),

                const SizedBox(height: 14),

                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: statuses.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final status = statuses[index];
                      final isSelected =
                          selectedStatus == status;

                      return ChoiceChip(
                        label: Text(status),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() {
                            selectedStatus = status;
                          });
                        },
                        selectedColor: primaryBlue,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : grey,
                          fontWeight: FontWeight.w600,
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? primaryBlue
                              : lightBorder,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 18),

                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (loadError != null)
                  Column(
                    children: [
                      Text(
                        loadError!,
                        style: const TextStyle(color: grey),
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: _loadApplications,
                        child: const Text('Try again'),
                      ),
                    ],
                  )
                else if (filteredApplications.isEmpty)
                  _emptyState()
                else
                  ...filteredApplications.map(
                    (application) =>
                        _applicationCard(application),
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openNewApplication,
        backgroundColor: primaryBlue,
        icon: const Icon(
          Icons.add,
          color: Colors.white,
        ),
        label: const Text(
          'New Application',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _summaryCard(
    String title,
    String count,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lightBorder),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            count,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _applicationCard(
    Map<String, dynamic> application,
  ) {
    final status = application['status'] as String;
    final color = statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryBlue.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.school_outlined,
                  color: primaryBlue,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      application['organization'],
                      style: const TextStyle(
                        color: grey,
                        fontSize: 12,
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
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Application Progress',
                style: TextStyle(
                  color: grey,
                  fontSize: 12,
                ),
              ),
              Text(
                '${((application['progress'] as num).toDouble() * 100).round()}%',
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          LinearProgressIndicator(
            value: (application['progress'] as num).toDouble(),
            backgroundColor: lightBorder,
            color: color,
            minHeight: 7,
            borderRadius: BorderRadius.circular(10),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: grey,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Applied on ${application['date']}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: grey,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _openDetails(application),
                child: const Text(
                  'View Details',
                  style: TextStyle(
                    color: primaryBlue,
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

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lightBorder),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 48,
            color: grey,
          ),
          SizedBox(height: 12),
          Text(
            'No applications found',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Your applications will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: grey),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// NEW APPLICATION PAGE
// ============================================================

class NewApplicationPage extends StatefulWidget {
  const NewApplicationPage({super.key});

  @override
  State<NewApplicationPage> createState() =>
      _NewApplicationPageState();
}

class _NewApplicationPageState
    extends State<NewApplicationPage> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final cgpaController = TextEditingController();

  String? selectedScholarship;

  final List<String> scholarships = [
    'JPA Scholarship',
    'Yayasan Khazanah Scholarship',
    'PETRONAS Education Sponsorship',
  ];

  final Map<String, PlatformFile?> uploadedDocuments = {
    'Student Identification': null,
    'Academic Transcript': null,
    'Proof of Income': null,
    'Bank Statement': null,
  };

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    cgpaController.dispose();
    super.dispose();
  }

  Future<void> pickDocument(String documentName) async {
    final result = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
  );
  
  if (result.isEmpty) return;

  if (!mounted) return;

  setState(() {
    uploadedDocuments[documentName] = result.first;
  });
}

  void reviewApplication() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    if (selectedScholarship == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a scholarship.'),
        ),
      );
      return;
    }

    final missingDocuments = uploadedDocuments.entries
        .where((entry) => entry.value == null)
        .map((entry) => entry.key)
        .toList();

    if (missingDocuments.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please upload: ${missingDocuments.join(', ')}',
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ApplicationReviewPage(
          studentName: nameController.text.trim(),
          email: emailController.text.trim(),
          cgpa: cgpaController.text.trim(),
          scholarship: selectedScholarship!,
          documents: uploadedDocuments,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        title: const Text(
          'New Application',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: navy),
      ),
      body: SafeArea(
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Personal Information',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 16),

                _inputField(
                  controller: nameController,
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  icon: Icons.person_outline,
                ),

                const SizedBox(height: 16),

                _inputField(
                  controller: emailController,
                  label: 'Email Address',
                  hint: 'Enter your email address',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email address.';
                    }
                    if (!value.contains('@') ||
                        !value.contains('.')) {
                      return 'Please enter a valid email address.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                _inputField(
                  controller: cgpaController,
                  label: 'Current CGPA',
                  hint: 'Example: 3.50',
                  icon: Icons.school_outlined,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final cgpa = double.tryParse(value ?? '');

                    if (cgpa == null ||
                        cgpa < 0 ||
                        cgpa > 4) {
                      return 'Enter a valid CGPA between 0 and 4.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 28),

                const Text(
                  'Scholarship Selection',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: selectedScholarship,
                  decoration: InputDecoration(
                    hintText: 'Select a scholarship',
                    prefixIcon: const Icon(
                      Icons.card_giftcard_outlined,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: scholarships.map((scholarship) {
                    return DropdownMenuItem(
                      value: scholarship,
                      child: Text(
                        scholarship,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedScholarship = value;
                    });
                  },
                ),

                const SizedBox(height: 28),

                const Text(
                  'Required Documents',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Upload the following documents in PDF, JPG or PNG format.',
                  style: TextStyle(
                    color: grey,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 16),

                ...uploadedDocuments.keys.map(
                  (documentName) =>
                      _documentUploadCard(documentName),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: reviewApplication,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Review Application',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator ??
              (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'This field is required.';
                }
                return null;
              },
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _documentUploadCard(String documentName) {
    final file = uploadedDocuments[documentName];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: lightBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            file == null
                ? Icons.insert_drive_file_outlined
                : Icons.check_circle,
            color: file == null ? grey : Colors.green,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  documentName,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  file?.name ?? 'No file selected',
                  style: const TextStyle(
                    color: grey,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => pickDocument(documentName),
            child: Text(
              file == null ? 'Upload' : 'Change',
              style: const TextStyle(
                color: primaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// APPLICATION REVIEW PAGE
// ============================================================

class ApplicationReviewPage extends StatelessWidget {
  final String studentName;
  final String email;
  final String cgpa;
  final String scholarship;
  final Map<String, PlatformFile?> documents;

  const ApplicationReviewPage({
    super.key,
    required this.studentName,
    required this.email,
    required this.cgpa,
    required this.scholarship,
    required this.documents,
  });

  void confirmSubmission(BuildContext context) {
    final application = <String, dynamic>{
      'name': scholarship,
      'organization': scholarship.contains('JPA')
          ? 'Public Service Department'
          : scholarship.contains('PETRONAS')
              ? 'PETRONAS'
              : 'Yayasan Khazanah',
      'status': 'Submitted',
      'date': 'Today',
      'progress': 0.25,
      'color': primaryBlue,
      'studentName': studentName,
      'email': email,
      'cgpa': cgpa,
      'uploadedDocuments': documents,
    };

    Navigator.popUntil(
      context,
      (route) => route.isFirst,
    );

    Navigator.pop(context, application);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        title: const Text(
          'Review Application',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: navy),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.fact_check_outlined,
                color: primaryBlue,
                size: 45,
              ),
              const SizedBox(height: 12),
              const Text(
                'Check Your Information',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please make sure your details and documents are correct before submitting.',
                style: TextStyle(color: grey),
              ),

              const SizedBox(height: 24),

              _reviewSection(
                'Personal Information',
                [
                  _reviewRow('Full Name', studentName),
                  _reviewRow('Email Address', email),
                  _reviewRow('Current CGPA', cgpa),
                ],
              ),

              const SizedBox(height: 16),

              _reviewSection(
                'Scholarship',
                [
                  _reviewRow(
                    'Selected Scholarship',
                    scholarship,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              _reviewSection(
                'Uploaded Documents',
                documents.entries.map((entry) {
                  return _reviewRow(
                    entry.key,
                    entry.value?.name ?? 'Not uploaded',
                  );
                }).toList(),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => confirmSubmission(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Confirm Submission',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reviewSection(
    String title,
    List<Widget> children,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// APPLICATION DETAILS PAGE
// ============================================================

class ApplicationDetailsPage extends StatelessWidget {
  final Map<String, dynamic> application;

  const ApplicationDetailsPage({
    super.key,
    required this.application,
  });

  @override
  Widget build(BuildContext context) {
    final status = application['status'] as String;

    final documents =
        application['uploadedDocuments']
            as Map<String, PlatformFile?>?;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        title: const Text(
          'Application Details',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: navy),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: lightBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.school_outlined,
                      color: primaryBlue,
                      size: 36,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      application['name'],
                      style: const TextStyle(
                        color: navy,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      application['organization'],
                      style: const TextStyle(color: grey),
                    ),
                    const SizedBox(height: 16),
                    _statusBadge(status),
                    const SizedBox(height: 16),
                    Text(
                      'Applied on ${application['date']}',
                      style: const TextStyle(
                        color: grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Application Timeline',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),

              const SizedBox(height: 16),

              _timelineItem(
                'Application Created',
                'Your application has been submitted.',
                true,
                Icons.check_circle,
              ),

              _timelineItem(
                'Shortlisted',
                status == 'Shortlisted'
                    ? 'Your application has been shortlisted by the sponsor.'
                    : 'Waiting for the sponsor to shortlist your application.',
                status == 'Shortlisted' ||
                    status == 'In Review' ||
                    status == 'Approved',
                Icons.star_outline,
              ),

              _timelineItem(
                'Under Review',
                status == 'In Review'
                    ? 'Your application is being reviewed.'
                    : 'Pending review.',
                status == 'In Review' ||
                    status == 'Approved',
                Icons.rate_review_outlined,
              ),

              _timelineItem(
                'Final Decision',
                status == 'Approved'
                    ? 'Congratulations! Your application was approved.'
                    : status == 'Rejected'
                        ? 'Your application was not successful.'
                        : 'Waiting for the final decision.',
                status == 'Approved' || status == 'Rejected',
                status == 'Approved'
                    ? Icons.celebration_outlined
                    : Icons.flag_outlined,
              ),

              const SizedBox(height: 24),

              const Text(
                'Applicant Information',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),

              const SizedBox(height: 12),

              _detailCard(
                'Full Name',
                application['studentName'] ?? 'Not available',
              ),
              _detailCard(
                'Email Address',
                application['email'] ?? 'Not available',
              ),
              _detailCard(
                'CGPA',
                application['cgpa'] ?? 'Not available',
              ),

              const SizedBox(height: 24),

              const Text(
                'Uploaded Documents',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),

              const SizedBox(height: 12),

              if (documents == null)
                const Text(
                  'No document details available.',
                  style: TextStyle(color: grey),
                )
              else
                ...documents.entries.map(
                  (entry) => _detailCard(
                    entry.key,
                    entry.value?.name ?? 'Not uploaded',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color color;

    switch (status) {
      case 'Approved':
        color = Colors.green;
        break;
      case 'Rejected':
        color = Colors.red;
        break;
      case 'In Review':
        color = Colors.orange;
        break;
      case 'Shortlisted':
        color = secondaryTeal;
        break;
      default:
        color = primaryBlue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _timelineItem(
    String title,
    String description,
    bool completed,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            completed ? Icons.check_circle : icon,
            color: completed ? secondaryTeal : grey,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: grey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailCard(String label, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}