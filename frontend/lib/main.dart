import 'package:material_ui/material_ui.dart';
import 'core/api_config.dart';
import 'auth/landing_page.dart';
import 'auth/register_page.dart';
import 'auth/sign_in_page.dart';
import 'sponsor/sponsor_shell.dart';
import 'student/student_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadSession();
  runApp(const CompassApp());
}


class CompassApp extends StatelessWidget {
  const CompassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Compass',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4355B9),
          primary: const Color(0xFF4355B9),
          secondary: const Color(0xFF0DAB9B),
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F8FA),
          foregroundColor: Color(0xFF172448),
          elevation: 0,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const LandingPage(),
        '/register': (_) => const RegisterPage(isSponsor: false),
        '/sponsor/register': (_) => const RegisterPage(isSponsor: true),
        '/student': (_) => const StudentShell(),
        '/sponsor': (_) => const SponsorShell(),
        '/signin': (_) => const SignInPage(isSponsor: false),
        '/sponsor/signin': (_) => const SignInPage(isSponsor: true),
      });
    }
}