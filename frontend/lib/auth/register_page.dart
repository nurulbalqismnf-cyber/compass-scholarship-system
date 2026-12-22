import 'package:material_ui/material_ui.dart';
import 'sign_in_page.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/api_config.dart';

class RegisterPage extends StatefulWidget {
  final bool isSponsor;
  const RegisterPage({super.key, this.isSponsor = false});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  bool hidePassword = true;
  bool hideConfirmPassword = true;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final studentIdController = TextEditingController();
  final universityController = TextEditingController();
  final contactController = TextEditingController();

  final Color navy = const Color(0xFF172448);

  Color get accentColor =>
      widget.isSponsor ? const Color(0xFF0DAB9B) : const Color(0xFF4355B9);

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    studentIdController.dispose();
    universityController.dispose();
    contactController.dispose();
    super.dispose();
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool isPassword = false,
    bool hideText = false,
    VoidCallback? togglePassword,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isPassword && hideText,
          keyboardType: keyboardType,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter your ${label.toLowerCase()}.';
            }

            if (label == 'Email Address' &&
                !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim())) {
              return 'Please enter a valid email address.';
            }

            return null;
          },
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: accentColor),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      hideText
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: togglePassword,
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: accentColor,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

    Future<void> register() async {
    if (!_formKey.currentState!.validate()) return;

    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match. Please try again.')),
      );
      return;
    }

    if (passwordController.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must contain at least 8 characters.')),
      );
      return;
    }

    if (!widget.isSponsor) {
      try {
        final res = await http
            .post(
              Uri.parse('$baseUrl/students'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'student_name': nameController.text.trim()}),
            )
            .timeout(const Duration(seconds: 8));
        if (res.statusCode != 200) throw Exception('Server error ${res.statusCode}');
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        demoStudentId = data['student_ID'] as int;
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not create student. Is uvicorn running?')),
        );
        return;
      }
    }

    if (!mounted) return;
    final route = widget.isSponsor ? '/sponsor' : '/student';
    Navigator.pushNamedAndRemoveUntil(context, route, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final isSponsor = widget.isSponsor;

    return Scaffold(
      backgroundColor:
          isSponsor ? const Color(0xFFF0FAF8) : const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor:
            isSponsor ? const Color(0xFFF0FAF8) : const Color(0xFFF7F8FA),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: navy),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isSponsor ? 'Sponsor Registration' : 'Create Student Account',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        isSponsor
                            ? Icons.business_outlined
                            : Icons.school_outlined,
                        size: 48,
                        color: accentColor,
                      ),
                      const SizedBox(height: 16),

                      Text(
                        isSponsor ? 'Sponsor Portal' : 'Join COMPASS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        isSponsor
                            ? 'Register your organisation to publish scholarships and review ranked applicants.'
                            : 'Create a student account to discover matched scholarships.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),

                      const SizedBox(height: 28),

                      buildTextField(
                        label: isSponsor ? 'Company Name' : 'Full Name',
                        controller: nameController,
                        icon: isSponsor
                            ? Icons.business_outlined
                            : Icons.person_outline,
                      ),

                      const SizedBox(height: 18),

                      if (!isSponsor) ...[
                        buildTextField(
                          label: 'Student ID',
                          controller: studentIdController,
                          icon: Icons.badge_outlined,
                        ),
                        const SizedBox(height: 18),

                        buildTextField(
                          label: 'University',
                          controller: universityController,
                          icon: Icons.account_balance_outlined,
                        ),
                        const SizedBox(height: 18),
                      ] else ...[
                        buildTextField(
                          label: 'Contact Number',
                          controller: contactController,
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 18),
                      ],

                      buildTextField(
                        label: 'Email Address',
                        controller: emailController,
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),

                      const SizedBox(height: 18),

                      buildTextField(
                        label: 'Password',
                        controller: passwordController,
                        icon: Icons.lock_outline,
                        isPassword: true,
                        hideText: hidePassword,
                        togglePassword: () {
                          setState(() {
                            hidePassword = !hidePassword;
                          });
                        },
                      ),

                      const SizedBox(height: 18),

                      buildTextField(
                        label: 'Confirm Password',
                        controller: confirmPasswordController,
                        icon: Icons.lock_outline,
                        isPassword: true,
                        hideText: hideConfirmPassword,
                        togglePassword: () {
                          setState(() {
                            hideConfirmPassword = !hideConfirmPassword;
                          });
                        },
                      ),

                      const SizedBox(height: 28),

                      SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: register,
                          style: FilledButton.styleFrom(
                            backgroundColor: accentColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isSponsor
                                ? 'Create Sponsor Account'
                                : 'Create Student Account',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Already have an account? '),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SignInPage(),
                                ),
                              );
                            },
                            child: Text(
                              'Sign In',
                              style: TextStyle(
                                color: accentColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}