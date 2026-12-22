import 'package:material_ui/material_ui.dart';
import 'sign_in_page.dart';
import 'register_page.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  static const Color primary = Color(0xFF4355B9);
  static const Color secondary = Color(0xFF0DAB9B);
  static const Color background = Color(0xFFF7F8FA);
  static const Color navy = Color(0xFF172448);

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _faqKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final targetContext = key.currentContext;

    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
        alignment: 0,
      );
    }
  }

  void _openSignIn() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SignInPage(),
      ),
    );
  }

  void _openRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RegisterPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LandingPage.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildNavigation(),
            _buildHero(),
            _buildIntroduction(),
            _buildFeatures(),
            _buildFeatured(),
            _buildFAQ(),
            _buildCTA(),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  // NAVIGATION BAR
  Widget _buildNavigation() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 30,
        vertical: 20,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isSmall = constraints.maxWidth < 650;

          final navigationButtons = Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              TextButton(
                onPressed: () => _scrollTo(_heroKey),
                child: const Text('Home'),
              ),
              TextButton(
                onPressed: () => _scrollTo(_aboutKey),
                child: const Text('About'),
              ),
              TextButton(
                onPressed: () => _scrollTo(_faqKey),
                child: const Text('FAQ'),
              ),
              OutlinedButton(
                onPressed: _openSignIn,
                child: const Text('Sign In'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: LandingPage.primary,
                ),
                onPressed: _openRegister,
                child: const Text('Register'),
              ),
            ],
          );

          if (isSmall) {
            return Column(
              children: [
                _buildLogo(),
                const SizedBox(height: 15),
                navigationButtons,
              ],
            );
          }

          return Row(
            children: [
              _buildLogo(),
              const Spacer(),
              navigationButtons,
            ],
          );
        },
      ),
    );
  }

  Widget _buildLogo() {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.explore,
          color: LandingPage.primary,
          size: 32,
        ),
        SizedBox(width: 10),
        Text(
          'COMPASS',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: LandingPage.navy,
          ),
        ),
      ],
    );
  }

  // HERO SECTION
  Widget _buildHero() {
    return Container(
      key: _heroKey,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1200),
        curve: Curves.easeOut,
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 25 * (1 - value)),
              child: child,
            ),
          );
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 30,
            vertical: 90,
          ),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFE9EDFF),
                Color(0xFFF0FAF8),
              ],
            ),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.explore_outlined,
                size: 65,
                color: LandingPage.primary,
              ),
              const SizedBox(height: 20),
              const Text(
                'Welcome to COMPASS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: LandingPage.navy,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Find Your Path to the Right Scholarship.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  color: LandingPage.primary,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Discover opportunities and take the next step '
                'towards your educational goals.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF657087),
                ),
              ),
              const SizedBox(height: 30),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: LandingPage.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 18,
                  ),
                ),
                onPressed: _openRegister,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Get Started'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // INTRODUCTION
  Widget _buildIntroduction() {
    return Container(
      key: _aboutKey,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 35,
        vertical: 65,
      ),
      child: Column(
        children: [
          const Text(
            'Your Future Starts With an Opportunity',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.w800,
              color: LandingPage.navy,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'COMPASS brings scholarship opportunities together '
            'in one platform, helping students discover, match '
            'and manage their scholarship applications more easily.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Color(0xFF657087),
            ),
          ),
        ],
      ),
    );
  }

  // FEATURES WITH HOVER ANIMATIONS
  Widget _buildFeatures() {
    final features = [
      (
        Icons.search,
        'Discover Opportunities',
        'Explore scholarship opportunities from different sponsors.'
      ),
      (
        Icons.auto_awesome,
        'Find Your Match',
        'Discover scholarships that match your academic and personal profile.'
      ),
      (
        Icons.assignment_outlined,
        'Manage Applications',
        'Keep track of your scholarship applications in one place.'
      ),
    ];

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 35,
        vertical: 65,
      ),
      child: Column(
        children: [
          const Text(
            'A Simpler Way to Find Scholarships',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.w800,
              color: LandingPage.navy,
            ),
          ),
          const SizedBox(height: 35),
          Wrap(
            spacing: 20,
            runSpacing: 20,
            alignment: WrapAlignment.center,
            children: features.map((feature) {
              return _FeatureCard(
                icon: feature.$1,
                title: feature.$2,
                description: feature.$3,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // FEATURED SCHOLARSHIPS
  Widget _buildFeatured() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 40,
        vertical: 65,
      ),
      child: Column(
        children: [
          const Text(
            'Featured Scholarships',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.w800,
              color: LandingPage.navy,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Explore opportunities that could support your future.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF657087),
            ),
          ),
          const SizedBox(height: 25),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFE5E7EB),
              ),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.school_outlined,
                  size: 45,
                  color: LandingPage.primary,
                ),
                SizedBox(height: 12),
                Text(
                  'Scholarship opportunities will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF657087),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // FAQ
  Widget _buildFAQ() {
    final questions = [
      (
        'What is COMPASS?',
        'COMPASS is a scholarship platform that helps students '
            'discover opportunities and find suitable scholarships.'
      ),
      (
        'Who can register?',
        'Students and scholarship sponsors can create accounts '
            'using their respective registration options.'
      ),
      (
        'How does scholarship matching work?',
        'COMPASS compares student profiles with scholarship '
            'criteria to identify suitable opportunities.'
      ),
    ];

    return Container(
      key: _faqKey,
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 40,
        vertical: 55,
      ),
      child: Column(
        children: [
          const Text(
            'Frequently Asked Questions',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: LandingPage.navy,
            ),
          ),
          const SizedBox(height: 25),
          ...questions.map((question) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFFE5E7EB),
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ExpansionTile(
                title: Text(
                  question.$1,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: LandingPage.navy,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  18,
                ),
                children: [
                  Text(
                    question.$2,
                    style: const TextStyle(
                      height: 1.5,
                      color: Color(0xFF657087),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // FINAL CALL TO ACTION
  Widget _buildCTA() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 30,
        vertical: 60,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            LandingPage.primary,
            Color(0xFF6475D4),
          ],
        ),
      ),
      child: Column(
        children: [
          const Text(
            'Ready to Explore Your Opportunities?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Take the first step towards your educational future.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 25),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: LandingPage.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 17,
              ),
            ),
            onPressed: _openRegister,
            child: const Text('Register'),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
            ),
            onPressed: () =>
                Navigator.pushNamed(context, '/sponsor/signin'),
            icon: const Icon(Icons.business_outlined, size: 18),
            label: const Text('Sponsor Portal'),
          ),
        ],
      ),
    );
  }

  // FOOTER
  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      color: LandingPage.navy,
      padding: const EdgeInsets.all(35),
      child: const Column(
        children: [
          Text(
            'COMPASS',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 15),
          Text(
            'About Us  |  Contact  |  Help & Support',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
          SizedBox(height: 20),
          Text(
            '© 2026 COMPASS. All rights reserved.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white54,
            ),
          ),
        ],
      ),
    );
  }
}

// REUSABLE FEATURE CARD WITH HOVER EFFECT
class _FeatureCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        width: 280,
        padding: const EdgeInsets.all(25),
        transform: Matrix4.translationValues(
          0,
          isHovered ? -8 : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHovered
                ? LandingPage.secondary
                : const Color(0xFFE5E7EB),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isHovered ? 0.12 : 0.03,
              ),
              blurRadius: isHovered ? 18 : 5,
              offset: Offset(0, isHovered ? 8 : 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              widget.icon,
              size: 42,
              color: LandingPage.secondary,
            ),
            const SizedBox(height: 18),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: LandingPage.navy,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                height: 1.5,
                color: Color(0xFF657087),
              ),
            ),
          ],
        ),
      ),
    );
  }
}