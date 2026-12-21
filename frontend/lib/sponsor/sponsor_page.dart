import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import '../core/api_config.dart';

class _Sch {
  final int id;
  final String title;
  _Sch(this.id, this.title);
}

class _Applicant {
  final int studentId;
  final String name, status;
  final double score;
  _Applicant(this.studentId, this.name, this.status, this.score);
}

Color _statusColor(String s) {
  switch (s) {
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

class SponsorPage extends StatefulWidget {
  const SponsorPage({super.key});

  @override
  State<SponsorPage> createState() => _SponsorPageState();
}

class _SponsorPageState extends State<SponsorPage> {
  late Future<List<_Sch>> schFuture = _loadScholarships();
  Future<List<_Applicant>>? appFuture;
  int? selected;
  final shortlisted = <int>{};

  Future<List<_Sch>> _loadScholarships() async {
    final res = await http
        .get(Uri.parse('$baseUrl/scholarships'))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) throw Exception('Server error ${res.statusCode}');
    final d = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (d['scholarships'] as List).map((s) {
      final m = s as Map<String, dynamic>;
      final id = m['scholarship_ID'] as int;
      return _Sch(id, (m['title'] ?? 'Scholarship $id') as String);
    }).toList();
    if (list.isNotEmpty) {
      selected ??= list.first.id;
      appFuture = _loadApplicants(selected!);
    }
    return list;
  }

  Future<List<_Applicant>> _loadApplicants(int id) async {
    final res = await http
        .get(Uri.parse('$baseUrl/scholarships/$id/ranked-applicants'))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) throw Exception('Server error ${res.statusCode}');
    final d = jsonDecode(res.body) as Map<String, dynamic>;
    return (d['applicants'] as List).map((a) {
      final m = a as Map<String, dynamic>;
      return _Applicant(
        m['student_ID'] as int,
        (m['student_name'] ?? '') as String,
        (m['tracking_status'] ?? 'Submitted') as String,
        (m['match_percentage'] as num).toDouble(),
      );
    }).toList();
  }

  Widget _stat(String value, String label, IconData icon, Color color) => Expanded(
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
              Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF7D8799))),
            ],
          ),
        ),
      );

  Widget _row(int rank, _Applicant a) {
    final isShort = shortlisted.contains(a.studentId);
    final color = _statusColor(a.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: const Color(0xFFEEF0F8),
                child: Text(
                  '$rank',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4355B9),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  a.name,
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
                child: Text(
                  '${a.score.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF068D78),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  a.status,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
                ),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  isShort ? shortlisted.remove(a.studentId) : shortlisted.add(a.studentId);
                }),
                icon: Icon(isShort ? Icons.check : Icons.add, size: 16),
                label: Text(isShort ? 'Shortlisted' : 'Shortlist'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _applicants() {
    final f = appFuture;
    if (f == null) return const SizedBox();
    return FutureBuilder<List<_Applicant>>(
      future: f,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.hasError) {
          return const Text(
            'Could not load applicants.',
            style: TextStyle(color: Color(0xFF7D8799)),
          );
        }
        final apps = snap.data!;
        if (apps.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'No ranked applicants yet. Students appear here after they apply and run matching.',
              style: TextStyle(color: Color(0xFF7D8799)),
            ),
          );
        }
        return Column(
          children: [for (var i = 0; i < apps.length; i++) _row(i + 1, apps[i])],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<_Sch>>(
      future: schFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Could not reach the server. Is uvicorn running?',
                  style: TextStyle(color: Color(0xFF7D8799)),
                ),
                TextButton(
                  onPressed: () => setState(() => schFuture = _loadScholarships()),
                  child: const Text('Try again'),
                ),
              ],
            ),
          );
        }
        final list = snap.data!;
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
            const Text(
              'Sponsor overview',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _stat(list.length.toString().padLeft(2, '0'), 'Active listings',
                    Icons.school_outlined, const Color(0xFF4355B9)),
                const SizedBox(width: 10),
                _stat(shortlisted.length.toString().padLeft(2, '0'), 'Shortlisted',
                    Icons.star_outline, const Color(0xFF0DAB9B)),
              ],
            ),
            const SizedBox(height: 24),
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
              'Only applicants who pass the CGPA and income rules are ranked. '
              'Review their evidence before any decision.',
              style: TextStyle(fontSize: 12, height: 1.5, color: Color(0xFF7D8799)),
            ),
            const SizedBox(height: 14),
            if (list.isEmpty)
              const Text('No scholarships yet.', style: TextStyle(color: Color(0xFF7D8799)))
            else ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: DropdownButton<int>(
                  value: selected,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: [
                    for (final s in list) DropdownMenuItem(value: s.id, child: Text(s.title)),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() {
                      selected = v;
                      appFuture = _loadApplicants(v);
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