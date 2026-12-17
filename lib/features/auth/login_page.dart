import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/services/auth_service.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/session_manager.dart';
import '../../core/routes.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static final Uri _forgotPasswordUrl = Uri.parse(
    "https://digiexmedia.com/forget-password",
  );

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  bool _rememberMe = false;
  bool isLoading = false;

  Future<void> _openForgotPassword() async {
    try {
      final launched = await launchUrl(
        _forgotPasswordUrl,
        mode: LaunchMode.externalApplication,
      );
      if (!mounted || launched) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open forgot password page.")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Unable to open link: $e")),
      );
    }
  }

  Future<void> _login() async {
    setState(() => isLoading = true);
    try {
      final response = await AuthService.login(
        email: _emailController.text.trim(),
        password: _passController.text.trim(),
      );
      if (!mounted) return;

      var data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["access_token"] != null) {
        await SessionManager.saveUserSession(
          data["access_token"],
          data["user"],
        );
        if (!mounted) return;

        Navigator.pushReplacementNamed(context, Routes.dashboard);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Invalid credentials")));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Login failed: $e")));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 17, 16, 16),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 350,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Image.network(
                  "https://www.consultancyveritas.com/public/logo.png",
                  height: 60,
                ),
                const SizedBox(height: 20),
                const Text(
                  "Sign in to start your session",
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
                const SizedBox(height: 20),

                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: "Email",
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _passController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Password",
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (v) => setState(() => _rememberMe = v!),
                    ),
                    const Text("Remember Me"),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text("Sign In"),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: _openForgotPassword,
                  child: const Text("I forgot my password"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}