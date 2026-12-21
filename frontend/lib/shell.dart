import 'package:flutter/material.dart';
import 'application_page.dart';
import 'student_profile_page.dart';

class PlaceholderPage extends StatelessWidget {
  final String name;
  const PlaceholderPage(this.name, {super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Text('$name - coming next',
            style: const TextStyle(color: Color(0xFF7D8799))),
      );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int tab = 2; // Keep Applications as the initial tab.

  final pages = const [
    PlaceholderPage('Home'),
    PlaceholderPage('Explore'),
    MyApplicationsPage(),
    StudentProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.explore_outlined, color: Color(0xFF172448), size: 30),
            SizedBox(width: 10),
            Text(
              'COMPASS',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        onTap: (i) => setState(() => tab = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF4355B9),
        unselectedItemColor: const Color(0xFF7D8799),
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Explore'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined), label: 'Applications'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
