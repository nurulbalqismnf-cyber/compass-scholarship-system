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
  final int applicationId;
  final int studentId;
  final String name;
  final String status;
  final double score;

  _Applicant(
    this.applicationId,
    this.studentId,
    this.name,
    this.status,
    this.score,
  );
}

// ============================================================
// APPLICATION STATUS COLOURS
// ============================================================

Color _statusColor(String status) {
  switch (status) {
    case 'Shortlisted':
      return const Color(0xFF0DAB9B);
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
  Future<List<_Applicant>>? sponsorApplicantsFuture;

  int? selected;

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
      throw Exception('Server error ${res.statusCode}: ${res.body}');
    }

    final d = jsonDecode(res.body) as Map<String, dynamic>;

    final list = (d['scholarships'] as List).map((s) {
      final m = s as Map<String, dynamic>;
      final id = (m['scholarship_ID'] as num).toInt();

      return _Sch(
        id,
        m['title']?.toString() ?? 'Scholarship $id',
        m,
      );
    }).toList();

    if (list.isNotEmpty) {
      selected = list.any((s) => s.id == selected)
          ? selected
          : list.first.id;

      appFuture = _loadApplicants(selected!);

      sponsorApplicantsFuture =
          _loadAllSponsorApplicants(list);
    } else {
      selected = null;
      appFuture = null;
      sponsorApplicantsFuture = Future.value([]);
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
        (applicant['application_ID'] as num).toInt(),
        (applicant['student_ID'] as num).toInt(),
        applicant['student_name']?.toString() ?? 'Unknown Student',
        applicant['tracking_status']?.toString() ?? 'Submitted',
        (applicant['match_percentage'] as num).toDouble(),
      );
    }).toList();
  }

  // ==========================================================
  // VIEW APPLICANT PROFILE
  // ==========================================================

  void _showStudentProfile(_Applicant applicant) {
    final statusColor = _statusColor(applicant.status);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FutureBuilder<http.Response>(
        future: http
            .get(Uri.parse('$baseUrl/students/${applicant.studentId}'))
            .timeout(const Duration(seconds: 8)),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const SizedBox(
              height: 220,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (snap.hasError || snap.data?.statusCode != 200) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Could not load student details. Please try again.',
                style: TextStyle(color: Color(0xFF7D8799)),
              ),
            );
          }

          final d = jsonDecode(snap.data!.body) as Map<String, dynamic>;

          String show(dynamic v) =>
              (v == null || v.toString().trim().isEmpty)
                  ? 'Not provided'
                  : v.toString();

          Widget item(String label, dynamic value) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7D8799),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      show(value),
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: Color(0xFF172448),
                      ),
                    ),
                  ],
                ),
              );

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.72,
            maxChildSize: 0.92,
            minChildSize: 0.4,
            builder: (_, scrollController) => ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
              children: [
                const Text(
                  'APPLICANT PROFILE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    color: Color(0xFF0DAB9B),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        show(d['student_name'] ?? applicant.name),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF172448),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F7F1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${applicant.score.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF068D78),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      applicant.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                item('Student ID', d['student_number']),
                item('Email', d['email']),
                item('CGPA', d['cgpa']),
                item(
                  'Household Income',
                  d['household_income'] == null
                      ? null
                      : 'RM ${d['household_income']}',
                ),
                item('Academic Record', d['academic_record']),
                item('Skills', d['skills']),
                item('Extracurricular Activities', d['extracurricular']),
                item('Experience', d['experience']),
              ],
            ),
          );
        },
      ),
    );
  }

  // ==========================================================
  // LOAD APPLICANTS FROM ALL SPONSOR SCHOLARSHIPS
  // ==========================================================

  Future<List<_Applicant>> _loadAllSponsorApplicants(
    List<_Sch> scholarships,
  ) async {
    final results = await Future.wait(
      scholarships.map(
        (scholarship) => _loadApplicants(scholarship.id),
      ),
    );

    return results.expand((applicants) => applicants).toList();
  }

  // ==========================================================
  // UPDATE APPLICATION STATUS
  // ==========================================================

  Future<void> _updateApplicationStatus(
    _Applicant applicant,
    String newStatus,
  ) async {
    if (currentSponsorId == null || selected == null) {
      return;
    }

    try {
      final uri = Uri.parse(
        '$baseUrl/applications/${applicant.applicationId}/status',
      ).replace(
        queryParameters: {
          'sponsor_id': currentSponsorId.toString(),
        },
      );

      final res = await http
          .patch(
            uri,
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'tracking_status': newStatus,
            }),
          )
          .timeout(const Duration(seconds: 8));

      final responseData = jsonDecode(res.body);

      if (res.statusCode == 200) {
        final scholarships = await schFuture;

        if (!mounted) return;

        setState(() {
          appFuture = _loadApplicants(selected!);

          // Refresh statistics across all scholarships.
          sponsorApplicantsFuture =
              _loadAllSponsorApplicants(scholarships);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Application status updated to $newStatus!'),
            backgroundColor: const Color(0xFF0DAB9B),
          ),
        );
      } else {
        throw Exception(
          responseData['detail'] ?? 'Could not update application status.',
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
  // OVERVIEW STATISTIC CARD
  // ==========================================================

  Widget _overviewStat(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF172448),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF7D8799),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // BUILD SPONSOR OVERVIEW STATISTICS
  // ==========================================================

  Widget _overviewStatistics(List<_Sch> scholarships) {
    return FutureBuilder<List<_Applicant>>(
      future: sponsorApplicantsFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(14),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snap.hasError) {
          return Text(
            'Unable to load overview statistics: ${snap.error}',
            style: const TextStyle(
              color: Colors.red,
              fontSize: 11,
            ),
          );
        }

        final applicants = snap.data ?? [];

        final totalApplicants = applicants.length;

        final shortlisted = applicants
            .where((a) => a.status == 'Shortlisted')
            .length;

        final pendingReview = applicants
            .where(
              (a) =>
                  a.status == 'Submitted' ||
                  a.status == 'In Review',
            )
            .length;

        final approved = applicants
            .where((a) => a.status == 'Approved')
            .length;

        final rejected = applicants
            .where((a) => a.status == 'Rejected')
            .length;

        return LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 600 ? 3 : 2;

            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.9,
              children: [
                _overviewStat(
                  scholarships.length.toString().padLeft(2, '0'),
                  'Scholarships',
                  Icons.school_outlined,
                  const Color(0xFF4355B9),
                ),
                _overviewStat(
                  totalApplicants.toString().padLeft(2, '0'),
                  'Total Applicants',
                  Icons.people_outline,
                  const Color(0xFF64748B),
                ),
                _overviewStat(
                  shortlisted.toString().padLeft(2, '0'),
                  'Shortlisted',
                  Icons.star_outline,
                  const Color(0xFF0DAB9B),
                ),
                _overviewStat(
                  pendingReview.toString().padLeft(2, '0'),
                  'Pending Review',
                  Icons.access_time,
                  const Color(0xFFD97706),
                ),
                _overviewStat(
                  approved.toString().padLeft(2, '0'),
                  'Approved',
                  Icons.check_circle_outline,
                  const Color(0xFF16A34A),
                ),
                _overviewStat(
                  rejected.toString().padLeft(2, '0'),
                  'Rejected',
                  Icons.cancel_outlined,
                  const Color(0xFFDC2626),
                ),
              ],
            );
          },
        );
      },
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
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172448),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'View, edit or delete your scholarship listings.',
          style: TextStyle(
            fontSize: 11,
            color: Color(0xFF7D8799),
          ),
        ),
        const SizedBox(height: 12),
        if (scholarships.isEmpty)
          const Text('No scholarships available.')
        else
          for (final scholarship in scholarships)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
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
                      fontSize: 14,
                      color: Color(0xFF172448),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Scholarship ID: ${scholarship.id}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7D8799),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _showEditScholarship(scholarship),
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 16,
                          ),
                          label: const Text('Edit'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _deleteScholarship(scholarship),
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 16,
                          ),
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
    final color = _statusColor(applicant.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => _showStudentProfile(applicant),
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: const Color(0xFFEEF0F8),
                  child: Text(
                    '#$rank',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Color(0xFF4355B9),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    applicant.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF172448),
                    ),
                  ),
                ),
                Text(
                  '${applicant.score.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0DAB9B),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Application status',
            style: TextStyle(
              fontSize: 10,
              color: Color(0xFF7D8799),
            ),
          ),
          const SizedBox(height: 5),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              applicant.status,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              OutlinedButton.icon(
                onPressed: () => _showStudentProfile(applicant),
                icon: const Icon(
                  Icons.person_outline,
                  size: 15,
                ),
                label: const Text('View Profile'),
              ),

              OutlinedButton.icon(
                onPressed: applicant.status == 'Shortlisted'
                    ? null
                    : () => _updateApplicationStatus(
                          applicant,
                          'Shortlisted',
                        ),
                icon: const Icon(
                  Icons.star_outline,
                  size: 15,
                ),
                label: Text(
                  applicant.status == 'Shortlisted'
                      ? 'Shortlisted'
                      : 'Shortlist',
                ),
              ),

              OutlinedButton.icon(
                onPressed: applicant.status == 'Approved'
                    ? null
                    : () => _updateApplicationStatus(
                          applicant,
                          'Approved',
                        ),
                icon: const Icon(
                  Icons.check_circle_outline,
                  size: 15,
                ),
                label: Text(
                  applicant.status == 'Approved'
                      ? 'Approved'
                      : 'Approve',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0DAB9B),
                ),
              ),

              OutlinedButton.icon(
                onPressed: applicant.status == 'Rejected'
                    ? null
                    : () => _updateApplicationStatus(
                          applicant,
                          'Rejected',
                        ),
                icon: const Icon(
                  Icons.cancel_outlined,
                  size: 15,
                ),
                label: Text(
                  applicant.status == 'Rejected'
                      ? 'Rejected'
                      : 'Reject',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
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
            padding: EdgeInsets.all(24),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snap.hasError) {
          return Container(
            padding: const EdgeInsets.all(12),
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
                fontSize: 12,
              ),
            ),
          );
        }

        final apps = snap.data ?? [];

        if (apps.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFE5E7EB),
              ),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.people_outline,
                  size: 32,
                  color: Color(0xFF9CA3AF),
                ),
                SizedBox(height: 8),
                Text(
                  'No ranked applicants yet',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF172448),
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Applicants will appear here once they '
                  'have submitted applications and completed matching.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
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
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF7D8799),
              ),
            ),
            const SizedBox(height: 10),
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

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1100,
            ),
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                const Text(
                  'SCHOLARSHIP PROVIDER',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7D8799),
                  ),
                ),
                const SizedBox(height: 6),

                // PAGE HEADING AND ADD BUTTON
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Sponsor overview',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF172448),
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _showAddScholarship,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4355B9),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // DASHBOARD STATISTICS
                _overviewStatistics(list),

                const SizedBox(height: 18),

                // SCHOLARSHIP MANAGEMENT
                _scholarshipManagement(list),

                const SizedBox(height: 18),

                // RANKED APPLICANTS HEADING
                const Text(
                  'Ranked applicants',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF172448),
                  ),
                ),
                const SizedBox(height: 5),

                const Text(
                  'Only applicants who pass the CGPA and income rules '
                  'are ranked. Review their evidence before any decision.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: Color(0xFF7D8799),
                  ),
                ),

                const SizedBox(height: 12),

                if (list.isEmpty)
                  const Text(
                    'No scholarships yet. Add your first scholarship!',
                    style: TextStyle(
                      color: Color(0xFF7D8799),
                    ),
                  )
                else ...[
                  // SELECT SCHOLARSHIP
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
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
                            child: Text(
                              scholarship.title,
                              style: const TextStyle(fontSize: 13),
                            ),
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

                  const SizedBox(height: 12),

                  _applicants(),
                ],
              ],
            ),
          ),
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
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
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
        'deadline': deadline?.toIso8601String().split('T').first,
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
        width: 460,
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
                const SizedBox(height: 12),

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

                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: OutlinedButton.icon(
                    onPressed: _selectDeadline,
                    icon: const Icon(
                      Icons.calendar_today,
                      size: 17,
                    ),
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

                const Divider(height: 24),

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
                    fontSize: 11,
                    color: Color(0xFF7D8799),
                  ),
                ),

                const SizedBox(height: 12),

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
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      weightError!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 11,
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