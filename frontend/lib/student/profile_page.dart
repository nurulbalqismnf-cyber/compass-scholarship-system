import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import '../core/api_config.dart';

class _F {
  final String key, label;
  final bool number;
  final int lines;
  const _F(this.key, this.label, {this.number = false, this.lines = 1});
}

const _fields = [
  _F('cgpa', 'Current CGPA (0.00 - 4.00)', number: true),
  _F('household_income', 'Household income (RM)', number: true),
  _F('academic_record', 'Academic record', lines: 2),
  _F('skills', 'Skills', lines: 2),
  _F('extracurricular', 'Activities', lines: 2),
  _F('experience', 'Experience', lines: 2),
];

class ProfilePage extends StatefulWidget {
  final VoidCallback onSaved;
  const ProfilePage({super.key, required this.onSaved});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final name = TextEditingController();
  final ctrls = {for (final f in _fields) f.key: TextEditingController()};
  late Future<void> loading = _load();
  bool editing = false;
  bool saving = false;
  String? error;
  String studentNumber = '';
  String email = '';

  @override
  void dispose() {
    name.dispose();
    for (final c in ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _txt(dynamic v) {
    if (v == null) return '';
    if (v is num) return v == v.roundToDouble() ? v.round().toString() : v.toString();
    return v.toString();
  }

  Future<void> _load() async {
    final res = await http
        .get(Uri.parse('$baseUrl/students/$demoStudentId'))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) throw Exception('Server error ${res.statusCode}');
    final d = jsonDecode(res.body) as Map<String, dynamic>;
    name.text = _txt(d['student_name']);
    studentNumber = _txt(d['student_number']);
    email = _txt(d['email']);
    for (final f in _fields) {
      ctrls[f.key]!.text = _txt(d[f.key]);
    }
  }

//validate cgpa and household income before saving profile
  Future<void> _save() async {
    final cgpa = double.tryParse(ctrls['cgpa']!.text.trim());
    final income = double.tryParse(ctrls['household_income']!.text.trim());
    if (name.text.trim().isEmpty) {
      setState(() => error = 'Please enter your name');
      return;
    }
    if (cgpa == null || cgpa < 0 || cgpa > 4) {
      setState(() => error = 'CGPA must be between 0.00 and 4.00');
      return;
    }
    if (income == null || income < 0) {
      setState(() => error = 'Please enter a valid household income');
      return;
    }

    setState(() {
      saving = true;
      error = null;
    });

    try {
      final body = <String, dynamic>{
        'student_name': name.text.trim(),
        'cgpa': cgpa,
        'household_income': income,
        for (final f in _fields.where((f) => !f.number)) f.key: ctrls[f.key]!.text.trim(),
      };
      final res = await http
          .put(
            Uri.parse('$baseUrl/students/$demoStudentId'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) throw Exception('Server error ${res.statusCode}');
      if (!mounted) return;
      setState(() {
        editing = false;
        saving = false;
      });

      //refresh AI matches immediately sfter saving profile
      widget.onSaved();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved! Here are your matched scholarships.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        saving = false;
        error = 'Could not save. Is uvicorn running?';
      });
    }
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          t,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF7D8799),
          ),
        ),
      );

  Widget _view(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(label),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Text(
                value.isEmpty ? 'Not added yet' : value,
                style: TextStyle(
                  fontSize: 14,
                  color: value.isEmpty ? const Color(0xFF98A3B5) : const Color(0xFF172448),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _edit(String label, TextEditingController c,
          {bool number = false, int lines = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
          controller: c,
          maxLines: lines,
          keyboardType: number
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.multiline,
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
          ),
        ),
      );

  Widget _body() {
    final filled = [name.text, ...ctrls.values.map((c) => c.text)]
        .where((t) => t.trim().isNotEmpty)
        .length;
    final percent = (filled * 100 / (1 + _fields.length)).round();
    final initials = name.text
        .trim()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'YOUR INFORMATION, ONE TIME',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF7D8799),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Student profile',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172448),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF0F8),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF4355B9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  initials.isEmpty ? '?' : initials,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                name.text.isEmpty ? 'Your name' : name.text,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172448),
                ),
              ),
              if (studentNumber.isNotEmpty || email.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  [studentNumber, email].where((t) => t.isNotEmpty).join(' · '),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF7D8799)),
                ),
              ],
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F7F1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$percent% profile complete',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF068D78),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'ACADEMIC & FINANCIAL DETAILS',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            color: Color(0xFF7D8799),
          ),
        ),
        const SizedBox(height: 12),
        if (editing) ...[
          _edit('Full name', name),
          for (final f in _fields) _edit(f.label, ctrls[f.key]!, number: f.number, lines: f.lines),
        ] else
          for (final f in _fields) _view(f.label, ctrls[f.key]!.text),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(error!, style: const TextStyle(color: Color(0xFFDC2626))),
          ),
        if (!editing)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4355B9),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => setState(() => editing = true),
              child: const Text('Edit profile'),
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: saving
                      ? null
                      : () => setState(() {
                            editing = false;
                            error = null;
                            loading = _load();
                          }),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4355B9),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: saving ? null : _save,
                  child: Text(saving ? 'Saving...' : 'Save changes'),
                ),
              ),
            ],
          ),
        const SizedBox(height: 12),
        const Text(
          'These details feed the AI matching, so keep them up to date.',
          style: TextStyle(fontSize: 12, color: Color(0xFF98A3B5)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: loading,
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
                  'Could not load your profile. Is uvicorn running?',
                  style: TextStyle(color: Color(0xFF7D8799)),
                ),
                TextButton(
                  onPressed: () => setState(() => loading = _load()),
                  child: const Text('Try again'),
                ),
              ],
            ),
          );
        }
        return _body();
      },
    );
  }
}