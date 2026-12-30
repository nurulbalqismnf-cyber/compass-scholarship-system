import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import 'sign_in_page.dart';

class RegisterPage extends StatefulWidget {
  final bool isSponsor;

  const RegisterPage({
    super.key,
    this.isSponsor = false,
  });

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isRegistering = false;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final studentIdController = TextEditingController();
  final universityController = TextEditingController();
  final contactController = TextEditingController();

  final Color navy = const Color(0xFF172448);

  Color get accentColor => widget.isSponsor
      ? const Color(0xFF0DAB9B)
      : const Color(0xFF4355B9);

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
    bool isConfirmPassword = false,
    bool? hideText,
    VoidCallback? togglePassword,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: isPassword || isConfirmPassword
          ? (hideText ?? false)
          : false,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: accentColor),
        suffixIcon: isPassword || isConfirmPassword
            ? IconButton(
                icon: Icon(
                  (hideText ?? false)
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
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter $label';
        }

//validate email format, apssword length, and configuration
        if (label == 'Email Address') {
          final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

          if (!emailRegex.hasMatch(value.trim())) {
            return 'Please enter a valid email address';
          }
        }

        if (isPassword && value.length < 8) {
          return 'Password must be at least 8 characters';
        }

        if (isConfirmPassword && value != passwordController.text) {
          return 'Passwords do not match';
        }

        return null;
      },
    );
  }

  Future<void> register() async {
    if (isRegistering) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isRegistering = true;
    });

    try {
      final endpoint =
          widget.isSponsor ? '/register/sponsor' : '/register/student';
      final body = widget.isSponsor
          ? {
              'company_name': nameController.text.trim(),
              'contact_info': contactController.text.trim(),
              'email': emailController.text.trim(),
              'password': passwordController.text,
            }
          : {
              'student_name': nameController.text.trim(),
              'student_number': studentIdController.text.trim(),
              'university': universityController.text.trim(),
              'email': emailController.text.trim(),
              'password': passwordController.text,
            };

      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      final responseData = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              responseData['message'] ?? 'Registered successfully!',
            ),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushNamedAndRemoveUntil(
          context,
          widget.isSponsor ? '/sponsor/signin' : '/signin',
          (_) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              responseData['detail'] ?? 'Registration failed.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to connect to backend: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isRegistering = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSponsor = widget.isSponsor;

    return Scaffold(
      backgroundColor: isSponsor
          ? const Color(0xFFF0FAF8)
          : const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: isSponsor
            ? const Color(0xFFF0FAF8)
            : const Color(0xFFF7F8FA),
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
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
                        const SizedBox(height: 12),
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
                          isConfirmPassword: true,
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
                            onPressed: isRegistering ? null : register,
                            style: FilledButton.styleFrom(
                              backgroundColor: accentColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: isRegistering
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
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
                                    builder: (_) => SignInPage(
                                      isSponsor: widget.isSponsor,
                                    ),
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
      ),
    );
  }
}