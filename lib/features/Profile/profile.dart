import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:my_app/Footer/Footer.dart';
import 'package:my_app/core/session_manager.dart';
import 'package:my_app/services/profile_service.dart';
import 'package:my_app/widgets/app_alert.dart';
import 'package:my_app/widgets/header.dart';
import 'package:my_app/widgets/sidebar.dart';
import '../dashboard/dashboard_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _selectedIndex = 0;
  bool isLoading = false;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _prefillFromSessionUser();
  }

  Future<void> _prefillFromSessionUser() async {
    try {
      final dynamic rawUser = await SessionManager.getUser();
      if (!mounted || rawUser == null) return;

      Map<String, dynamic>? user;
      if (rawUser is Map<String, dynamic>) {
        user = rawUser;
      } else if (rawUser is Map) {
        user = Map<String, dynamic>.from(rawUser);
      } else if (rawUser is String && rawUser.isNotEmpty) {
        final decoded = jsonDecode(rawUser);
        if (decoded is Map) {
          user = Map<String, dynamic>.from(decoded);
        }
      }

      if (!mounted || user == null) return;
      setState(() {
        nameController.text = (user!['name'] ?? '').toString();
        emailController.text = (user['email'] ?? '').toString();
      });
    } catch (_) {
      // Optional prefill; ignore if unavailable
    }
  }

  /// ----------------------------
  /// UPDATE PROFILE API (no image)
  /// ----------------------------
 /// ----------------------------
  /// UPDATE PROFILE API (no image, AppAlert only - no SnackBar)
  /// ----------------------------
  Future<void> _updateProfile() async {
    final token = await SessionManager.getToken();
    if (!mounted) return;

    if (token == null || token.isEmpty) {
      await AppAlert.show(
        context,
        title: "Session Expired",
        message: "Session expired! Please login again.",
        isError: true,
      );
      return;
    }

    setState(() => isLoading = true);

    String alertTitle = "Error";
    String alertMessage = "Something went wrong. Please try again.";
    bool isError = true;

    try {
      final response = await ProfileService.updateProfile(
        token: token,
        name: nameController.text.trim(),
        password: passwordController.text.trim(),
        confirmPassword: confirmPasswordController.text.trim(),
      );

      final Map<String, dynamic> data = response.data;
      final rawCode = data["response_code"];
      final apiCode =
          rawCode is int ? rawCode : int.tryParse(rawCode?.toString() ?? '');
      final bool isSuccess = response.isSuccess &&
          (data["status"] == true || apiCode == 200 || data["status"] == null);

      final message =
          (data["message"] ?? data["response_message"] ?? "").toString().trim();

      if (isSuccess) {
        passwordController.clear();
        confirmPasswordController.clear();
        alertTitle = "Success!";
        alertMessage =
            message.isNotEmpty ? message : "Profile Updated Successfully";
        isError = false;
      } else {
        alertTitle = "Update Failed";
        alertMessage = message.isNotEmpty
            ? message
            : "Failed to update profile. Try again.";
        isError = true;
      }
    } catch (e) {
      alertTitle = "Error";
      alertMessage = "Error: $e";
      isError = true;
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }

    if (!mounted) return;
    await AppAlert.show(
      context,
      title: alertTitle,
      message: alertMessage,
      isError: isError,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  /// Sidebar Navigation
  void _onSidebarItemSelected(int index, String title) {
    setState(() => _selectedIndex = index);

    if (title == "Settings") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfilePage()),
      );
    } else if (title == "Dashboard") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Header(),
      drawer: Sidebar(
        selectedIndex: _selectedIndex,
        onItemSelected: _onSidebarItemSelected,
      ),
      backgroundColor: Colors.grey.shade100,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Update Profile",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // NAME
                          TextFormField(
                            controller: nameController,
                            decoration: const InputDecoration(
                              labelText: "Name *",
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter your name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // EMAIL (READ ONLY)
                          TextFormField(
                            controller: emailController,
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: "Email *",
                              filled: true,
                              fillColor: Colors.grey.shade200,
                              border: const OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // NEW PASSWORD
                          TextFormField(
                            controller: passwordController,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: "New Password",
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // CONFIRM PASSWORD
                          TextFormField(
                            controller: confirmPasswordController,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: "Confirm Password",
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (passwordController.text.isNotEmpty &&
                                  value != passwordController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 30),

                          // UPDATE BUTTON
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  _updateProfile();
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                "Update Profile",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          TextButton.icon(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const DashboardPage(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.arrow_back),
                            label: const Text("Back to Dashboard"),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Footer(),
              ],
            ),
    );
  }
}