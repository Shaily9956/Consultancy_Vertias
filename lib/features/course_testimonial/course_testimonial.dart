import 'dart:convert';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/Footer/Footer.dart';
import 'package:my_app/services/testimonial_service.dart';
import 'package:my_app/widgets/app_alert.dart';
import 'package:my_app/widgets/header.dart';
import 'package:my_app/widgets/sidebar.dart';

import '../../core/session_manager.dart';

class CourseTestimonialsPage extends StatefulWidget {
  const CourseTestimonialsPage({super.key});

  @override
  State<CourseTestimonialsPage> createState() => _CourseTestimonialsPageState();
}

class _CourseTestimonialsPageState extends State<CourseTestimonialsPage> {
  int _selectedIndex = 0;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController messageController = TextEditingController();

  File? selectedImage;
  File? selectedVideo;
  bool isSubmitting = false;

  final ImagePicker picker = ImagePicker();

  void _onSidebarItemSelected(int index, String title) {
    if (mounted) {
      setState(() => _selectedIndex = index);
    }
  }

  String _fileName(File file) {
    final normalized = file.path.replaceAll('\\', '/');
    return normalized.split('/').last;
  }

  Future<void> pickFile(bool isImage) async {
    try {
      final XFile? pickedFile = isImage
          ? await picker.pickImage(
              source: ImageSource.gallery,
              imageQuality: 80,
            )
          : await picker.pickVideo(source: ImageSource.gallery);

      if (!mounted || pickedFile == null) return;

      setState(() {
        if (isImage) {
          selectedImage = File(pickedFile.path);
        } else {
          selectedVideo = File(pickedFile.path);
        }
      });
    } catch (e) {
      if (!mounted) return;
      await AppAlert.show(
        context,
        title: "Selection Failed",
        message: "Unable to select ${isImage ? 'image' : 'video'}: $e",
        isError: true,
      );
    }
  }

  Widget filePickerButton(String title, bool isImage) {
    final String fileLabel = isImage
        ? (selectedImage != null
            ? _fileName(selectedImage!)
            : "No image selected")
        : (selectedVideo != null
            ? _fileName(selectedVideo!)
            : "No video selected");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: isSubmitting ? null : () => pickFile(isImage),
          child: Container(
            height: 55,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: Center(
              child: Text(title, style: const TextStyle(fontSize: 16)),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          fileLabel,
          style: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
      ],
    );
  }

  // --------------------------------------------------------------
  // SUBMIT TESTIMONIAL (AppAlert only - no SnackBar)
  // --------------------------------------------------------------
  Future<void> submitTestimonial() async {
    if (isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    final String? token = await SessionManager.getToken();
    if (!mounted) return;

    if (token == null || token.isEmpty) {
      await AppAlert.show(
        context,
        title: "Session Expired",
        message: "Session expired. Please login again.",
        isError: true,
      );
      return;
    }

    setState(() => isSubmitting = true);

    String alertTitle = "Error";
    String alertMessage = "Failed to submit testimonial. Please try again.";
    bool isError = true;
    bool shouldClearForm = false;

    try {
      final response = await TestimonialService.submit(
        token: token,
        message: messageController.text.trim(),
        imagePath: selectedImage?.path,
        videoPath: selectedVideo?.path,
      );

      Map<String, dynamic>? decoded;
      if (response.body.trim().startsWith("{")) {
        try {
          final raw = jsonDecode(response.body);
          if (raw is Map<String, dynamic>) {
            decoded = raw;
          }
        } catch (_) {}
      }

      final apiCode = decoded?["response_code"];
      final apiMessage =
          (decoded?["response_message"] ?? decoded?["message"])
              ?.toString()
              .trim();

      final bool succeeded = response.statusCode >= 200 &&
          response.statusCode < 300 &&
          (apiCode == null || apiCode == 200 || apiCode.toString() == "200");

      debugPrint(
        '[CourseTestimonialsPage.submitTestimonial] HTTP ${response.statusCode}, response_code=$apiCode, succeeded=$succeeded',
      );

      if (succeeded) {
        alertTitle = "Success!";
        alertMessage =
            (apiMessage != null && apiMessage.isNotEmpty)
                ? apiMessage
                : "Testimonial Submitted Successfully!";
        isError = false;
        shouldClearForm = true;
      } else {
        alertTitle = "Submission Failed";
        alertMessage = (apiMessage != null && apiMessage.isNotEmpty)
            ? "$apiMessage (HTTP ${response.statusCode})"
            : "Failed (HTTP ${response.statusCode}): ${response.body}";
        isError = true;
      }
    } catch (e) {
      alertTitle = "Error";
      alertMessage = "Error: $e";
      isError = true;
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
          if (shouldClearForm) {
            messageController.clear();
            selectedImage = null;
            selectedVideo = null;
          }
        });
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
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6f9),
      appBar: const Header(),
      drawer: Sidebar(
        selectedIndex: _selectedIndex,
        onItemSelected: _onSidebarItemSelected,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Course Testimonials",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: messageController,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: "Message",
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                (value == null || value.trim().isEmpty)
                                    ? "Please enter message"
                                    : null,
                          ),
                          const SizedBox(height: 20),
                          filePickerButton("Select Photo (Gallery)", true),
                          const SizedBox(height: 20),
                          filePickerButton("Select Video (Gallery)", false),
                          const SizedBox(height: 30),
                          Row(
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xff198754),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 10,
                                  ),
                                ),
                                onPressed:
                                    isSubmitting ? null : submitTestimonial,
                                child: isSubmitting
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        "Send",
                                        style: TextStyle(color: Colors.white),
                                      ),
                              ),
                              const SizedBox(width: 20),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xfff1565c),
                                ),
                                onPressed: isSubmitting
                                    ? null
                                    : () => Navigator.pop(context),
                                child: const Text(
                                  "Back",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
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