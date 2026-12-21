import 'package:material_ui/material_ui.dart';
import 'sponsor_page.dart';

class SponsorShell extends StatelessWidget {
  const SponsorShell({super.key});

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
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false),
          ),
        ],
      ),
      body: const SponsorPage(),
    );
  }
}