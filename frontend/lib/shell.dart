import 'package:flutter/material.dart';
import 'application_page.dart';
import 'explore_page.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'sponsor_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int tab = 0;
  int refresh = 0;

  // Temporary account role for frontend testing.
  // Later, this will come from the registered account.
  final bool sponsor = false;

  void go(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(key: ValueKey('home$refresh'), onGo: go),
      ExplorePage(key: ValueKey('explore$refresh')),
      const MyApplicationsPage(),
      ProfilePage(onSaved: () => setState(() => refresh++)),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.explore_outlined,
              color: Color(0xFF172448),
              size: 30,
            ),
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
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              avatar: Icon(
                sponsor
                    ? Icons.business_center_outlined
                    : Icons.school_outlined,
                size: 16,
              ),
              label: Text(sponsor ? 'Sponsor' : 'Student'),
              backgroundColor: const Color(0xFFEEF0F8),
              side: BorderSide.none,
            ),
          ),
        ],
      ),
      body: sponsor
          ? const SponsorPage()
          : IndexedStack(
              index: tab,
              children: pages,
            ),
      bottomNavigationBar: sponsor
          ? Container(
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE5E7EB)),
                ),
              ),
              child: const Text(
                'Sponsor dashboard',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4355B9),
                ),
              ),
            )
          : BottomNavigationBar(
              currentIndex: tab,
              onTap: go,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: const Color(0xFF4355B9),
              unselectedItemColor: const Color(0xFF7D8799),
              selectedFontSize: 11,
              unselectedFontSize: 11,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.search),
                  label: 'Explore',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.assignment_outlined),
                  label: 'Applications',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  label: 'Profile',
                ),
              ],
            ),
    );
  }
}