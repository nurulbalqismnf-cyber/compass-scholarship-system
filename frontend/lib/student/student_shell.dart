import 'package:material_ui/material_ui.dart';
import '../core/api_config.dart';
import 'application_page.dart';
import 'explore_page.dart';
import 'home_page.dart';
import 'profile_page.dart';

class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int tab = 0;
  int refresh = 0;

  void go(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(key: ValueKey('home$refresh'), onGo: go),
      ExplorePage(key: ValueKey('explore$refresh')),
      const MyApplicationsPage(),
      ProfilePage(
        onSaved: () => setState(() {
          refresh++;
          tab = 1; // jumps straight to Explore matches!
        }),
      ),
    ];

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
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        onTap: go,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF4355B9),
        unselectedItemColor: const Color(0xFF7D8799),
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_outlined), label: 'Applications'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}