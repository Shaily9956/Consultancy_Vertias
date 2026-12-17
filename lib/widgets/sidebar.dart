import 'package:material_ui/material_ui.dart';
import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:my_app/core/routes.dart';
import 'package:my_app/core/session_manager.dart';
import 'package:my_app/features/Profile/profile.dart';
import 'package:my_app/features/certificate_upload/certificate_upload.dart';
import 'package:my_app/features/course_testimonial/course_testimonial.dart';
import 'package:my_app/features/dashboard/dashboard_page.dart';
import 'package:my_app/features/myCourse/myCouse.dart';
import 'package:my_app/services/auth_service.dart';

class Sidebar extends StatefulWidget {
  final int selectedIndex;
  final Function(int, String) onItemSelected;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  bool _isLoggingOut = false;

  final List<Map<String, dynamic>> _menuItems = const [
    {"icon": BootstrapIcons.speedometer, "title": "Dashboard"},
    {"icon": BootstrapIcons.diagram_3_fill, "title": "My Course"},
    {"icon": BootstrapIcons.chat_right_heart, "title": "Course Testimonials"},
    {
      "icon": BootstrapIcons.file_earmark_arrow_up,
      "title": "Certificate Upload",
    },
    {"icon": BootstrapIcons.gear_fill, "title": "Settings"},
    {"icon": BootstrapIcons.box_arrow_right, "title": "Logout"},
  ];

  Future<void> _handleLogout(
    NavigatorState navigator,
    ScaffoldMessengerState messenger,
  ) async {
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    try {
      final warning = await AuthService.logout();
      await SessionManager.logout();

      if (!navigator.mounted) return;
      navigator.pushNamedAndRemoveUntil(Routes.login, (route) => false);

      if (warning != null && messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(warning)));
      }
    } finally {
      _isLoggingOut = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color.fromARGB(255, 241, 242, 243),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 243, 244, 245),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.network(
                  "https://digiexmedia.com/public/logo.png",
                  width: 300,
                  height: 100,
                ),
              ],
            ),
          ),
          ..._menuItems.asMap().entries.map((entry) {
            final int index = entry.key;
            final Map<String, dynamic> item = entry.value;
            final bool selected = widget.selectedIndex == index;
            final String title = item["title"].toString();
            final IconData iconData = item["icon"] as IconData;

            return ListTile(
              leading: Icon(
                iconData,
                color: selected
                    ? Colors.white
                    : const Color.fromARGB(255, 21, 20, 20),
              ),
              title: Text(
                title,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : const Color.fromARGB(255, 8, 8, 8),
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              tileColor: selected ? Colors.green : Colors.transparent,
              onTap: () async {
                widget.onItemSelected(index, title);

                if (title == "Logout") {
                  final navigator = Navigator.of(context, rootNavigator: true);
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(context);
                  await _handleLogout(navigator, messenger);
                  return;
                }

                Navigator.pop(context);

                if (title == "Dashboard") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DashboardPage(),
                    ),
                  );
                } else if (title == "My Course") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MyCoursePage(),
                    ),
                  );
                } else if (title == "Course Testimonials") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CourseTestimonialsPage(),
                    ),
                  );
                } else if (title == "Certificate Upload") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CertificationUploadPage(),
                    ),
                  );
                } else if (title == "Settings") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfilePage(),
                    ),
                  );
                }
              },
            );
          }),
        ],
      ),
    );
  }
}