import 'package:flutter/material.dart';

class StudentProfilePage extends StatefulWidget {
  const StudentProfilePage({super.key});

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage> {
  // Sample data for Student ID 1 from test_data.sql.
  // In Stage 2, this data will be loaded from the FastAPI/MySQL backend.
  final Map<String, String> _profile = {
    'studentName': 'Fara Aulia',
    'academicRecord': 'Dean list, strong in algorithm and data structures',
    'financialInformation': 'B40 household',
    'cgpa': '3.70',
    'householdIncome': '3000',
    'skills': 'Python, machine learning, Flutter',
    'extracurricular': 'Led university coding club, organised hackathon',
    'experience': 'Software intern building mobile apps',
  };

  static const Color navy = Color(0xFF172448);
  static const Color primary = Color(0xFF4355B9);
  static const Color teal = Color(0xFF0DAB9B);
  static const Color muted = Color(0xFF7D8799);
  static const Color border = Color(0xFFE5E7EB);

  List<String> get _skillList => _profile['skills']!
      .split(',')
      .map((skill) => skill.trim())
      .where((skill) => skill.isNotEmpty)
      .toList();

  Future<void> _editProfile() async {
    final nameController = TextEditingController(text: _profile['studentName']);
    final academicController =
        TextEditingController(text: _profile['academicRecord']);
    final financialController =
        TextEditingController(text: _profile['financialInformation']);
    final cgpaController = TextEditingController(text: _profile['cgpa']);
    final incomeController =
        TextEditingController(text: _profile['householdIncome']);
    final skillsController = TextEditingController(text: _profile['skills']);
    final extracurricularController =
        TextEditingController(text: _profile['extracurricular']);
    final experienceController =
        TextEditingController(text: _profile['experience']);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Edit Student Profile',
          style: TextStyle(fontWeight: FontWeight.w700, color: navy),
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _editField('Full name', nameController),
                _editField('Academic record', academicController,
                    maxLines: 2),
                _editField('Financial information', financialController),
                _editField('CGPA', cgpaController,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true)),
                _editField('Household income (RM)', incomeController,
                    keyboardType: TextInputType.number),
                _editField('Skills (separate with commas)', skillsController,
                    maxLines: 2),
                _editField('Extracurricular activities', extracurricularController,
                    maxLines: 2),
                _editField('Experience', experienceController, maxLines: 2),
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Student ID 1 cannot be changed here.',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: primary),
            onPressed: () {
              final cgpa = double.tryParse(cgpaController.text.trim());
              final income = double.tryParse(incomeController.text.trim());

              if (nameController.text.trim().isEmpty ||
                  cgpa == null ||
                  cgpa < 0 ||
                  cgpa > 4.00 ||
                  income == null ||
                  income < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Please enter a name, a valid CGPA (0–4.00) and a valid household income.',
                    ),
                  ),
                );
                return;
              }

              setState(() {
                _profile['studentName'] = nameController.text.trim();
                _profile['academicRecord'] = academicController.text.trim();
                _profile['financialInformation'] =
                    financialController.text.trim();
                _profile['cgpa'] = cgpa.toStringAsFixed(2);
                _profile['householdIncome'] = income.toStringAsFixed(2);
                _profile['skills'] = skillsController.text.trim();
                _profile['extracurricular'] =
                    extracurricularController.text.trim();
                _profile['experience'] = experienceController.text.trim();
              });

              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Profile updated for this session. Database saving will be connected in the next step.',
                  ),
                ),
              );
            },
            child: const Text('Save changes'),
          ),
        ],
      ),
    );

    nameController.dispose();
    academicController.dispose();
    financialController.dispose();
    cgpaController.dispose();
    incomeController.dispose();
    skillsController.dispose();
    extracurricularController.dispose();
    experienceController.dispose();
  }

  Widget _editField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: const Color(0xFFF7F8FA),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth =
            constraints.maxWidth > 1040 ? 1040.0 : constraints.maxWidth;
        final isWide = availableWidth >= 760;
        final cardWidth =
            isWide ? (availableWidth - 16) / 2 : availableWidth;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'My Profile',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                color: navy,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'View and manage your student information.',
                              style: TextStyle(fontSize: 13, color: muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: _editProfile,
                        icon: const Icon(Icons.edit_outlined, size: 17),
                        label: const Text('Edit Profile'),
                        style: FilledButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _profileHeader(),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(width: cardWidth, child: _personalCard()),
                      SizedBox(width: cardWidth, child: _academicCard()),
                      SizedBox(width: cardWidth, child: _financialCard()),
                      SizedBox(width: cardWidth, child: _skillsCard()),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, color: primary, size: 19),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'This is the sample profile for Student ID 1. Profile changes are currently temporary and will be connected to the database in the next implementation step.',
                            style: TextStyle(
                              color: Color(0xFF354477),
                              fontSize: 12,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _profileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4355B9), Color(0xFF293B91)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 420;
          final identity = Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.17),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.45), width: 2),
                ),
                child: const Center(
                  child: Text(
                    'FA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _profile['studentName']!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Student ID: 1',
                      style: TextStyle(color: Color(0xFFE0E7FF), fontSize: 13),
                    ),
                    const SizedBox(height: 9),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Student Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [identity, const SizedBox(height: 18), _cgpaBadge()],
            );
          }

          return Row(
            children: [Expanded(child: identity), const SizedBox(width: 16), _cgpaBadge()],
          );
        },
      ),
    );
  }

  Widget _cgpaBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CURRENT CGPA',
            style: TextStyle(
              color: muted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            _profile['cgpa']!,
            style: const TextStyle(
              color: navy,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: iconColor, size: 19),
              ),
              const SizedBox(width: 11),
              Text(
                title,
                style: const TextStyle(
                  color: navy,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          ...children,
        ],
      ),
    );
  }

  Widget _personalCard() => _sectionCard(
        title: 'Personal Information',
        icon: Icons.person_outline,
        iconColor: primary,
        children: [
          _detailRow('Full name', _profile['studentName']!),
          const SizedBox(height: 13),
          _detailRow('Student ID', '1'),
        ],
      );

  Widget _academicCard() => _sectionCard(
        title: 'Academic Information',
        icon: Icons.school_outlined,
        iconColor: teal,
        children: [
          _detailRow('CGPA', _profile['cgpa']!),
          const SizedBox(height: 13),
          _detailRow('Academic record', _profile['academicRecord']!),
        ],
      );

  Widget _financialCard() => _sectionCard(
        title: 'Financial Information',
        icon: Icons.account_balance_wallet_outlined,
        iconColor: const Color(0xFFD97706),
        children: [
          _detailRow('Household category', _profile['financialInformation']!),
          const SizedBox(height: 13),
          _detailRow(
            'Household income',
            'RM ${_profile['householdIncome']}',
          ),
        ],
      );

  Widget _skillsCard() => _sectionCard(
        title: 'Skills and Experience',
        icon: Icons.workspace_premium_outlined,
        iconColor: const Color(0xFF8B5CF6),
        children: [
          const Text(
            'Skills',
            style: TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: _skillList
                .map(
                  (skill) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(
                        color: primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 15),
          _detailRow('Extracurricular activities', _profile['extracurricular']!),
          const SizedBox(height: 13),
          _detailRow('Experience', _profile['experience']!),
        ],
      );

  Widget _detailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value.isEmpty ? 'Not provided' : value,
          style: const TextStyle(
            color: navy,
            fontSize: 13,
            height: 1.4,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
