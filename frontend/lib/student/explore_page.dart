import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import '../core/api_config.dart';

// ============================================================
// CHECK WHETHER A SCHOLARSHIP HAS EXPIRED
// ============================================================

bool isDeadlineExpired(String? deadline) {
  if (deadline == null || deadline.isEmpty) {
    return false;
  }

  final parsedDate = DateTime.tryParse(deadline);

  if (parsedDate == null) {
    return false;
  }

  final today = DateTime.now();

  final todayDate = DateTime(
    today.year,
    today.month,
    today.day,
  );

  final deadlineDate = DateTime(
    parsedDate.year,
    parsedDate.month,
    parsedDate.day,
  );

  return todayDate.isAfter(deadlineDate);
}

// ============================================================
// REUSABLE SPONSOR LOGO WIDGET
// ============================================================

Widget _sponsorLogo(String? logoUrl, {double size = 44}) {
  final url = (logoUrl ?? '').trim();
  return Container(
    width: size,
    height: size,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: const Color(0xFFEEF0F8),
      borderRadius: BorderRadius.circular(12),
    ),
    child: url.isEmpty
        ? Icon(
            Icons.school_outlined,
            color: const Color(0xFF4355B9),
            size: size * 0.55,
          )
        : Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Icon(
              Icons.school_outlined,
              color: const Color(0xFF4355B9),
              size: size * 0.55,
            ),
          ),
  );
}

// ============================================================
// SCHOLARSHIP MATCH MODEL
// ============================================================

class ScholarshipMatch {
  final int id;
  final String title;
  final String? companyName;
  final String? logoUrl;
  final double score;
  final double? amount;
  final String? deadline;
  final Map<String, double> breakdown;
  final List<String> matchedKeywords;

  ScholarshipMatch({
    required this.id,
    required this.title,
    this.companyName,
    this.logoUrl,
    required this.score,
    this.amount,
    this.deadline,
    required this.breakdown,
    this.matchedKeywords = const [],
  });

  factory ScholarshipMatch.fromJson(Map<String, dynamic> j) {
    return ScholarshipMatch(
      id: (j['scholarship_ID'] as num).toInt(),
      title: (j['title'] ?? 'Scholarship ${j['scholarship_ID']}').toString(),
      companyName: j['company_name'] as String?,
      logoUrl: j['logo_url'] as String?,
      score: (j['match_percentage'] as num).toDouble(),
      amount: j['fund_amount'] == null
          ? null
          : (j['fund_amount'] as num).toDouble(),
      deadline: j['deadline'] as String?,
      breakdown: ((j['breakdown'] ?? <String, dynamic>{})
              as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, (v as num).toDouble())),
      matchedKeywords: ((j['matched_keywords'] ?? const []) as List)
          .map((k) => k.toString())
          .toList(),
    );
  }
}

// ============================================================
// SCHOLARSHIP DETAILS MODEL
// ============================================================

class ScholarshipDetails {
  final int id;
  final int sponsorId;
  final String? companyName;
  final String? logoUrl;
  final String title;
  final double? amount;
  final String? deadline;
  final String eligibilityCriteria;
  final String scholarshipRequirements;
  final double? minCgpa;
  final double? maxHouseholdIncome;

  ScholarshipDetails({
    required this.id,
    required this.sponsorId,
    this.companyName,
    this.logoUrl,
    required this.title,
    this.amount,
    this.deadline,
    required this.eligibilityCriteria,
    required this.scholarshipRequirements,
    this.minCgpa,
    this.maxHouseholdIncome,
  });

  factory ScholarshipDetails.fromJson(Map<String, dynamic> j) {
    return ScholarshipDetails(
      id: (j['scholarship_ID'] as num).toInt(),
      sponsorId: (j['sponsor_ID'] as num).toInt(),
      companyName: j['company_name'] as String?,
      logoUrl: j['logo_url'] as String?,
      title: (j['title'] ?? 'Scholarship').toString(),
      amount: j['fund_amount'] == null
          ? null
          : (j['fund_amount'] as num).toDouble(),
      deadline: j['deadline'] as String?,
      eligibilityCriteria:
          (j['eligibility_criteria'] ?? 'Not specified').toString(),
      scholarshipRequirements:
          (j['scholarship_requirements'] ?? 'Not specified').toString(),
      minCgpa: j['min_cgpa'] == null
          ? null
          : (j['min_cgpa'] as num).toDouble(),
      maxHouseholdIncome: j['max_household_income'] == null
          ? null
          : (j['max_household_income'] as num).toDouble(),
    );
  }
}

// ============================================================
// API: FETCH AI MATCHES
// ============================================================

Future<List<ScholarshipMatch>> fetchMatches() async {
  final res = await http
      .post(Uri.parse('$baseUrl/matchmaking/$demoStudentId'))
      .timeout(const Duration(seconds: 8));

  if (res.statusCode != 200) {
    throw Exception('Server error ${res.statusCode}');
  }

  final data = jsonDecode(res.body) as Map<String, dynamic>;

  return (data['matches'] as List)
      .map((m) => ScholarshipMatch.fromJson(m as Map<String, dynamic>))
      .toList();
}

// ============================================================
// API: FETCH SCHOLARSHIP DETAILS
// ============================================================

Future<ScholarshipDetails> fetchScholarshipDetails(int id) async {
  final res = await http
      .get(Uri.parse('$baseUrl/scholarships/$id'))
      .timeout(const Duration(seconds: 8));

  if (res.statusCode != 200) {
    throw Exception('Could not load scholarship details.');
  }

  final data = jsonDecode(res.body) as Map<String, dynamic>;

  if (data['scholarship'] == null) {
    throw Exception('Scholarship information not found.');
  }

  return ScholarshipDetails.fromJson(
    data['scholarship'] as Map<String, dynamic>,
  );
}

// ============================================================
// API: FETCH APPLIED IDS & SUBMIT APPLICATION
// ============================================================

Future<Set<int>> fetchAppliedScholarshipIds() async {
  try {
    final res = await http
        .get(Uri.parse('$baseUrl/students/$demoStudentId/applications'))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return <int>{};
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (data['applications'] ?? const []) as List;
    return list
        .map((a) => ((a as Map<String, dynamic>)['scholarship_ID'] as num).toInt())
        .toSet();
  } catch (_) {
    return <int>{};
  }
}

Future<String?> submitScholarshipApplication(int scholarshipId) async {
  try {
    final res = await http
        .post(
          Uri.parse('$baseUrl/applications'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'student_ID': demoStudentId,
            'scholarship_ID': scholarshipId,
            'document_checklist_status': 'Submitted',
          }),
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode == 200 || res.statusCode == 201) return null;
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data['detail'] ?? 'Could not submit application.').toString();
  } catch (_) {
    return 'Unable to connect to server. Is uvicorn running?';
  }
}

// ============================================================
// MATCH BREAKDOWN LABELS
// ============================================================

const _labels = {
  'skills': 'Skills',
  'academic': 'Academic record',
  'experience': 'Experience',
  'extracurricular': 'Activities',
};

// ============================================================
// EXPLORE PAGE
// ============================================================

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  late Future<List<ScholarshipMatch>> future = fetchMatches();

  String query = '';

  Set<int> appliedIds = {};
  final Set<int> applyingIds = {};

  @override
  void initState() {
    super.initState();
    _loadAppliedIds();
  }

  Future<void> _loadAppliedIds() async {
    final ids = await fetchAppliedScholarshipIds();
    if (!mounted) return;
    setState(() => appliedIds = ids);
  }

  Future<void> _apply(ScholarshipMatch m) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Application?'),
        content: Text('Do you want to apply for "${m.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0DAB9B),
              foregroundColor: Colors.white,
            ),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => applyingIds.add(m.id));
    final error = await submitScholarshipApplication(m.id);
    if (!mounted) return;
    setState(() => applyingIds.remove(m.id));

    if (error == null) {
      setState(() => appliedIds.add(m.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Applied to "${m.title}"! Track it in Applications.'),
          backgroundColor: const Color(0xFF0DAB9B),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    }
  }

  // ==========================================================
  // OPEN SCHOLARSHIP DETAILS PAGE
  // ==========================================================

  Future<void> _openDetails(ScholarshipMatch scholarship) async {
    final didApply = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ScholarshipDetailsPage(
          scholarshipId: scholarship.id,
          initiallyApplied: appliedIds.contains(scholarship.id),
        ),
      ),
    );
    if (didApply == true && mounted) {
      setState(() => appliedIds.add(scholarship.id));
    } else {
      _loadAppliedIds();
    }
  }

  // ==========================================================
  // MATCH EXPLANATION
  // ==========================================================

  void _showWhy(ScholarshipMatch m) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'MATCH EXPLANATION',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                color: Color(0xFF0DAB9B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              m.title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${m.score.toStringAsFixed(1)}% profile-fit indicator',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF7D8799),
              ),
            ),
            const SizedBox(height: 18),

            for (final e in _labels.entries)
              if (m.breakdown.containsKey(e.key))
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(e.value, style: const TextStyle(fontSize: 13)),
                          Text(
                            '${m.breakdown[e.key]!.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: (m.breakdown[e.key]! / 100).clamp(0.0, 1.0),
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(10),
                        backgroundColor: const Color(0xFFE9EDF3),
                        color: const Color(0xFF4355B9),
                      ),
                    ],
                  ),
                ),

            const SizedBox(height: 6),
            const Text(
              'MATCHED KEYWORDS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                color: Color(0xFF4355B9),
              ),
            ),
            const SizedBox(height: 8),

            if (m.matchedKeywords.isEmpty)
              const Text(
                'No overlapping keywords yet — try adding more skills or experience.',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF7D8799),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final kw in m.matchedKeywords)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F7F1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFB5E8DC),
                        ),
                      ),
                      child: Text(
                        kw,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF068D78),
                        ),
                      ),
                    ),
                ],
              ),

            const SizedBox(height: 14),
            const Text(
              'A profile-fit score is a similarity ranking, not a prediction that '
              'you will receive an award. Hard eligibility rules are checked separately.',
              style: TextStyle(
                fontSize: 11,
                height: 1.5,
                color: Color(0xFF98A3B5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // SCHOLARSHIP CARD
  // ==========================================================

  Widget _card(ScholarshipMatch m) {
    final expired = isDeadlineExpired(m.deadline);
    final applied = appliedIds.contains(m.id);
    final applying = applyingIds.contains(m.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sponsorLogo(m.logoUrl, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF172448),
                      ),
                    ),
                    if (m.companyName != null &&
                        m.companyName!.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        m.companyName!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF7D8799),
                        ),
                      ),
                    ],
                  ],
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
                child: Column(
                  children: [
                    Text(
                      '${m.score.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF068D78),
                      ),
                    ),
                    const Text(
                      'profile fit',
                      style: TextStyle(
                        fontSize: 9,
                        color: Color(0xFF068D78),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (expired)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE5E5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'EXPIRED',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFC62828),
                ),
              ),
            ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Icon(
                Icons.payments_outlined,
                size: 16,
                color: Color(0xFF7D8799),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  m.amount == null
                      ? 'Amount not set'
                      : 'RM ${m.amount!.round()}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: Color(0xFF7D8799),
              ),
              const SizedBox(width: 5),
              Text(
                m.deadline ?? 'No deadline',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: () => _showWhy(m),
                  child: const Text('Why this match?'),
                ),
                OutlinedButton(
                  onPressed: () => _openDetails(m),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF4355B9),
                    side: const BorderSide(color: Color(0xFF4355B9)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('View Details'),
                ),
                ElevatedButton.icon(
                  onPressed: (expired || applied || applying)
                      ? null
                      : () => _apply(m),
                  icon: applying
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          applied
                              ? Icons.check_circle_outline
                              : Icons.send_outlined,
                          size: 16,
                        ),
                  label: Text(
                    applied
                        ? 'Applied'
                        : expired
                            ? 'Closed'
                            : 'Apply',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0DAB9B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // EXPLORE PAGE UI
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'PERSONALISED FOR YOUR PROFILE',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF7D8799),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Explore scholarships',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172448),
          ),
        ),
        const SizedBox(height: 16),

        TextField(
          onChanged: (v) => setState(() => query = v),
          decoration: InputDecoration(
            hintText: 'Search scholarships',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Color(0xFFE5E7EB),
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),

        FutureBuilder<List<ScholarshipMatch>>(
          future: future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snap.hasError) {
              return Column(
                children: [
                  const Text(
                    'Could not reach the server. Is uvicorn running?',
                    style: TextStyle(
                      color: Color(0xFF7D8799),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        future = fetchMatches();
                      });
                      _loadAppliedIds();
                    },
                    child: const Text('Try again'),
                  ),
                ],
              );
            }

            final list = snap.data!
                .where(
                  (m) => m.title
                      .toLowerCase()
                      .contains(query.toLowerCase()),
                )
                .toList();

            if (list.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text(
                    'No matching scholarships yet.',
                    style: TextStyle(
                      color: Color(0xFF7D8799),
                    ),
                  ),
                ),
              );
            }

            return Column(
              children: list.map(_card).toList(),
            );
          },
        ),
      ],
    );
  }
}

// ============================================================
// SCHOLARSHIP DETAILS PAGE
// ============================================================

class ScholarshipDetailsPage extends StatefulWidget {
  final int scholarshipId;
  final bool initiallyApplied;

  const ScholarshipDetailsPage({
    super.key,
    required this.scholarshipId,
    this.initiallyApplied = false,
  });

  @override
  State<ScholarshipDetailsPage> createState() =>
      _ScholarshipDetailsPageState();
}

class _ScholarshipDetailsPageState
    extends State<ScholarshipDetailsPage> {
  late Future<ScholarshipDetails> future;
  late bool applied = widget.initiallyApplied;
  bool applying = false;

  @override
  void initState() {
    super.initState();
    future = fetchScholarshipDetails(widget.scholarshipId);
  }

  Future<void> _apply(ScholarshipDetails s) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Application?'),
        content: Text('Do you want to apply for "${s.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0DAB9B),
              foregroundColor: Colors.white,
            ),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => applying = true);
    final error = await submitScholarshipApplication(s.id);
    if (!mounted) return;
    setState(() => applying = false);

    if (error == null) {
      setState(() => applied = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Applied to "${s.title}"! Track it in Applications.'),
          backgroundColor: const Color(0xFF0DAB9B),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    }
  }

  // ==========================================================
  // INFORMATION SECTION
  // ==========================================================

  Widget _section(String title, String content, IconData icon) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: const Color(0xFF4355B9),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF172448),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(
              fontSize: 13,
              height: 1.6,
              color: Color(0xFF5F6879),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // REQUIREMENT ROW
  // ==========================================================

  Widget _requirementRow(
    String title,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: const Color(0xFF4355B9),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF7D8799),
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF172448),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // DETAILS CONTENT
  // ==========================================================

  Widget _detailsContent(ScholarshipDetails s) {
    final expired = isDeadlineExpired(s.deadline);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF0F8),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sponsorLogo(s.logoUrl, size: 56),
              const SizedBox(height: 14),
              Text(
                s.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172448),
                ),
              ),
              if (s.companyName != null &&
                  s.companyName!.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Offered by ${s.companyName!}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF5F6879),
                  ),
                ),
              ],

              if (expired)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE5E5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'EXPIRED - APPLICATION CLOSED',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFC62828),
                    ),
                  ),
                ),

              const SizedBox(height: 12),
              Text(
                s.amount == null
                    ? 'Funding amount not specified'
                    : 'RM ${s.amount!.round()}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF068D78),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Scholarship ID: ${s.id}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF7D8799),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        _section(
          'Eligibility Criteria',
          s.eligibilityCriteria,
          Icons.people_outline,
        ),

        _section(
          'Scholarship Requirements',
          s.scholarshipRequirements,
          Icons.description_outlined,
        ),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFE5E7EB),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Academic and Financial Requirements',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172448),
                ),
              ),
              const SizedBox(height: 18),

              _requirementRow(
                'Minimum CGPA',
                s.minCgpa?.toStringAsFixed(2) ?? 'Not specified',
                Icons.school_outlined,
              ),

              _requirementRow(
                'Maximum Household Income',
                s.maxHouseholdIncome == null
                    ? 'Not specified'
                    : 'RM ${s.maxHouseholdIncome!.round()}',
                Icons.account_balance_wallet_outlined,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: expired
                ? const Color(0xFFFFE5E5)
                : const Color(0xFFFFF5E5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: expired
                  ? const Color(0xFFFFBDBD)
                  : const Color(0xFFFFE0A6),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                color: expired
                    ? const Color(0xFFC62828)
                    : const Color(0xFFB7791F),
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expired
                          ? 'Application Deadline (Expired)'
                          : 'Application Deadline',
                      style: TextStyle(
                        fontSize: 12,
                        color: expired
                            ? const Color(0xFFC62828)
                            : const Color(0xFF9A6B1B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.deadline ?? 'No deadline specified',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF172448),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: (expired || applied || applying)
                ? null
                : () => _apply(s),
            icon: applying
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    applied ? Icons.check_circle_outline : Icons.send_outlined,
                    size: 18,
                  ),
            label: Text(
              applied
                  ? 'Already Applied'
                  : expired
                      ? 'Application Closed'
                      : 'Apply Now',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0DAB9B),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  // ==========================================================
  // BUILD DETAILS PAGE
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172448),
        elevation: 0,
        title: const Text(
          'Scholarship Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: FutureBuilder<ScholarshipDetails>(
        future: future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 45,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load scholarship details.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          future = fetchScholarshipDetails(
                            widget.scholarshipId,
                          );
                        });
                      },
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snap.hasData) {
            return const Center(
              child: Text('Scholarship information not found.'),
            );
          }

          return _detailsContent(snap.data!);
        },
      ),
    );
  }
}