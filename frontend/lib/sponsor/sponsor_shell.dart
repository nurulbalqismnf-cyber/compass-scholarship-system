import 'package:material_ui/material_ui.dart';
import '../core/api_config.dart';
import 'sponsor_page.dart';
import 'sponsor_profile_page.dart';

class SponsorShell extends StatefulWidget {
  const SponsorShell({super.key});

  @override
  State<SponsorShell> createState() => _SponsorShellState();
}

class _SponsorShellState extends State<SponsorShell> {
  int _index = 0;

  static const _pages = [
    SponsorPage(),
    SponsorProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          'assets/images/compass_logo.png',
          height: 36,
          fit: BoxFit.contain,
        ),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await clearSession();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
            },
          ),
        ],
      ),
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF0DAB9B),
        unselectedItemColor: const Color(0xFF7D8799),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Overview',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.business_outlined),
            activeIcon: Icon(Icons.business),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}