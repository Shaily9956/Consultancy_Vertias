import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/services/team_service.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:my_app/features/home/home_page.dart';

class TeamDetailsPage extends StatefulWidget {
  final String slug;
  const TeamDetailsPage({super.key, required this.slug});

  @override
  State<TeamDetailsPage> createState() => _TeamDetailsPageState();
}

class _TeamDetailsPageState extends State<TeamDetailsPage> {
  bool loading = true;
  Map<String, dynamic> teamData = {};

  @override
  void initState() {
    super.initState();
    fetchTeamDetails();
  }

  Future<void> fetchTeamDetails() async {
    try {
      final response = await TeamService.getDetails(widget.slug);
      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          teamData = data["data"] ?? {};
          loading = false;
        });
      } else {
        setState(() => loading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.red)),
      );
    }

    String image = teamData["image"] ?? "";
    String name = teamData["name"] ?? "N/A";
    String designation = teamData["designation"] ?? "N/A";
    String bioHtml = teamData["bio"] ?? "";
    String email = teamData["email"] ?? "-";

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Back Button
              Padding(
                padding: const EdgeInsets.all(10),
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.arrow_back, size: 28),
                ),
              ),

              Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    "Team Details",
                    style: TextStyle(
                      fontSize: 60,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.withValues(alpha: 0.15),
                    ),
                  ),
                  const Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "Team ",
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        TextSpan(
                          text: "Details",
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              /// Team Image
              ClipRRect(
                borderRadius: BorderRadius.circular(0),
                child: Image.network(
                  image,
                  width: double.infinity,
                  height: 360,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) =>
                      const Icon(Icons.broken_image, size: 100),
                ),
              ),

              /// Details Section
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Name
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),

                    /// Designation
                    Text(
                      designation,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 15),

                    /// Bio
                    Html(
                      data: bioHtml,
                      style: {
                        "body": Style(
                          fontSize: FontSize(14),
                          lineHeight: const LineHeight(1.5),
                        ),
                      },
                    ),
                    const SizedBox(height: 20),

                    /// Email Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "E-mail: ",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Flexible(
                          child: SelectableText(
                            email,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    const WhyCertifySection(),

                    const SizedBox(height: 30),

                    const FAQSection(),

                    const SizedBox(height: 40),

                    const SizedBox(height: 20),

                    const FreeConsultationSection(),

                    const SizedBox(height: 40),

                    const TestimonialsSection(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
