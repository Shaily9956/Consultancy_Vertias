import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_html/flutter_html.dart';

import 'package:my_app/Topbar/Topbar.dart';
import 'package:my_app/Footer/Footer.dart';
import 'package:my_app/services/certification_service.dart';
import 'package:my_app/features/home/home_page.dart';

class CertificationDetails extends StatefulWidget {
  final String slug;

  const CertificationDetails({super.key, required this.slug});

  @override
  State<CertificationDetails> createState() => _CertificationDetailsState();
}

class _CertificationDetailsState extends State<CertificationDetails> {
  bool _loading = true;
  Map<String, dynamic>? certification;

  @override
  void initState() {
    super.initState();
    fetchDetails();
  }

  Future<void> fetchDetails() async {
    try {
      final response = await CertificationService.getDetails(widget.slug);
      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          certification = data['certification'];
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Exception: $e");
      }
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.red))
          : certification == null
          ? const Center(child: Text("No data available"))
          : Column(
              children: [
                const PreferredSize(
                  preferredSize: Size.fromHeight(80),
                  child: TopBar(),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ///
                        /// HEADER IMAGE
                        ///
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            certification!["inr_offline_neft_with_mobile_web_access_fees"] ??
                                "",
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 16),

                        ///
                        /// TITLE
                        ///
                        Text(
                          certification!["title"] ?? "",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),

                        ///
                        /// SHORT DESCRIPTION
                        ///
                        Html(data: certification!["short_description"] ?? ""),
                        const SizedBox(height: 20),

                        ///
                        /// COURSE DETAILS
                        ///
                        const Text(
                          "Course Details",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),

                        Html(data: certification!["description"] ?? ""),
                        const SizedBox(height: 20),

                        ///
                        /// Key Details
                        ///
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Key Details",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),

                              Table(
                                border: TableBorder.all(color: Colors.grey),
                                defaultVerticalAlignment:
                                    TableCellVerticalAlignment.middle,
                                columnWidths: const {
                                  0: FlexColumnWidth(2), // Label column width
                                  1: FlexColumnWidth(3), // Value column width
                                },
                                children: [
                                  buildTableRow(
                                    "Course Price (INR)",
                                    certification!["course_price"]
                                            ?.toString() ??
                                        "—",
                                  ),
                                  buildTableRow(
                                    "Course Price (USD)",
                                    certification!["course_price_usd"]
                                            ?.toString() ??
                                        "—",
                                  ),
                                  buildTableRow(
                                    "Duration",
                                    certification!["course_duration"] ?? "—",
                                  ),
                                  buildTableRow(
                                    "Accreditation Level",
                                    certification!["accreditation_level"] ??
                                        "—",
                                  ),
                                  buildTableRow(
                                    "Delivery Style",
                                    certification!["delivery_style"] ?? "—",
                                  ),
                                  buildTableRow(
                                    "Location",
                                    certification!["course_location"] ?? "—",
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        ///
                        /// ABOUT THE EXAM
                        ///
                        if ((certification!["about_exam"] ?? "")
                            .isNotEmpty) ...[
                          const Text(
                            "About Exam",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Html(data: certification!["about_exam"]),
                          const SizedBox(height: 20),
                        ],

                        ///
                        /// ELIGIBILITY (Accordion)
                        ///
                        if ((certification!["eligibility_criteria"] ?? "")
                            .isNotEmpty) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: const Color.fromARGB(
                                255,
                                240,
                                27,
                                27,
                              ), // Red Background
                            ),
                            child: ExpansionTile(
                              iconColor: Colors.white,
                              collapsedIconColor: Colors.white,
                              title: Text(
                                "Eligibility Criteria",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Container(
                                    padding: const EdgeInsets.all(12.0),
                                    decoration: BoxDecoration(
                                      color: Color(0xFFF5F5F5),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Html(
                                      data:
                                          certification!["eligibility_criteria"],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        ///
                        /// STUDY MATERIALS (Accordion)
                        ///
                        if ((certification!["study_materials"] ?? "")
                            .isNotEmpty) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: const Color.fromARGB(255, 240, 27, 27),
                            ),
                            child: ExpansionTile(
                              iconColor: Colors.white,
                              collapsedIconColor: Colors.white,
                              title: const Text(
                                "Study Materials",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Container(
                                    padding: const EdgeInsets.all(12.0),
                                    decoration: BoxDecoration(
                                      color: Color(0xFFF5F5F5),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Html(
                                      data: certification!["study_materials"],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        ///
                        /// STUDY FORMAT (Accordion)
                        ///
                        if ((certification!["study_format"] ?? "")
                            .isNotEmpty) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: const Color.fromARGB(255, 240, 27, 27),
                            ),
                            child: ExpansionTile(
                              iconColor: Colors.white,
                              collapsedIconColor: Colors.white,
                              title: const Text(
                                "Study Format",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Container(
                                    padding: const EdgeInsets.all(12.0),
                                    decoration: BoxDecoration(
                                      color: Color(0xFFF5F5F5),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Html(
                                      data: certification!["study_format"],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 40),

                        const SizedBox(height: 40),

                        const SizedBox(height: 30),

                        const WhyCertifySection(),

                        const SizedBox(height: 30),

                        const FAQSection(),

                        const SizedBox(height: 40),

                        const ProfessionalTeamSection(),

                        const SizedBox(height: 20),

                        const FreeConsultationSection(),

                        const SizedBox(height: 20),

                        const SizedBox(height: 20),

                        const TestimonialsSection(),
                      ],
                    ),
                  ),
                ),

                Material(
                  elevation: 8,
                  child: SizedBox(
                    width: double.infinity,
                    child: const Footer(),
                  ),
                ),
              ],
            ),
    );
  }

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(flex: 5, child: Text(value)),
        ],
      ),
    );
  }
}

TableRow buildTableRow(String label, String value) {
  return TableRow(
    children: [
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      Padding(padding: const EdgeInsets.all(8.0), child: Text(value)),
    ],
  );
}
