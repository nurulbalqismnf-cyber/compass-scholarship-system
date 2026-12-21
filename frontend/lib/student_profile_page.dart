import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class StudentProfilePage extends StatefulWidget {
  const StudentProfilePage({super.key});

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage> {
  static const Color navy = Color(0xFF172448);
  static const Color primary = Color(0xFF4355B9);
  static const Color teal = Color(0xFF0DAB9B);
  static const Color muted = Color(0xFF7D8799);
  static const Color pageBackground = Color(0xFFF7F8FC);
  static const Color border = Color(0xFFE7EAF1);

  // DOSM 2024 national monthly household gross-income thresholds.
  // These are indicative profile labels, not automatic scholarship eligibility.
  static const double b40UpperLimit = 5860;
  static const double m40UpperLimit = 12680;

  // Starter programme list, sorted alphabetically.
  // Replace or add items here to match the actual universities supported by COMPASS.
  static final List<String> courseOptions = [
    'Accounting',
    'Actuarial Science',
    'Artificial Intelligence',
    'Banking and Finance',
    'Biochemistry',
    'Biomedical Science',
    'Biotechnology',
    'Business Administration',
    'Chemical Engineering',
    'Civil Engineering',
    'Communication',
    'Computer Science',
    'Data Science',
    'Dentistry',
    'Economics',
    'Education',
    'Electrical and Electronic Engineering',
    'Environmental Science',
    'Finance',
    'Information Systems',
    'Information Technology',
    'Law',
    'Mechanical Engineering',
    'Medicine',
    'Pharmacy',
    'Psychology',
    'Software Engineering',
    'Statistics',
    'Other / Not listed',
  ]..sort();

  // Student ID 1 is Fara Aulia. Other values are left blank until loaded
  // from the database or entered by the student; no sample CGPA/income is invented.
  final Map<String, String> values = {
    'studentName': 'Fara Aulia',
    'gender': '',
    'nationality': '',
    'homeAddress': '',
    'maritalStatus': '',
    'email': '',
    'phone': '',
    'course': '',
    'academicRecord': '',
    'cgpa': '',
    'householdIncome': '',
    'financialInformation': '',
    'skills': '',
    'extracurricular': '',
    'experience': '',
  };

  final Map<String, String> documents = {};

  String get householdCategory {
    final income = double.tryParse(values['householdIncome'] ?? '');
    if (income == null || income < 0) return 'Not calculated';
    if (income < b40UpperLimit) return 'B40';
    if (income < m40UpperLimit) return 'M40';
    return 'T20';
  }

  String get householdRange {
    switch (householdCategory) {
      case 'B40':
        return 'Below RM5,860 per month';
      case 'M40':
        return 'RM5,860 – RM12,679 per month';
      case 'T20':
        return 'RM12,680 or more per month';
      default:
        return 'Enter monthly household income';
    }
  }

  int get completion {
    const requiredKeys = [
      'studentName',
      'gender',
      'nationality',
      'homeAddress',
      'maritalStatus',
      'course',
      'academicRecord',
      'cgpa',
      'householdIncome',
      'skills',
      'extracurricular',
      'experience',
    ];

    final completed = requiredKeys
        .where((key) => (values[key] ?? '').trim().isNotEmpty)
        .length;

    return (completed / requiredKeys.length * 100).round();
  }

  String get _studentInitials {
    final name = (values['studentName'] ?? '').trim();
    if (name.isEmpty) return 'ST';
    final parts = name.split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'.toUpperCase();
  }

  String _status(List<String> keys) {
    final count = keys
        .where((key) => (values[key] ?? '').trim().isNotEmpty)
        .length;

    if (count == keys.length) return 'Completed';
    if (count > 0) return 'In progress';
    return 'Not started';
  }

  Color _statusColor(String status) {
    if (status == 'Completed') return const Color(0xFF16845B);
    if (status == 'In progress') return const Color(0xFFB7791F);
    return muted;
  }

  Future<void> _editSection({
    required String title,
    required String description,
    required IconData icon,
    required List<_ProfileField> fields,
    bool includeCourseDropdown = false,
    bool includeIncomeCategory = false,
  }) async {
    final result = await Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(
        builder: (_) => _ProfileEditorPage(
          title: title,
          description: description,
          icon: icon,
          fields: fields,
          initialValues: Map<String, String>.from(values),
          courseOptions: courseOptions,
          includeCourseDropdown: includeCourseDropdown,
          includeIncomeCategory: includeIncomeCategory,
        ),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      values.addAll(result);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated for this session.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openDocuments() async {
    final result = await Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(
        builder: (_) => _DocumentCentrePage(
          initialDocuments: Map<String, String>.from(documents),
        ),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      documents
        ..clear()
        ..addAll(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: pageBackground,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Account for the 20px page padding on both sides before sizing cards.
          // This prevents the second card from wrapping unexpectedly on desktop.
          final availableWidth = (constraints.maxWidth - 40)
              .clamp(0.0, 1000.0)
              .toDouble();
          final isWide = availableWidth >= 720;
          final cardWidth = isWide
              ? (availableWidth - 14) / 2
              : availableWidth;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Student Profile',
                      style: TextStyle(
                        color: navy,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Keep your information updated for better scholarship matching.',
                      style: TextStyle(color: muted, fontSize: 13),
                    ),
                    const SizedBox(height: 18),
                    _profileHeader(),
                    const SizedBox(height: 22),
                    const Text(
                      'PROFILE SECTIONS',
                      style: TextStyle(
                        color: muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: _sectionCard(
                            title: 'Personal Information',
                            subtitle: values['studentName']!.isEmpty
                                ? 'Full name, gender, nationality and contact details'
                                : '${values['studentName']} · Identity and contact details',
                            icon: Icons.person_outline_rounded,
                            color: primary,
                            status: _status([
                              'studentName',
                              'gender',
                              'nationality',
                              'homeAddress',
                              'maritalStatus',
                            ]),
                            onTap: () => _editSection(
                              title: 'Personal Information',
                              description: 'Enter your details accurately. Your full name should match the name printed on your IC.',
                              icon: Icons.person_outline_rounded,
                              fields: const [
                                _ProfileField(
                                  'Full name (as stated on IC)',
                                  'studentName',
                                  required: true,
                                  hint: 'Enter your full name exactly as printed on your IC',
                                ),
                                _ProfileField(
                                  'Gender',
                                  'gender',
                                  required: true,
                                  options: ['Female', 'Male', 'Other', 'Prefer not to say'],
                                ),
                                _ProfileField(
                                  'Nationality',
                                  'nationality',
                                  required: true,
                                  hint: 'e.g. Malaysian',
                                ),
                                _ProfileField(
                                  'Home address',
                                  'homeAddress',
                                  required: true,
                                  maxLines: 3,
                                  hint: 'Enter your full residential address',
                                ),
                                _ProfileField(
                                  'Marital status',
                                  'maritalStatus',
                                  required: true,
                                  options: [
                                    'Single',
                                    'Married',
                                    'Divorced',
                                    'Widowed',
                                    'Prefer not to say',
                                  ],
                                ),
                                _ProfileField(
                                  'Email address',
                                  'email',
                                  keyboardType: TextInputType.emailAddress,
                                ),
                                _ProfileField(
                                  'Phone number',
                                  'phone',
                                  keyboardType: TextInputType.phone,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _sectionCard(
                            title: 'Academic Information',
                            subtitle: values['course']!.isEmpty
                                ? 'Course, academic record and CGPA'
                                : '${values['course']} · CGPA ${values['cgpa']!.isEmpty ? 'not added' : values['cgpa']}',
                            icon: Icons.school_outlined,
                            color: teal,
                            status: _status(['course', 'academicRecord', 'cgpa']),
                            onTap: () => _editSection(
                              title: 'Academic Information',
                              description: 'Add your programme, academic background and current CGPA.',
                              icon: Icons.school_outlined,
                              includeCourseDropdown: true,
                              fields: const [
                                _ProfileField('Academic record / highlights', 'academicRecord',
                                    required: true, maxLines: 3,
                                    hint: 'e.g. Strong results in software engineering and databases'),
                                _ProfileField('Current CGPA', 'cgpa',
                                    required: true,
                                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                                    hint: 'Enter a value from 0.00 to 4.00'),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _sectionCard(
                            title: 'Financial Information',
                            subtitle: values['householdIncome']!.isEmpty
                                ? 'Enter household income to calculate category'
                                : 'RM ${values['householdIncome']} monthly · $householdCategory',
                            icon: Icons.account_balance_wallet_outlined,
                            color: const Color(0xFFD97706),
                            status: _status(['householdIncome']),
                            onTap: () => _editSection(
                              title: 'Financial Information',
                              description: 'Your household category is calculated automatically from monthly household income.',
                              icon: Icons.account_balance_wallet_outlined,
                              includeIncomeCategory: true,
                              fields: const [
                                _ProfileField(
                                  'Monthly household income (RM)',
                                  'householdIncome',
                                  required: true,
                                  keyboardType: TextInputType.number,
                                  hint: 'e.g. 4200',
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _sectionCard(
                            title: 'Skills & Experience',
                            subtitle: 'Skills, activities and work experience',
                            icon: Icons.workspace_premium_outlined,
                            color: const Color(0xFF8B5CF6),
                            status: _status(['skills', 'extracurricular', 'experience']),
                            onTap: () => _editSection(
                              title: 'Skills & Experience',
                              description: 'Add information that can help scholarship matching.',
                              icon: Icons.workspace_premium_outlined,
                              fields: const [
                                _ProfileField('Skills', 'skills',
                                    required: true, maxLines: 3,
                                    hint: 'e.g. Python, Java, SQL, machine learning'),
                                _ProfileField('Extracurricular activities', 'extracurricular',
                                    required: true, maxLines: 3,
                                    hint: 'e.g. Coding club mentor, volunteer tutor'),
                                _ProfileField('Work / internship experience', 'experience',
                                    required: true, maxLines: 3,
                                    hint: 'e.g. Web developer intern'),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _documentCard(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _privacyNote(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _profileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE1E7FF)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Text(
                  _studentInitials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      values['studentName']!.isEmpty ? 'Student Name' : values['studentName']!,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Student ID: 1',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.verified_user_outlined, color: teal, size: 21),
            ],
          ),
          const SizedBox(height: 19),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Profile completion',
                style: TextStyle(color: navy, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Text(
                '$completion%',
                style: const TextStyle(color: teal, fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: completion / 100,
              minHeight: 8,
              backgroundColor: Colors.white,
              color: teal,
            ),
          ),
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Complete your key details to improve scholarship recommendations.',
              style: TextStyle(color: muted, fontSize: 11, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String status,
    required VoidCallback onTap,
  }) {
    final statusColor = _statusColor(status);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 126),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 37,
                    height: 37,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right_rounded, color: muted),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(color: navy, fontSize: 14, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: muted, fontSize: 11, height: 1.35),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    status,
                    style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  const Text(
                    'Edit',
                    style: TextStyle(color: primary, fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _documentCard() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: _openDocuments,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 126),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 37,
                    height: 37,
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(Icons.folder_open_outlined, color: primary, size: 20),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right_rounded, color: muted),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Supporting Documents',
                style: TextStyle(color: navy, fontSize: 14, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                documents.isEmpty
                    ? 'Keep your transcript and supporting documents here.'
                    : '${documents.length} document(s) selected.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: muted, fontSize: 11, height: 1.35),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.circle, size: 7, color: documents.isEmpty ? muted : teal),
                  const SizedBox(width: 6),
                  Text(
                    documents.isEmpty ? 'Not started' : '${documents.length} selected',
                    style: TextStyle(
                      color: documents.isEmpty ? muted : teal,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'Manage',
                    style: TextStyle(color: primary, fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _privacyNote() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(13),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: primary, size: 18),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Your financial category is an estimate based on household income. Scholarship providers may use different eligibility rules and supporting documents.',
              style: TextStyle(color: Color(0xFF354477), fontSize: 11, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileField {
  final String label;
  final String key;
  final String? hint;
  final bool required;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<String>? options;

  const _ProfileField(
    this.label,
    this.key, {
    this.hint,
    this.required = false,
    this.maxLines = 1,
    this.keyboardType,
    this.options,
  });
}

class _ProfileEditorPage extends StatefulWidget {
  final String title;
  final String description;
  final IconData icon;
  final List<_ProfileField> fields;
  final Map<String, String> initialValues;
  final List<String> courseOptions;
  final bool includeCourseDropdown;
  final bool includeIncomeCategory;

  const _ProfileEditorPage({
    required this.title,
    required this.description,
    required this.icon,
    required this.fields,
    required this.initialValues,
    required this.courseOptions,
    this.includeCourseDropdown = false,
    this.includeIncomeCategory = false,
  });

  @override
  State<_ProfileEditorPage> createState() => _ProfileEditorPageState();
}

class _ProfileEditorPageState extends State<_ProfileEditorPage> {
  static const Color navy = Color(0xFF172448);
  static const Color primary = Color(0xFF4355B9);
  static const Color teal = Color(0xFF0DAB9B);
  static const Color muted = Color(0xFF7D8799);

  late final Map<String, TextEditingController> controllers;
  final Map<String, String?> selectedDropdownValues = {};
  String? selectedCourse;
  late final TextEditingController otherCourseController;

  @override
  void initState() {
    super.initState();
    controllers = {
      for (final field in widget.fields)
        field.key: TextEditingController(text: widget.initialValues[field.key] ?? ''),
    };

    for (final field in widget.fields) {
      if (field.options != null) {
        final savedValue = widget.initialValues[field.key];
        selectedDropdownValues[field.key] =
            field.options!.contains(savedValue) ? savedValue : null;
      }
    }

    otherCourseController = TextEditingController();
    if (widget.includeCourseDropdown) {
      final savedCourse = widget.initialValues['course'] ?? '';
      if (widget.courseOptions.contains(savedCourse)) {
        selectedCourse = savedCourse;
      } else if (savedCourse.isNotEmpty) {
        selectedCourse = 'Other / Not listed';
        otherCourseController.text = savedCourse;
      }
    }
  }

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    otherCourseController.dispose();
    super.dispose();
  }

  double? get _income {
    return double.tryParse(controllers['householdIncome']?.text.trim() ?? '');
  }

  String get _category {
    final income = _income;
    if (income == null || income < 0) return 'Not calculated';
    if (income < 5860) return 'B40';
    if (income < 12680) return 'M40';
    return 'T20';
  }

  String get _categoryRange {
    switch (_category) {
      case 'B40':
        return 'Below RM5,860 per month';
      case 'M40':
        return 'RM5,860 – RM12,679 per month';
      case 'T20':
        return 'RM12,680 or more per month';
      default:
        return 'Enter your monthly household income above.';
    }
  }

  void _save() {
    final result = <String, String>{};

    for (final field in widget.fields) {
      final value = field.options != null
          ? (selectedDropdownValues[field.key] ?? '')
          : controllers[field.key]!.text.trim();

      if (field.required && value.isEmpty) {
        _showError('Please complete ${field.label.toLowerCase()}.');
        return;
      }

      if (field.key == 'cgpa' && value.isNotEmpty) {
        final cgpa = double.tryParse(value);
        if (cgpa == null || cgpa < 0 || cgpa > 4) {
          _showError('Enter a valid CGPA between 0.00 and 4.00.');
          return;
        }
      }

      if (field.key == 'householdIncome' && value.isNotEmpty) {
        final income = double.tryParse(value);
        if (income == null || income < 0) {
          _showError('Enter a valid household income.');
          return;
        }
      }

      result[field.key] = value;
    }

    if (widget.includeCourseDropdown) {
      if (selectedCourse == null) {
        _showError('Please select your course or programme.');
        return;
      }
      result['course'] = selectedCourse == 'Other / Not listed'
          ? otherCourseController.text.trim()
          : selectedCourse!;

      if (selectedCourse == 'Other / Not listed' &&
          otherCourseController.text.trim().isEmpty) {
        _showError('Please enter your course or programme.');
        return;
      }
    }

    if (widget.includeIncomeCategory) {
      result['financialInformation'] =
          _category == 'Not calculated' ? '' : _category;
    }

    Navigator.of(context).pop(result);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: navy,
        elevation: 0,
        title: Text(
          widget.title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(color: primary, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE7EAF1)),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: widget.icon == Icons.account_balance_wallet_outlined
                      ? const Color(0xFFFFF7E8)
                      : const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    Icon(widget.icon, color: widget.icon == Icons.account_balance_wallet_outlined ? const Color(0xFFD97706) : primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.description,
                        style: const TextStyle(color: navy, fontSize: 12, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (widget.includeCourseDropdown) ...[
                _label('Course / Programme', required: true),
                const SizedBox(height: 7),
                DropdownButtonFormField<String>(
                  value: selectedCourse,
                  isExpanded: true,
                  decoration: _inputDecoration('Select your course'),
                  items: widget.courseOptions
                      .map((course) => DropdownMenuItem<String>(
                            value: course,
                            child: Text(course, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => selectedCourse = value),
                ),
                if (selectedCourse == 'Other / Not listed') ...[
                  const SizedBox(height: 13),
                  _label('Enter your course / programme', required: true),
                  const SizedBox(height: 7),
                  TextField(
                    controller: otherCourseController,
                    decoration: _inputDecoration('Type your programme name'),
                  ),
                ],
                const SizedBox(height: 16),
              ],
              for (final field in widget.fields) ...[
                _label(field.label, required: field.required),
                const SizedBox(height: 7),
                if (field.options != null)
                  DropdownButtonFormField<String>(
                    value: selectedDropdownValues[field.key],
                    isExpanded: true,
                    decoration: _inputDecoration(
                      field.hint ?? 'Select ${field.label.toLowerCase()}',
                    ),
                    items: field.options!
                        .map(
                          (option) => DropdownMenuItem<String>(
                            value: option,
                            child: Text(
                              option,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDropdownValues[field.key] = value;
                        controllers[field.key]!.text = value ?? '';
                      });
                    },
                  )
                else
                  TextField(
                    controller: controllers[field.key],
                    keyboardType: field.keyboardType,
                    maxLines: field.maxLines,
                    onChanged: field.key == 'householdIncome'
                        ? (_) => setState(() {})
                        : null,
                    decoration: _inputDecoration(
                      field.hint ?? 'Enter ${field.label.toLowerCase()}',
                    ),
                  ),
                if (field.key == 'householdIncome' && widget.includeIncomeCategory) ...[
                  const SizedBox(height: 10),
                  _incomeCategoryPreview(),
                ],
                const SizedBox(height: 16),
              ],
              SizedBox(
                height: 47,
                child: FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save changes'),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'You can update your information later.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _incomeCategoryPreview() {
    final color = _category == 'B40'
        ? const Color(0xFF16845B)
        : _category == 'M40'
            ? const Color(0xFFB7791F)
            : _category == 'T20'
                ? const Color(0xFF4355B9)
                : muted;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome_outlined, color: color, size: 19),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Automatically calculated household category',
                  style: TextStyle(color: navy, fontSize: 11, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  _category == 'Not calculated'
                      ? _categoryRange
                      : '$_category · $_categoryRange',
                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, {bool required = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: navy, fontSize: 12, fontWeight: FontWeight.w700),
        children: [
          if (required)
            const TextSpan(text: ' *', style: TextStyle(color: Color(0xFFD14343))),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFA0A7B4), fontSize: 12),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFFE7EAF1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFFE7EAF1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: primary, width: 1.3),
      ),
    );
  }
}

class _DocumentCentrePage extends StatefulWidget {
  final Map<String, String> initialDocuments;

  const _DocumentCentrePage({required this.initialDocuments});

  @override
  State<_DocumentCentrePage> createState() => _DocumentCentrePageState();
}

class _DocumentCentrePageState extends State<_DocumentCentrePage> {
  late Map<String, String> documents;

  static const List<Map<String, String>> requirements = [
    {
      'key': 'transcript',
      'title': 'Latest academic transcript',
      'description': 'Your latest official university results',
    },
    {
      'key': 'studentLetter',
      'title': 'Student verification letter',
      'description': 'Proof that you are currently enrolled',
    },
    {
      'key': 'incomeProof',
      'title': 'Household income proof',
      'description': 'Payslip or income declaration, if required',
    },
    {
      'key': 'certificates',
      'title': 'Achievement certificates',
      'description': 'Leadership, competition and volunteering',
    },
    {
      'key': 'resume',
      'title': 'Resume / CV',
      'description': 'Your education, skills and experience',
    },
  ];

  @override
  void initState() {
    super.initState();
    documents = Map<String, String>.from(widget.initialDocuments);
  }

  Future<void> _pickDocument(String key) async {
    // file_picker 12+ / 13+ API: FilePicker.pickFile(), not FilePicker.platform.
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (file == null) return;

    setState(() {
      documents[key] = file.name;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172448),
        elevation: 0,
        title: const Text(
          'Supporting Documents',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(documents),
            child: const Text(
              'Done',
              style: TextStyle(color: Color(0xFF4355B9), fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Text(
                  'Keep commonly requested documents ready. Each scholarship may ask for different documents.',
                  style: TextStyle(color: Color(0xFF354477), fontSize: 12, height: 1.45),
                ),
              ),
              const SizedBox(height: 15),
              for (final item in requirements) _documentTile(item),
              const SizedBox(height: 10),
              const Text(
                'Accepted formats: PDF, JPG, JPEG and PNG. Files are only selected locally in this frontend demo; permanent upload will be connected to the backend later.',
                style: TextStyle(color: Color(0xFF7D8799), fontSize: 11, height: 1.45),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(documents),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF4355B9),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                ),
                child: const Text('Save document list'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _documentTile(Map<String, String> item) {
    final key = item['key']!;
    final fileName = documents[key];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE7EAF1)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.description_outlined, color: Color(0xFF4355B9)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title']!,
                  style: const TextStyle(
                    color: Color(0xFF172448),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  fileName ?? item['description']!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF7D8799), fontSize: 10),
                ),
              ],
            ),
          ),
          if (fileName != null)
            IconButton(
              tooltip: 'Remove',
              onPressed: () => setState(() => documents.remove(key)),
              icon: const Icon(Icons.close, color: Color(0xFFD14343), size: 18),
            ),
          TextButton(
            onPressed: () => _pickDocument(key),
            child: Text(
              fileName == null ? 'Upload' : 'Replace',
              style: const TextStyle(
                color: Color(0xFF4355B9),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
