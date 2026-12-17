import 'package:material_ui/material_ui.dart';
import 'package:my_app/features/auth/login_page.dart';
import 'package:my_app/features/dashboard/dashboard_page.dart';
import 'package:my_app/widgets/Splash.dart';
import 'package:my_app/features/home/home_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Professional Flutter App',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(), // Start from SplashScreen first
      routes: {
        '/home': (context) => const HomePage(),
        '/login': (context) => const LoginPage(),
        '/dashboard': (context) => const DashboardPage(),
      },
    );
  }
}
