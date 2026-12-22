
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import '../core/api_config.dart';

// ============================================================
// SCHOLARSHIP MODEL
// ============================================================

class _Sch {
  final int id;
  final String title;
  final Map<String, dynamic> data;

  _Sch(this.id, this.title, this.data);
}

// ============================================================
// APPLICANT MODEL
// ============================================================

class _Applicant {
  final int studentId;
  final String name;
  final String status;
  final double score;

  _Applicant(this.studentId, this.name, this.status, this.score);
}

Color _statusColor(String status) {
  switch (status) {
    case 'In Review':
      return const Color(0xFFD97706);
    case 'Approved':
      return const Color(0xFF0DAB9B);
    case 'Rejected':
      return const Color(0xFFDC2626);
    default:
      return const Color(0xFF4355B9);
  }
}

// ============================================================
// SPONSOR PAGE
// ============================================================

class SponsorPage extends StatefulWidget {
  const SponsorPage({super.key});

  @override
  State<SponsorPage> createState() => _SponsorPageState();
}

class _SponsorPageState extends State<SponsorPage> {
  late Future<List<_Sch>> schFuture;

  Future<List<_Applicant>>? appFuture;

  int? selected;

  final shortlisted = <int>{};

  @override
  void initState() {
    super.initState();
    schFuture = _loadScholarships();
  }

  // ==========================================================
  // LOAD SCHOLARSHIPS
  // ==========================================================

  Future<List<_Sch>> _loadScholarships() async {
    if (currentSponsorId == null) {
      throw Exception('No sponsor is logged in. Please sign in again.');
    }

    final uri = Uri.parse('$baseUrl/scholarships').replace(
      queryParameters: {
        'sponsor_id': currentSponsorId.toString(),
      },
    );

    final res = await http
        .get(uri)
        .timeout(const Duration(seconds: 8));

    if (res.statusCode != 200) {
      throw Exception('Server error ${res.statusCode}');
    }

    final d = jsonDecode(res.body) as Map<String, dynamic>;

    final list = (d['scholarships'] as List).map((s) {
      final m = s as Map<String, dynamic>;
      final id = m['scholarship_ID'] as int;

      return _Sch(
        id,
        (m['title'] ?? 'Scholarship $id') as String,
        m,
      );
    }).toList();

    if (list.isNotEmpty) {
      selected = list.any((s) => s.id == selected)
          ? selected
          : list.first.id;

      appFuture = _loadApplicants(selected!);
    } else {
      selected = null;
      appFuture = null;
    }

    return list;
  }

  // ==========================================================
  // LOAD RANKED APPLICANTS
  // ==========================================================

  Future<List<_Applicant>> _loadApplicants(int id) async {
  if (currentSponsorId == null) {
    throw Exception('No sponsor is logged in. Please sign in again.');
  }

  final uri = Uri.parse(
    '$baseUrl/scholarships/$id/ranked-applicants',
  ).replace(
    queryParameters: {
      'sponsor_id': currentSponsorId.toString(),
    },
  );

  final res = await http
      .get(uri)
      .timeout(const Duration(seconds: 8));

  if (res.statusCode != 200) {
    throw Exception('Server error ${res.statusCode}: ${res.body}');
  }

  final response = jsonDecode(res.body) as Map<String, dynamic>;

  final applicants = response['applicants'];

  if (applicants == null || applicants is! List) {
    throw Exception('Invalid applicants response from server.');
  }

  return applicants.map<_Applicant>((item) {
    final applicant = item as Map<String, dynamic>;

    return _Applicant(
      (applicant['student_ID'] as num).toInt(),
      applicant['student_name']?.toString() ?? 'Unknown Student',
      applicant['tracking_status']?.toString() ?? 'Submitted',
      (applicant['match_percentage'] as num).toDouble(),
    );
  }).toList();
}

  // ==========================================================
  // REFRESH SCHOLARSHIPS
  // ==========================================================

  void _refreshScholarships() {
    setState(() {
      schFuture = _loadScholarships();
    });
  }

  // ==========================================================
  // ADD SCHOLARSHIP
  // ==========================================================

  Future<void> _showAddScholarship() async {
    final data = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const _ScholarshipDialog(),
    );

    if (data == null) return;

    await _createScholarship(data);
  }

  Future<void> _createScholarship(
    Map<String, dynamic> data,
  ) async {
    if (currentSponsorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in to your sponsor account again.'),
        ),
      );
      return;
    }

    final payload = {
      'sponsor_ID': currentSponsorId,
      ...data,
    };

    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/scholarships'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 8));

      final responseData = jsonDecode(res.body);

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (!mounted) return;

        _refreshScholarships();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Scholarship added successfully!'),
            backgroundColor: Color(0xFF0DAB9B),
          ),
        );
      } else {
        throw Exception(
          responseData['detail'] ?? 'Could not create scholarship.',
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==========================================================
  // EDIT SCHOLARSHIP
  // ==========================================================

  Future<void> _showEditScholarship(_Sch scholarship) async {
    final data = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _ScholarshipDialog(
        initialData: scholarship.data,
        isEditing: true,
      ),
    );

    if (data == null) return;

    await _updateScholarship(scholarship.id, data);
  }

  Future<void> _updateScholarship(
    int scholarshipId,
    Map<String, dynamic> data,
  ) async {
    if (currentSponsorId == null) return;

    final payload = {
      'sponsor_ID': currentSponsorId,
      ...data,
    };

    try {
      final uri = Uri.parse(
        '$baseUrl/scholarships/$scholarshipId',
      ).replace(
        queryParameters: {
          'sponsor_id': currentSponsorId.toString(),
        },
      );

      final res = await http
          .put(
            uri,
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 8));

      final responseData = jsonDecode(res.body);

      if (res.statusCode == 200) {
        if (!mounted) return;

        _refreshScholarships();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Scholarship updated successfully!'),
            backgroundColor: Color(0xFF0DAB9B),
          ),
        );
      } else {
        throw Exception(
          responseData['detail'] ?? 'Could not update scholarship.',
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==========================================================
  // DELETE SCHOLARSHIP
  // ==========================================================

  Future<void> _deleteScholarship(_Sch scholarship) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Scholarship?'),
        content: Text(
          'Are you sure you want to delete '
          '"${scholarship.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || currentSponsorId == null) return;

    try {
      final uri = Uri.parse(
        '$baseUrl/scholarships/${scholarship.id}',
      ).replace(
        queryParameters: {
          'sponsor_id': currentSponsorId.toString(),
        },
      );

      final res = await http
          .delete(uri)
          .timeout(const Duration(seconds: 8));

      final responseData = jsonDecode(res.body);

      if (res.statusCode == 200) {
        if (!mounted) return;

        shortlisted.clear();
        _refreshScholarships();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Scholarship deleted successfully!'),
            backgroundColor: Color(0xFF0DAB9B),
          ),
        );
      } else {
        throw Exception(
          responseData['detail'] ?? 'Could not delete scholarship.',
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==========================================================
  // DASHBOARD STATISTICS
  // ==========================================================

  Widget _stat(
    String value,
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
              value,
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

  // ==========================================================
  // SCHOLARSHIP MANAGEMENT
  // ==========================================================

  Widget _scholarshipManagement(List<_Sch> scholarships) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Manage Scholarships',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172448),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'View, edit or delete your scholarship listings.',
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF7D8799),
          ),
        ),
        const SizedBox(height: 14),

        if (scholarships.isEmpty)
          const Text('No scholarships available.')
        else
          for (final scholarship in scholarships)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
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
                  Text(
                    scholarship.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF172448),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Scholarship ID: ${scholarship.id}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF7D8799),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _showEditScholarship(scholarship),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _deleteScholarship(scholarship),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Delete'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
      ],
    );
  }

  // ==========================================================
  // APPLICANT CARD
  // ==========================================================

 Widget _row(int rank, _Applicant applicant) {
  final isShort = shortlisted.contains(applicant.studentId);
  final color = _statusColor(applicant.status);

  return Container(
    margin: const EdgeInsets.only(bottom: 12),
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
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFEEF0F8),
              child: Text(
                '#$rank',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4355B9),
                ),
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Text(
                applicant.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF172448),
                ),
              ),
            ),

            Text(
              '${applicant.score.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0DAB9B),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Application status',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7D8799),
                    ),
                  ),
                  const SizedBox(height: 5),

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
                      applicant.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  if (isShort) {
                    shortlisted.remove(applicant.studentId);
                  } else {
                    shortlisted.add(applicant.studentId);
                  }
                });
              },
              icon: Icon(
                isShort ? Icons.check_circle : Icons.star_outline,
                size: 17,
              ),
              label: Text(
                isShort ? 'Shortlisted' : 'Shortlist',
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

  // ==========================================================
  // DISPLAY APPLICANTS
  // ==========================================================

  Widget _applicants() {
  final f = appFuture;

  if (f == null) {
    return const SizedBox();
  }

  return FutureBuilder<List<_Applicant>>(
    future: f,
    builder: (context, snap) {
      if (snap.connectionState == ConnectionState.waiting) {
        return const Padding(
          padding: EdgeInsets.all(30),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      if (snap.hasError) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFFED7AA),
            ),
          ),
          child: Text(
            'Unable to load applicants.\n${snap.error}',
            style: const TextStyle(
              color: Color(0xFF9A3412),
              fontSize: 13,
            ),
          ),
        );
      }

      final apps = snap.data ?? [];

      if (apps.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFE5E7EB),
            ),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.people_outline,
                size: 36,
                color: Color(0xFF9CA3AF),
              ),
              SizedBox(height: 10),
              Text(
                'No ranked applicants yet',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172448),
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Applicants will appear here once they '
                'have submitted applications and completed matching.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF7D8799),
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${apps.length} applicants found',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF7D8799),
            ),
          ),
          const SizedBox(height: 12),

          for (var i = 0; i < apps.length; i++)
            _row(i + 1, apps[i]),
        ],
      );
    },
  );
}
  // ==========================================================
  // BUILD SPONSOR PAGE
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<_Sch>>(
      future: schFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Could not reach the server. Is uvicorn running?',
                  style: TextStyle(
                    color: Color(0xFF7D8799),
                  ),
                ),
                TextButton(
                  onPressed: _refreshScholarships,
                  child: const Text('Try again'),
                ),
              ],
            ),
          );
        }

        final list = snap.data ?? [];

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'SCHOLARSHIP PROVIDER',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF7D8799),
              ),
            ),
            const SizedBox(height: 8),

            // Page heading and Add button.
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Sponsor overview',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172448),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _showAddScholarship,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4355B9),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Dashboard statistics.
            Row(
              children: [
                _stat(
                  list.length.toString().padLeft(2, '0'),
                  'Active listings',
                  Icons.school_outlined,
                  const Color(0xFF4355B9),
                ),
                const SizedBox(width: 10),
                _stat(
                  shortlisted.length.toString().padLeft(2, '0'),
                  'Shortlisted',
                  Icons.star_outline,
                  const Color(0xFF0DAB9B),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Scholarship management.
            _scholarshipManagement(list),

            const SizedBox(height: 24),

            // Ranked applicants heading.
            const Text(
              'Ranked applicants',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),
            const SizedBox(height: 6),

            const Text(
              'Only applicants who pass the CGPA and income rules '
              'are ranked. Review their evidence before any decision.',
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: Color(0xFF7D8799),
              ),
            ),

            const SizedBox(height: 14),

            if (list.isEmpty)
              const Text(
                'No scholarships yet. Add your first scholarship!',
                style: TextStyle(
                  color: Color(0xFF7D8799),
                ),
              )
            else ...[
              // Select scholarship.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFE5E7EB),
                  ),
                ),
                child: DropdownButton<int>(
                  value: selected,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: [
                    for (final scholarship in list)
                      DropdownMenuItem(
                        value: scholarship.id,
                        child: Text(scholarship.title),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      selected = value;
                      appFuture = _loadApplicants(value);
                    });
                  },
                ),
              ),

              const SizedBox(height: 16),

              _applicants(),
            ],
          ],
        );
      },
    );
  }
}

// ============================================================
// ADD / EDIT SCHOLARSHIP DIALOG
// ============================================================

class _ScholarshipDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final bool isEditing;

  const _ScholarshipDialog({
    this.initialData,
    this.isEditing = false,
  });

  @override
  State<_ScholarshipDialog> createState() =>
      _ScholarshipDialogState();
}

class _ScholarshipDialogState extends State<_ScholarshipDialog> {
  final formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final fundController = TextEditingController();
  final eligibilityController = TextEditingController();
  final requirementsController = TextEditingController();
  final cgpaController = TextEditingController();
  final incomeController = TextEditingController();

  final academicController =
      TextEditingController(text: '0.25');

  final skillsController =
      TextEditingController(text: '0.25');

  final extracurricularController =
      TextEditingController(text: '0.25');

  final experienceController =
      TextEditingController(text: '0.25');

  DateTime? deadline;

  String? weightError;

  // ==========================================================
  // FILL FORM WHEN EDITING
  // ==========================================================

  @override
  void initState() {
    super.initState();

    final data = widget.initialData;

    if (data == null) return;

    titleController.text = data['title']?.toString() ?? '';
    fundController.text = data['fund_amount']?.toString() ?? '';

    eligibilityController.text =
        data['eligibility_criteria']?.toString() ?? '';

    requirementsController.text =
        data['scholarship_requirements']?.toString() ?? '';

    cgpaController.text =
        data['min_cgpa']?.toString() ?? '';

    incomeController.text =
        data['max_household_income']?.toString() ?? '';

    academicController.text =
        data['weight_academic']?.toString() ?? '0.25';

    skillsController.text =
        data['weight_skills']?.toString() ?? '0.25';

    extracurricularController.text =
        data['weight_extracurricular']?.toString() ?? '0.25';

    experienceController.text =
        data['weight_experience']?.toString() ?? '0.25';

    final date = data['deadline'];

    if (date != null && date.toString().isNotEmpty) {
      deadline = DateTime.tryParse(date.toString());
    }
  }

  // ==========================================================
  // DISPOSE CONTROLLERS
  // ==========================================================

  @override
  void dispose() {
    titleController.dispose();
    fundController.dispose();
    eligibilityController.dispose();
    requirementsController.dispose();
    cgpaController.dispose();
    incomeController.dispose();
    academicController.dispose();
    skillsController.dispose();
    extracurricularController.dispose();
    experienceController.dispose();

    super.dispose();
  }

  // ==========================================================
  // REUSABLE TEXT FIELD
  // ==========================================================

  Widget _field(
    String label,
    TextEditingController controller, {
    bool required = true,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? hint,
  }) {
    final isNumber = keyboardType ==
        const TextInputType.numberWithOptions(decimal: true);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) {
          final text = value?.trim() ?? '';

          if (required && text.isEmpty) {
            return 'Please enter $label.';
          }

          if (text.isNotEmpty && isNumber) {
            final number = double.tryParse(text);

            if (number == null) {
              return 'Please enter a valid number.';
            }

            if (label == 'Minimum CGPA (Optional)' &&
                (number < 0 || number > 4)) {
              return 'CGPA must be between 0 and 4.';
            }

            if (label.contains('Weight') &&
                (number < 0 || number > 1)) {
              return 'Weight must be between 0 and 1.';
            }

            if (label == 'Fund Amount (RM)' && number <= 0) {
              return 'Fund amount must be greater than 0.';
            }

            if (label.contains('Income') && number < 0) {
              return 'Income cannot be negative.';
            }
          }

          return null;
        },
      ),
    );
  }

  // ==========================================================
  // SELECT DEADLINE
  // ==========================================================

  Future<void> _selectDeadline() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: deadline != null && deadline!.isBefore(now)
          ? now
          : deadline ?? now,
      firstDate: now,
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        deadline = picked;
      });
    }
  }

  // ==========================================================
  // SUBMIT FORM
  // ==========================================================

  void _submit() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final academic = double.parse(academicController.text);
    final skills = double.parse(skillsController.text);

    final extracurricular =
        double.parse(extracurricularController.text);

    final experience = double.parse(experienceController.text);

    final total =
        academic + skills + extracurricular + experience;

    if ((total - 1.0).abs() > 0.01) {
      setState(() {
        weightError =
            'The four matching weights must add up to 1.0. '
            'Current total: ${total.toStringAsFixed(2)}';
      });
      return;
    }

    final cgpaText = cgpaController.text.trim();
    final incomeText = incomeController.text.trim();

    Navigator.pop(
      context,
      {
        'title': titleController.text.trim(),
        'fund_amount': double.parse(fundController.text),
        'eligibility_criteria':
            eligibilityController.text.trim(),
        'scholarship_requirements':
            requirementsController.text.trim(),
        'deadline': deadline == null
            ? null
            : deadline!.toIso8601String().split('T').first,
        'min_cgpa':
            cgpaText.isEmpty ? null : double.parse(cgpaText),
        'max_household_income':
            incomeText.isEmpty ? null : double.parse(incomeText),
        'weight_academic': academic,
        'weight_skills': skills,
        'weight_extracurricular': extracurricular,
        'weight_experience': experience,
      },
    );
  }

  // ==========================================================
  // BUILD ADD / EDIT FORM
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    const numberKeyboard =
        TextInputType.numberWithOptions(decimal: true);

    return AlertDialog(
      title: Text(
        widget.isEditing ? 'Edit Scholarship' : 'Add Scholarship',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF172448),
        ),
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Scholarship Information',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4355B9),
                  ),
                ),
                const SizedBox(height: 14),

                _field(
                  'Scholarship Title',
                  titleController,
                ),

                _field(
                  'Fund Amount (RM)',
                  fundController,
                  keyboardType: numberKeyboard,
                ),

                _field(
                  'Eligibility Criteria',
                  eligibilityController,
                  maxLines: 3,
                ),

                _field(
                  'Scholarship Requirements',
                  requirementsController,
                  maxLines: 3,
                ),

                // Deadline picker.
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: OutlinedButton.icon(
                    onPressed: _selectDeadline,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      deadline == null
                          ? 'Select Deadline (Optional)'
                          : 'Deadline: ${deadline!.toIso8601String().split('T').first}',
                    ),
                  ),
                ),

                _field(
                  'Minimum CGPA (Optional)',
                  cgpaController,
                  required: false,
                  keyboardType: numberKeyboard,
                  hint: 'Example: 3.00',
                ),

                _field(
                  'Maximum Household Income (RM) (Optional)',
                  incomeController,
                  required: false,
                  keyboardType: numberKeyboard,
                  hint: 'Example: 5000',
                ),

                const Divider(height: 28),

                const Text(
                  'AI Matching Weights',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4355B9),
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Set the importance of each matching category. '
                  'All four weights must total 1.0.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF7D8799),
                  ),
                ),

                const SizedBox(height: 14),

                _field(
                  'Academic Weight',
                  academicController,
                  keyboardType: numberKeyboard,
                ),

                _field(
                  'Skills Weight',
                  skillsController,
                  keyboardType: numberKeyboard,
                ),

                _field(
                  'Extracurricular Weight',
                  extracurricularController,
                  keyboardType: numberKeyboard,
                ),

                _field(
                  'Experience Weight',
                  experienceController,
                  keyboardType: numberKeyboard,
                ),

                if (weightError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      weightError!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4355B9),
            foregroundColor: Colors.white,
          ),
          child: Text(
            widget.isEditing ? 'Save Changes' : 'Create Scholarship',
          ),
        ),
      ],
    );
  }
}
