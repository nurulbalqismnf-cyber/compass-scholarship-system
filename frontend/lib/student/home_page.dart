import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'explore_page.dart';
import '../core/api_config.dart';

typedef HomeData = ({
  String name,
  List<ScholarshipMatch> matches,
  int profilePercent,
  String nextHint,
});

const _profileFields = [
  ('student_name', 'full name'),
  ('cgpa', 'CGPA'),
  ('household_income', 'household income'),
  ('academic_record', 'academic record'),
  ('skills', 'skills'),
  ('extracurricular', 'activities'),
  ('experience', 'experience'),
];

Future<HomeData> fetchHomeData() async {
  final results = await Future.wait([
    http
        .post(Uri.parse('$baseUrl/matchmaking/$demoStudentId'))
        .timeout(const Duration(seconds: 8)),
    http
        .get(Uri.parse('$baseUrl/students/$demoStudentId'))
        .timeout(const Duration(seconds: 8)),
  ]);

  final matchRes = results[0];
  final profileRes = results[1];

  if (matchRes.statusCode != 200) {
    throw Exception('Server error ${matchRes.statusCode}');
  }

  final data = jsonDecode(matchRes.body) as Map<String, dynamic>;

  int percent = 0;
  String hint = 'Update your profile to improve matches';

  if (profileRes.statusCode == 200) {
    final p = jsonDecode(profileRes.body) as Map<String, dynamic>;
    final missing = <String>[];
    int filled = 0;

    for (final (key, label) in _profileFields) {
      final v = p[key];
      if (v != null && v.toString().trim().isNotEmpty) {
        filled++;
      } else {
        missing.add(label);
      }
    }

    percent = (filled * 100 / _profileFields.length).round();
    hint = missing.isEmpty
        ? 'Your profile is ready for matching!'
        : 'Add your ${missing.first}';
  }

  return (
    name: (data['student_name'] ?? 'there') as String,
    matches: (data['matches'] as List)
        .map((m) => ScholarshipMatch.fromJson(m as Map<String, dynamic>))
        .toList(),
    profilePercent: percent,
    nextHint: hint,
  );
}

class HomePage extends StatefulWidget {
  final void Function(int) onGo;
  const HomePage({super.key, required this.onGo});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<HomeData> future = fetchHomeData();

  Widget _hero() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2B3C93), Color(0xFF4355B9)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'YOUR FUTURE STARTS HERE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: Color(0xFFC6D5FF),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Scholarships made for you.',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => widget.onGo(1),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF4355B9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Explore my matches →'),
            ),
          ],
        ),
      );

  Widget _stat(String value, String label, IconData icon, Color color) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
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
                style: const TextStyle(fontSize: 12, color: Color(0xFF7D8799)),
              ),
            ],
          ),
        ),
      );

  Widget _profileCard(int percent, String hint) => InkWell(
        onTap: () => widget.onGo(3),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFECF8F7),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                percent == 100 ? 'Profile complete' : 'Complete your profile',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172448),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$percent% complete · $hint',
                style: const TextStyle(fontSize: 12, color: Color(0xFF718E8E)),
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: (percent / 100).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: const Color(0xFFCEE3E2),
                color: const Color(0xFF0DAB9B),
              ),
            ],
          ),
        ),
      );

  Widget _tile(ScholarshipMatch m) {
    final logoUrl = (m.logoUrl ?? '').trim();
    return InkWell(
      onTap: () => widget.onGo(1),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF0F8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: logoUrl.isEmpty
                  ? const Icon(Icons.school_outlined, color: Color(0xFF4355B9))
                  : Image.network(
                      logoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.school_outlined,
                        color: Color(0xFF4355B9),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF172448),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${m.amount == null ? '' : 'RM ${m.amount!.round()} · '}'
                    '${m.deadline ?? 'No deadline'}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF7D8799)),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F7F1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${m.score.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF068D78),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<HomeData>(
      future: future,
      builder: (context, snap) {
        final loading = snap.connectionState != ConnectionState.done;
        final data = snap.data;
        final first = data == null ? 'there' : data.name.split(' ').first;
        final matches = data?.matches ?? <ScholarshipMatch>[];

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'WELCOME BACK',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF7D8799),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Hi, $first! 👋',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),
            const SizedBox(height: 18),
            _hero(),
            const SizedBox(height: 16),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (snap.hasError)
              Column(
                children: [
                  const Text(
                    'Could not reach the server. Is uvicorn running?',
                    style: TextStyle(color: Color(0xFF7D8799)),
                  ),
                  TextButton(
                    onPressed: () => setState(() => future = fetchHomeData()),
                    child: const Text('Try again'),
                  ),
                ],
              )
            else ...[
              Row(
                children: [
                  _stat(
                    matches.length.toString().padLeft(2, '0'),
                    'Potential matches',
                    Icons.auto_awesome_outlined,
                    const Color(0xFF4355B9),
                  ),
                  const SizedBox(width: 10),
                  _stat(
                    matches.isEmpty
                        ? '-'
                        : '${matches.first.score.toStringAsFixed(1)}%',
                    'Best profile fit',
                    Icons.trending_up,
                    const Color(0xFF0DAB9B),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _profileCard(data!.profilePercent, data.nextHint),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Top matches for you',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172448),
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onGo(1),
                    child: const Text('View all'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (matches.isEmpty)
                const Text(
                  'No matching scholarships yet.',
                  style: TextStyle(color: Color(0xFF7D8799)),
                ),
              for (final m in matches.take(2)) _tile(m),
            ],
          ],
        );
      },
    );
  }
}