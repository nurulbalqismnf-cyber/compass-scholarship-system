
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
// SCHOLARSHIP MATCH MODEL
// ============================================================

class ScholarshipMatch {
  final int id;
  final String title;
  final double score;
  final double? amount;
  final String? deadline;
  final Map<String, double> breakdown;
  final List<String> matchedKeywords;

  ScholarshipMatch({
    required this.id,
    required this.title,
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

  // ==========================================================
  // OPEN SCHOLARSHIP DETAILS PAGE
  // ==========================================================

  void _openDetails(ScholarshipMatch scholarship) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScholarshipDetailsPage(
          scholarshipId: scholarship.id,
        ),
      ),
    );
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
                child: Text(
                  m.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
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

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => _showWhy(m),
                child: const Text('Why this match?'),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                onPressed: () => _openDetails(m),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4355B9),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('View Details'),
              ),
            ],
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

  const ScholarshipDetailsPage({
    super.key,
    required this.scholarshipId,
  });

  @override
  State<ScholarshipDetailsPage> createState() =>
      _ScholarshipDetailsPageState();
}

class _ScholarshipDetailsPageState
    extends State<ScholarshipDetailsPage> {
  late Future<ScholarshipDetails> future;

  @override
  void initState() {
    super.initState();
    future = fetchScholarshipDetails(widget.scholarshipId);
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
              const Icon(
                Icons.school_outlined,
                size: 36,
                color: Color(0xFF4355B9),
              ),
              const SizedBox(height: 14),
              Text(
                s.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172448),
                ),
              ),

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
