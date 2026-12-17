import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/Footer/Footer.dart';
import 'package:my_app/Topbar/Topbar.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:my_app/services/certification_service.dart';
import 'package:my_app/features/certificationDetails/certificationDetails.dart';
import 'package:my_app/features/team_member_detail/team_member_detail.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isLoading = true;
  List<dynamic> courses = [];

  @override
  void initState() {
    super.initState();
    fetchCertifications();
  }

  Future<void> fetchCertifications() async {
    try {
      final response = await CertificationService.getCertifications();
      if (!mounted) return;

      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);
        setState(() {
          courses = jsonData["certifications"];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        if (kDebugMode) {
          debugPrint("API Error: ${response.statusCode}");
        }
      }
    } catch (err) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      if (kDebugMode) {
        debugPrint("Error: $err");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 248, 246, 246),
      body: Stack(
        children: [
          if (!_isLoading) ...[
            Column(
              children: [
                const PreferredSize(
                  preferredSize: Size.fromHeight(80),
                  child: TopBar(),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        ...courses.map((course) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(12),
                                  ),
                                  child: Image.network(
                                    course["image"] ?? "",
                                    height:
                                        MediaQuery.of(context).size.height *
                                        0.35,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),

                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Text(
                                    course["title"] ?? "",
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: Center(
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                CertificationDetails(
                                                  slug: course['slug'],
                                                ),
                                          ),
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.arrow_forward,
                                        size: 16,
                                      ),
                                      label: const Text("View Details"),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        foregroundColor: Colors.white,
                                        minimumSize: Size(
                                          MediaQuery.of(context).size.width *
                                              0.9,
                                          48,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 30),
                        const WhyCertifySection(),
                        const SizedBox(height: 30),
                        const FAQSection(),
                        const SizedBox(height: 30),
                        const ProfessionalTeamSection(),
                        const SizedBox(height: 30),
                        const FreeConsultationSection(),
                        const SizedBox(height: 30),
                        const TestimonialsSection(),
                      ],
                    ),
                  ),
                ),

                const Footer(),
              ],
            ),
          ],

          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: Colors.red)),
        ],
      ),
    );
  }
}

// ==================== Why Certify Section ====================
class WhyCertifySection extends StatefulWidget {
  const WhyCertifySection({super.key});

  @override
  State<WhyCertifySection> createState() => _WhyCertifySectionState();
}

class _WhyCertifySectionState extends State<WhyCertifySection> {
  String heading = "";
  String description = "";
  String imageUrl = "";

  @override
  void initState() {
    super.initState();
    fetchWhyCertifyData();
  }

  Future<void> fetchWhyCertifyData() async {
    try {
      final response = await CertificationService.getCertifications();
      if (!mounted) return;

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        setState(() {
          heading = data["why_certify"]["why_certify_heading"] ?? "";
          description = data["why_certify"]["why_certify_description"] ?? "";
          imageUrl = data["why_certify"]["why_certify_bg_image"] ?? "";
        });
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("API Error: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 600;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 232, 164, 183),
            borderRadius: BorderRadius.circular(12),
          ),
          child: isMobile
              ? Column(
                  children: [
                    _textContent(),
                    const SizedBox(height: 20),
                    _imageContent(),
                  ],
                )
              : Row(
                  children: [
                    Expanded(flex: 2, child: _textContent()),
                    const SizedBox(width: 20),
                    Expanded(flex: 1, child: _imageContent()),
                  ],
                ),
        );
      },
    );
  }

  Widget _textContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading.isNotEmpty ? heading : "Why Certify?",
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 10),
        Html(
          data: description.isNotEmpty ? description : "<p>Loading...</p>",
          style: {
            "*": Style(
              fontSize: FontSize(14),
              color: Colors.black87,
              lineHeight: LineHeight(1.5),
            ),
          },
        ),
      ],
    );
  }

  Widget _imageContent() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: imageUrl.isEmpty
          ? const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          : Image.network(imageUrl, fit: BoxFit.cover),
    );
  }
}

// ==================== FAQ Section ====================
class FAQSection extends StatefulWidget {
  const FAQSection({super.key});

  @override
  State<FAQSection> createState() => _FAQSectionState();
}

class _FAQSectionState extends State<FAQSection> {
  late Future<Map<String, dynamic>> faqData;

  @override
  void initState() {
    super.initState();
    faqData = fetchFAQData();
  }

  // -------------------------------------------------------------------
  // API CALL
  // -------------------------------------------------------------------
  Future<Map<String, dynamic>> fetchFAQData() async {
    final response = await CertificationService.getCertifications();

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load FAQ data");
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: faqData,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.red),
          );
        }

        if (snapshot.hasError) {
          return Text("Error: ${snapshot.error}");
        }

        final data = snapshot.data!;
        final faqs = data["faqs"];
        final heading = data["faq_heading"] ?? "FAQ";
        final subheading =
            data["faq_subheading"] ?? "Frequently Asked Questions";
        final imageUrl = data["faq_image"];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              heading,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              subheading,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 16),

            // ---------------------------------------------------------
            // Display FAQ LIST (DYNAMIC)
            // ---------------------------------------------------------
            ...faqs.map<Widget>((faq) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color.fromARGB(255, 240, 27, 27),
                ),
                child: ExpansionTile(
                  iconColor: Colors.white,
                  collapsedIconColor: Colors.white,
                  title: Text(
                    faq["questions"] ?? "",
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
                        child: Text(
                          faq["answers"]?.replaceAll("•", "• ") ?? "",
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: Color.fromARGB(255, 19, 19, 19),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 20),

            // ---------------------------------------------------------
            // DYNAMIC FAQ IMAGE
            // ---------------------------------------------------------
            if (imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(imageUrl, fit: BoxFit.cover),
              ),
          ],
        );
      },
    );
  }
}

// ==================== Professional Team Section ====================

class ProfessionalTeamSection extends StatefulWidget {
  const ProfessionalTeamSection({super.key});

  @override
  State<ProfessionalTeamSection> createState() =>
      _ProfessionalTeamSectionState();
}

class _ProfessionalTeamSectionState extends State<ProfessionalTeamSection> {
  List<dynamic> teamMembers = [];
  String teamHeading = "";
  String teamSubheading = "";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchTeamData();
  }

  Future<void> fetchTeamData() async {
    try {
      final response = await CertificationService.getCertifications();
      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          teamMembers = data["teams"] ?? [];
          teamHeading = data["team_heading"] ?? "Our Members";
          teamSubheading = data["team_subheading"] ?? "Professional Team";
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
      return const Center(child: CircularProgressIndicator(color: Colors.red));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          teamHeading,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        Text(
          teamSubheading,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),

        ...teamMembers.map((member) {
          String name = member["name"] ?? "";
          String image = member["image"] ?? "";
          String designation = member["designation"] ?? "";
          String slug = member["slug"] ?? "";

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade900,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    image,
                    height: 300,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 12),

                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (designation.isNotEmpty)
                  Text(
                    designation,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade200),
                  ),
                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TeamDetailsPage(slug: slug),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  child: const Text("View Details"),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

// ==================== Free Consultation Section (Updated Buttons) ====================
class FreeConsultationSection extends StatefulWidget {
  const FreeConsultationSection({super.key});

  @override
  State<FreeConsultationSection> createState() =>
      _FreeConsultationSectionState();
}

class _FreeConsultationSectionState extends State<FreeConsultationSection> {
  bool loading = true;
  Map<String, dynamic> apiData = {};

  Future<void> fetchTopData() async {
    try {
      final response = await CertificationService.getCertifications();
      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          apiData = jsonDecode(response.body);
          loading = false;
        });
      } else {
        setState(() => loading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
      }
      if (kDebugMode) {
        debugPrint("API Error: $e");
      }
    }
  }

  @override
  void initState() {
    super.initState();
    fetchTopData();
  }

  Future<void> _launchPhone(String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  Future<void> _launchEmail(String email) async {
    final Uri emailUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return loading
        ? const Center(child: CircularProgressIndicator())
        : Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black, // 🔥 BACKGROUND BLACK
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  apiData["experience_heading"] ??
                      "Book Your Free Consultation",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white, // 🔥 WHITE TEXT
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  apiData["experience_subheading"] ??
                      "Boost your professional credibility...",
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // CALL & EMAIL BUTTONS
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _launchPhone(apiData["mobile_no"] ?? ''),
                      icon: const Icon(Icons.call, size: 16),
                      label: const Text("Call Us"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade800,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        textStyle: const TextStyle(fontSize: 12),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _launchEmail(apiData["email"] ?? ''),
                      icon: const Icon(Icons.email, size: 16),
                      label: const Text("Email Us"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade900,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        textStyle: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                const ConsultationForm(), // 🔥 FORM WITH API2
              ],
            ),
          );
  }
}

class ConsultationForm extends StatefulWidget {
  const ConsultationForm({super.key});

  @override
  State<ConsultationForm> createState() => _ConsultationFormState();
}

class _ConsultationFormState extends State<ConsultationForm> {
  final _formKey = GlobalKey<FormState>();
  bool submitting = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  InputDecoration _inputDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Colors.white70),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white),
      ),
      errorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red),
      ),
    );
  }

  Future<void> submitForm() async {
    setState(() => submitting = true);

    try {
      final response = await CertificationService.submitConsultation(
        name: _nameController.text,
        email: _emailController.text,
        mobile: _mobileController.text,
        subject: _subjectController.text,
        message: _messageController.text,
      );
      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Consultation request submitted")),
        );

        _nameController.clear();
        _emailController.clear();
        _mobileController.clear();
        _subjectController.clear();
        _messageController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error! Try again. (${response.statusCode})")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to submit consultation request: $e")),
      );
    } finally {
      if (mounted) {
        setState(() => submitting = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _nameController,
            style: const TextStyle(color: Colors.white),
            decoration: _inputDecoration("Your Name"),
            validator: (value) => value!.isEmpty ? "Enter your name" : null,
          ),
          const SizedBox(height: 8),

          TextFormField(
            controller: _emailController,
            style: const TextStyle(color: Colors.white),
            decoration: _inputDecoration("Your Email"),
            validator: (value) => value!.isEmpty ? "Enter your email" : null,
          ),
          const SizedBox(height: 8),

          TextFormField(
            controller: _mobileController,
            style: const TextStyle(color: Colors.white),
            decoration: _inputDecoration("Your Mobile No"),
            keyboardType: TextInputType.number,
            validator: (value) => value!.isEmpty ? "Enter your mobile" : null,
          ),
          const SizedBox(height: 8),

          TextFormField(
            controller: _subjectController,
            style: const TextStyle(color: Colors.white),
            decoration: _inputDecoration("Subject"),
            validator: (value) => value!.isEmpty ? "Enter subject" : null,
          ),
          const SizedBox(height: 8),

          TextFormField(
            controller: _messageController,
            style: const TextStyle(color: Colors.white),
            decoration: _inputDecoration("Your Message"),
            maxLines: 3,
            validator: (value) => value!.isEmpty ? "Enter message" : null,
          ),
          const SizedBox(height: 12),

          // SUBMIT BUTTON
          ElevatedButton(
            onPressed: submitting
                ? null
                : () {
                    if (_formKey.currentState!.validate()) {
                      submitForm();
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            ),
            child: submitting
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text("Free Consultant"),
          ),
        ],
      ),
    );
  }
}

// ==================== Testimonials Section ====================
class TestimonialsSection extends StatefulWidget {
  const TestimonialsSection({super.key});

  @override
  State<TestimonialsSection> createState() => _TestimonialsSectionState();
}

class _TestimonialsSectionState extends State<TestimonialsSection> {
  String testimonialHeading = "";
  String testimonialSubheading = "";
  List<dynamic> testimonials = [];

  final PageController _controller = PageController(viewportFraction: 0.88);
  int _currentPage = 0;
  bool loading = true;
  bool error = false;

  @override
  void initState() {
    super.initState();
    fetchTestimonials();
  }

  Future<void> fetchTestimonials() async {
    try {
      final response = await CertificationService.getCertifications();
      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          testimonialHeading = data["testimonial_heading"] ?? "Testimonials";
          testimonialSubheading = data["testimonial_subheading"] ?? "";
          testimonials = data["testimonials"] ?? [];
          loading = false;
        });
      } else {
        setState(() {
          loading = false;
          error = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          error = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildIndicator(int itemCount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(itemCount, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: _currentPage == index ? 14 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: _currentPage == index
                ? Colors.red.shade900
                : Colors.grey.shade400,
            borderRadius: BorderRadius.circular(6),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error) {
      return const Center(
        child: Text(
          "Failed to load testimonials",
          style: TextStyle(color: Colors.red),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Heading Section
        Row(
          children: [
            Container(
              height: 24,
              width: 6,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.red.shade900,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Text(
              testimonialHeading,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red,
                fontSize: 16,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        Text(
          testimonialSubheading,
          style: const TextStyle(
            fontSize: 22,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Testimonials Slider
        SizedBox(
          height: 330,
          child: PageView.builder(
            controller: _controller,
            itemCount: testimonials.length,
            onPageChanged: (i) {
              setState(() {
                _currentPage = i;
              });
            },
            itemBuilder: (context, index) {
              final t = testimonials[index];

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: Colors.red.shade900, width: 1.5),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.network(
                            t["image"] ?? "",
                            width: 54,
                            height: 54,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t["name"] ?? "",
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                              Text(
                                t["position"] ?? "",
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.format_quote,
                          color: Colors.red.shade900,
                          size: 30,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Scrollable text
                    Expanded(
                      child: SingleChildScrollView(
                        child: Text(
                          t["description"] ?? "",
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 14),
        _buildIndicator(testimonials.length),
      ],
    );
  }
}
