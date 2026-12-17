import 'package:material_ui/material_ui.dart';
import 'package:my_app/core/routes.dart';
import 'package:my_app/core/session_manager.dart';
import 'package:my_app/features/Profile/profile.dart';
import 'package:my_app/services/auth_service.dart';

class Header extends StatefulWidget implements PreferredSizeWidget {
  const Header({super.key});

  @override
  State<Header> createState() => _HeaderState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _HeaderState extends State<Header> {
  String userName = "";
  String? profileImage;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    var user = await SessionManager.getUser();
    if (!mounted) return;

    if (user != null) {
      setState(() {
        userName = user["name"] ?? "User";
        final photo = user["candidate_photo"];
        if (photo is String) {
          final uri = Uri.tryParse(photo.trim());
          if (uri != null &&
              (uri.scheme == 'http' || uri.scheme == 'https') &&
              uri.host.isNotEmpty &&
              uri.path.replaceAll(RegExp(r'/+$'), '') !=
                  '/public/uploads/profileimage') {
            profileImage = uri.toString();
          }
        }
      });
    }
  }

  Future<void> _handleLogout() async {
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);

    final warning = await AuthService.logout();

    if (!navigator.mounted) return;
    navigator.pushNamedAndRemoveUntil(Routes.login, (route) => false);

    if (warning != null && messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(warning)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 2,
      backgroundColor: Colors.white,
      iconTheme: const IconThemeData(color: Colors.black),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          PopupMenuButton<String>(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  child: profileImage == null
                      ? const Icon(Icons.person)
                      : ClipOval(
                          child: Image.network(
                            profileImage!,
                            width: 34,
                            height: 34,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.person),
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.black),
              ],
            ),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person),
                    SizedBox(width: 10),
                    Text("Profile"),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 10),
                    Text("Logout"),
                  ],
                ),
              ),
            ],
            onSelected: (value) async {
              if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()),
                );
              } else if (value == 'logout') {
                await _handleLogout();
              }
            },
          ),
        ],
      ),
    );
  }
}