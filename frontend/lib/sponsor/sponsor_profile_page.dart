import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import '../core/api_config.dart';

class SponsorProfilePage extends StatefulWidget {
  const SponsorProfilePage({super.key});

  @override
  State<SponsorProfilePage> createState() => _SponsorProfilePageState();
}

class _SponsorProfilePageState extends State<SponsorProfilePage> {
  final companyCtrl = TextEditingController();
  final contactCtrl = TextEditingController();
  final activityCtrl = TextEditingController();
  final logoCtrl = TextEditingController();

  late Future<void> loading = _load();
  bool editing = false;
  bool saving = false;
  String email = '';
  String? error;

  @override
  void dispose() {
    companyCtrl.dispose();
    contactCtrl.dispose();
    activityCtrl.dispose();
    logoCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (currentSponsorId == null) {
      throw Exception('No sponsor is logged in.');
    }
    final res = await http
        .get(Uri.parse('$baseUrl/sponsors/$currentSponsorId'))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) throw Exception('Server error ${res.statusCode}');
    final d = jsonDecode(res.body) as Map<String, dynamic>;
    companyCtrl.text = (d['company_name'] ?? '').toString();
    contactCtrl.text = (d['contact_info'] ?? '').toString();
    activityCtrl.text = (d['sponsor_activity'] ?? '').toString();
    logoCtrl.text = (d['logo_url'] ?? '').toString();
    email = (d['email'] ?? '').toString();
  }

  Future<void> _save() async {
    if (companyCtrl.text.trim().isEmpty) {
      setState(() => error = 'Company name cannot be empty.');
      return;
    }

    setState(() {
      saving = true;
      error = null;
    });

    try {
      final res = await http
          .put(
            Uri.parse('$baseUrl/sponsors/$currentSponsorId'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'company_name': companyCtrl.text.trim(),
              'contact_info': contactCtrl.text.trim(),
              'sponsor_activity': activityCtrl.text.trim(),
              'logo_url': logoCtrl.text.trim().isEmpty
                  ? null
                  : logoCtrl.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) throw Exception('Server error ${res.statusCode}');
      if (!mounted) return;
      setState(() {
        editing = false;
        saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sponsor profile updated!'),
          backgroundColor: Color(0xFF0DAB9B),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        saving = false;
        error = 'Could not save changes. Is uvicorn running?';
      });
    }
  }

  Widget _logoAvatar() {
    final url = logoCtrl.text.trim();
    return CircleAvatar(
      radius: 32,
      backgroundColor: const Color(0xFF0DAB9B),
      child: url.isEmpty
          ? const Icon(Icons.business_outlined, color: Colors.white, size: 30)
          : ClipOval(
              child: Image.network(
                url,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.business_outlined,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
    );
  }

  Widget _viewField(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF7D8799),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Text(
                value.trim().isEmpty ? 'Not added yet' : value,
                style: TextStyle(
                  fontSize: 14,
                  color: value.trim().isEmpty
                      ? const Color(0xFF98A3B5)
                      : const Color(0xFF172448),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _editField(
    String label,
    TextEditingController ctrl, {
    int lines = 1,
    String? hint,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
          controller: ctrl,
          maxLines: lines,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
          ),
        ),
      );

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
                  'Could not load sponsor profile.',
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

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'ORGANIZATION SETTINGS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF7D8799),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sponsor profile',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172448),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F7F1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _logoAvatar(),
                  const SizedBox(height: 12),
                  Text(
                    companyCtrl.text.trim().isEmpty
                        ? 'Sponsor'
                        : companyCtrl.text.trim(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172448),
                    ),
                  ),
                  if (email.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF4B6B68),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
            if (editing) ...[
              _editField('Company Name', companyCtrl),
              _editField('Contact Info (phone / website)', contactCtrl),
              _editField('About / Scholarship Focus', activityCtrl, lines: 3),
              _editField(
                'Company Logo URL (optional)',
                logoCtrl,
                hint: 'https://example.com/logo.png',
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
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
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0DAB9B),
                        foregroundColor: Colors.white,
                      ),
                      child: saving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              _viewField('Company Name', companyCtrl.text),
              _viewField('Email Address', email),
              _viewField('Contact Info', contactCtrl.text),
              _viewField('About / Scholarship Focus', activityCtrl.text),
              _viewField('Company Logo URL', logoCtrl.text),
              const SizedBox(height: 6),
              ElevatedButton.icon(
                onPressed: () => setState(() => editing = true),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit Profile'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0DAB9B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () async {
                await clearSession();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
              },
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Sign Out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        );
      },
    );
  }
}