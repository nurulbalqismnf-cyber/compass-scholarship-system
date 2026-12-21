
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'sign_in_page.dart';

const String baseUrl = 'http://127.0.0.1:8001';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  static const Color primaryBlue = Color(0xFF4355B9);
  static const Color navy = Color(0xFF172448);
  static const Color grey = Color(0xFF7D8799);

  String accountType = 'Student';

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

  Widget buildTextField(
    String label,
    String hint,
    TextEditingController controller, {
    bool isPassword = false,
    bool isConfirmPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final hide = isPassword
        ? hidePassword
        : hideConfirmPassword;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText:
            isPassword || isConfirmPassword ? hide : false,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(
            isPassword || isConfirmPassword
                ? Icons.lock_outline
                : label == 'Email Address'
                    ? Icons.email_outlined
                    : Icons.person_outline,
          ),
          suffixIcon: isPassword || isConfirmPassword
              ? IconButton(
                  onPressed: () {
                    setState(() {
                      if (isPassword) {
                        hidePassword = !hidePassword;
                      } else {
                        hideConfirmPassword =
                            !hideConfirmPassword;
                      }
                    });
                  },
                  icon: Icon(
                    hide
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }

          if (label == 'Email Address') {
            final emailRegex =
                RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

            if (!emailRegex.hasMatch(value.trim())) {
              return 'Please enter a valid email address';
            }
          }

          if (isPassword && value.length < 8) {
            return 'Password must be at least 8 characters';
          }

          if (isConfirmPassword &&
              value != passwordController.text) {
            return 'Passwords do not match';
          }

          return null;
        },
      ),
    );
  }

  Future<void> register() async {
    if (isRegistering) return;

    if (!_formKey.currentState!.validate()) return;

    // Sponsor registration is not connected yet.
    if (accountType == 'Sponsor') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sponsor registration is not connected yet.',
          ),
        ),
      );
      return;
    }

    setState(() {
      isRegistering = true;
    });

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register/student'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'student_name': nameController.text.trim(),
          'student_number': studentIdController.text.trim(),
          'university': universityController.text.trim(),
          'email': emailController.text.trim(),
          'password': passwordController.text,
        }),
      );

      final responseData = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              responseData['message'] ??
                  'Student registered successfully!',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              responseData['detail'] ??
                  'Registration failed.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to connect to backend: $e',
          ),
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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: Colors.white,
        foregroundColor: navy,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Join COMPASS',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Create an account to get started.',
                      style: TextStyle(color: grey),
                    ),
                    const SizedBox(height: 28),

                    const Text(
                      'Account Type',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment<String>(
                            value: 'Student',
                            label: Text('Student'),
                            icon: Icon(Icons.school_outlined),
                          ),
                          ButtonSegment<String>(
                            value: 'Sponsor',
                            label: Text('Sponsor'),
                            icon: Icon(Icons.business_outlined),
                          ),
                        ],
                        selected: {accountType},
                        onSelectionChanged: (selection) {
                          setState(() {
                            accountType = selection.first;
                          });
                        },
                        style: ButtonStyle(
                          foregroundColor:
                              WidgetStateProperty.resolveWith<Color>(
                            (states) {
                              return states.contains(
                                WidgetState.selected,
                              )
                                  ? Colors.white
                                  : primaryBlue;
                            },
                          ),
                          backgroundColor:
                              WidgetStateProperty.resolveWith<Color>(
                            (states) {
                              return states.contains(
                                WidgetState.selected,
                              )
                                  ? primaryBlue
                                  : Colors.white;
                            },
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    buildTextField(
                      accountType == 'Student'
                          ? 'Full Name'
                          : 'Company Name',
                      accountType == 'Student'
                          ? 'Enter your full name'
                          : 'Enter your company name',
                      nameController,
                    ),

                    if (accountType == 'Student') ...[
                      buildTextField(
                        'Student ID',
                        'Enter your student ID',
                        studentIdController,
                      ),
                      buildTextField(
                        'University',
                        'Enter your university',
                        universityController,
                      ),
                    ] else ...[
                      buildTextField(
                        'Contact Number',
                        'Enter your contact number',
                        contactController,
                        keyboardType: TextInputType.phone,
                      ),
                    ],

                    buildTextField(
                      'Email Address',
                      'Enter your email address',
                      emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    buildTextField(
                      'Password',
                      'Create a password',
                      passwordController,
                      isPassword: true,
                    ),

                    buildTextField(
                      'Confirm Password',
                      'Re-enter your password',
                      confirmPasswordController,
                      isConfirmPassword: true,
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            isRegistering ? null : register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12),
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
                            : const Text(
                                'Create Account',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Already have an account? ',
                          style: TextStyle(color: grey),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const SignInPage(),
                              ),
                            );
                          },
                          child: const Text(
                            'Sign In',
                            style: TextStyle(
                              color: primaryBlue,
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
    );
  }
}