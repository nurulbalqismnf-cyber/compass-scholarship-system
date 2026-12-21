import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import '../core/api_config.dart';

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
      id: j['scholarship_ID'] as int,
      title: (j['title'] ?? 'Scholarship ${j['scholarship_ID']}') as String,
      score: (j['match_percentage'] as num).toDouble(),
      amount: j['fund_amount'] == null ? null : (j['fund_amount'] as num).toDouble(),
      deadline: j['deadline'] as String?,
      breakdown: ((j['breakdown'] ?? <String, dynamic>{}) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, (v as num).toDouble())),
      matchedKeywords: ((j['matched_keywords'] ?? const []) as List)
          .map((k) => k.toString())
          .toList(),
    );
  }
}

Future<List<ScholarshipMatch>> fetchMatches() async {
  final res = await http
      .post(Uri.parse('$baseUrl/matchmaking/$demoStudentId'))
      .timeout(const Duration(seconds: 8));
  if (res.statusCode != 200) throw Exception('Server error ${res.statusCode}');
  final data = jsonDecode(res.body) as Map<String, dynamic>;
  return (data['matches'] as List)
      .map((m) => ScholarshipMatch.fromJson(m as Map<String, dynamic>))
      .toList();
}

const _labels = {
  'skills': 'Skills',
  'academic': 'Academic record',
  'experience': 'Experience',
  'extracurricular': 'Activities',
};

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  late Future<List<ScholarshipMatch>> future = fetchMatches();
  String query = '';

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
              style: const TextStyle(fontSize: 12, color: Color(0xFF7D8799)),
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
                style: TextStyle(fontSize: 12, color: Color(0xFF7D8799)),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final kw in m.matchedKeywords)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F7F1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFB5E8DC)),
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
              style: TextStyle(fontSize: 11, height: 1.5, color: Color(0xFF98A3B5)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(ScholarshipMatch m) {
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
                child: const Icon(Icons.school_outlined, color: Color(0xFF4355B9)),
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
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                      style: TextStyle(fontSize: 9, color: Color(0xFF068D78)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.payments_outlined, size: 16, color: Color(0xFF7D8799)),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  m.amount == null ? 'Amount not set' : 'RM ${m.amount!.round()}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const Icon(Icons.calendar_today_outlined, size: 15, color: Color(0xFF7D8799)),
              const SizedBox(width: 5),
              Text(m.deadline ?? 'No deadline', style: const TextStyle(fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _showWhy(m),
              child: const Text('Why this match?'),
            ),
          ),
        ],
      ),
    );
  }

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
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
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
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snap.hasError) {
              return Column(
                children: [
                  const Text(
                    'Could not reach the server. Is uvicorn running?',
                    style: TextStyle(color: Color(0xFF7D8799)),
                  ),
                  TextButton(
                    onPressed: () => setState(() => future = fetchMatches()),
                    child: const Text('Try again'),
                  ),
                ],
              );
            }
            final list = snap.data!
                .where((m) => m.title.toLowerCase().contains(query.toLowerCase()))
                .toList();
            if (list.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text(
                    'No matching scholarships yet.',
                    style: TextStyle(color: Color(0xFF7D8799)),
                  ),
                ),
              );
            }
            return Column(children: list.map(_card).toList());
          },
        ),
      ],
    );
  }
}