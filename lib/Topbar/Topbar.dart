import 'package:material_ui/material_ui.dart';
import 'package:my_app/core/routes.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  final String logoUrl =
      "https://digiexmedia.com/public/uploads/media/25/03/1741795150logo.png";

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 2,
      iconTheme: const IconThemeData(color: Colors.black),
      title: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Image.network(logoUrl, height: 70),
          ),
          const SizedBox(width: 10),
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: () {
            // Navigate to the login page
            Navigator.pushNamed(context, Routes.login);
          },
          icon: const Icon(Icons.login, color: Colors.white),
          label: const Text("Login", style: TextStyle(color: Colors.white)),
          style: TextButton.styleFrom(
            backgroundColor: Colors.red,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        const SizedBox(width: 10),
      ],
    );
  }
}
