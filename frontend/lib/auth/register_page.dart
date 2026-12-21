import 'package:material_ui/material_ui.dart';
import 'sign_in_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  String accountType = 'Student';

  bool hidePassword = true;
  bool hideConfirmPassword = true;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final studentIdController = TextEditingController();
  final universityController = TextEditingController();
  final contactController = TextEditingController();

  final Color primaryBlue = const Color(0xFF4355B9);
  final Color navy = const Color(0xFF172448);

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
            prefixIcon: Icon(icon, color: primaryBlue),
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
                color: primaryBlue,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void register() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match. Please try again.'),
        ),
      );
      return;
    }

    if (passwordController.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must contain at least 8 characters.'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Registration form completed! Backend connection will be added later.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FA),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: navy),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Create Account',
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
                        Icons.person_add_alt_1,
                        size: 48,
                        color: primaryBlue,
                      ),
                      const SizedBox(height: 16),

                      Text(
                        'Join COMPASS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Create an account to get started.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),

                      const SizedBox(height: 28),

                      Text(
                        'I want to register as a:',
                        style: TextStyle(
                          color: navy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 10),

                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'Student',
                            label: Text('Student'),
                            icon: Icon(Icons.school_outlined),
                          ),
                          ButtonSegment(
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
                      ),

                      const SizedBox(height: 24),

                      buildTextField(
                        label: accountType == 'Student'
                            ? 'Full Name'
                            : 'Company Name',
                        controller: nameController,
                        icon: accountType == 'Student'
                            ? Icons.person_outline
                            : Icons.business_outlined,
                      ),

                      const SizedBox(height: 18),

                      if (accountType == 'Student') ...[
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
                            hideConfirmPassword =
                                !hideConfirmPassword;
                          });
                        },
                      ),

                      const SizedBox(height: 28),

                      SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: register,
                          style: FilledButton.styleFrom(
                            backgroundColor: primaryBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Create Account',
                            style: TextStyle(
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
                          const Text(
                            'Already have an account? ',
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const SignInPage(),
                                ),
                              );
                            },
                            child: Text(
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
      ),
    );
  }
}
