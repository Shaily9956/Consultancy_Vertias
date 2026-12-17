import 'dart:convert';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/Footer/Footer.dart';
import 'package:my_app/core/session_manager.dart';
import 'package:my_app/services/certificate_upload_service.dart';
import 'package:my_app/widgets/app_alert.dart';
import 'package:my_app/widgets/header.dart';
import 'package:my_app/widgets/sidebar.dart';

class CertificationUploadPage extends StatefulWidget {
  const CertificationUploadPage({super.key});

  @override
  State<CertificationUploadPage> createState() =>
      _CertificationUploadPageState();
}

class _CertificationUploadPageState extends State<CertificationUploadPage> {
  int _selectedIndex = 0;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController regNoController = TextEditingController();
  final TextEditingController courseNameController = TextEditingController();
  final TextEditingController feedbackController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  File? selectedFile;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadAuthData();
  }

  // -----------------------------------------------------
  // LOAD SAVED AUTH USER DATA INTO READ-ONLY FIELDS
  // -----------------------------------------------------
  Future<void> _loadAuthData() async {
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
        if (decoded is Map<String, dynamic>) {
          user = decoded;
        } else if (decoded is Map) {
          user = Map<String, dynamic>.from(decoded);
        }
      }

      if (!mounted || user == null) return;

      setState(() {
        // Adjust key names if your login API uses different ones
        nameController.text =
            (user!['name'] ?? user['full_name'] ?? '').toString();
        emailController.text = (user['email'] ?? '').toString();
        phoneController.text =
            (user['phone'] ?? user['phone_no'] ?? user['mobile'] ?? '')
                .toString();
        regNoController.text =
            (user['reg_no'] ??
                    user['registration_no'] ??
                    user['registration_number'] ??
                    user['roll_no'] ??
                    '')
                .toString();
        courseNameController.text =
            (user['course_name'] ?? user['course'] ?? '').toString();
      });
    } catch (e) {
      debugPrint('[CertificationUploadPage] Failed to load auth data: $e');
    }
  }

  // -----------------------------------------------------
  // PICK DOCUMENT (Image)
  // -----------------------------------------------------
  Future<void> pickDocument() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (!mounted || image == null) return;

      setState(() => selectedFile = File(image.path));
    } catch (e) {
      if (!mounted) return;
      await AppAlert.show(
        context,
        title: "Selection Failed",
        message: "Unable to select an image: $e",
        isError: true,
      );
    }
  }

  // -----------------------------------------------------
  // UPLOAD / UPDATE CERTIFICATE (sends only feedback + document_new)
  // -----------------------------------------------------
  Future<void> updateCertificate() async {
    if (isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    String alertTitle = "Error";
    String alertMessage = "Update failed. Please try again.";
    bool isError = true;
    bool shouldClearFile = false;

    try {
      final result = await CertificateService.updateCertificate(
        feedback: feedbackController.text,
        documentPath: selectedFile?.path,
      );

      final message = result.data["response_message"]?.toString().trim();
      if (result.isSuccess) {
        alertTitle = "Success!";
        alertMessage = (message == null || message.isEmpty)
            ? "Updated Successfully!"
            : message;
        isError = false;
        shouldClearFile = true;
      } else {
        alertTitle = "Update Failed";
        alertMessage = (message == null || message.isEmpty)
            ? "Update failed (HTTP ${result.statusCode}, code: ${result.apiResponseCode})"
            : "$message (HTTP ${result.statusCode}, code: ${result.apiResponseCode})";
        isError = true;
      }
    } on StateError catch (e) {
      alertTitle = "Session Error";
      alertMessage = e.message;
      isError = true;
    } on FormatException catch (e) {
      alertTitle = "Response Error";
      alertMessage = e.message;
      isError = true;
    } catch (e) {
      alertTitle = "Error";
      alertMessage = "Error: $e";
      isError = true;
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
          if (shouldClearFile) {
            selectedFile = null;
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

  // -----------------------------------------------------
  // INPUT FIELD WIDGET (white background matching Feedback)
  // -----------------------------------------------------
  Widget buildInputField(
    String label,
    TextEditingController controller, {
    bool readOnly = false,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.black),
          decoration: const InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildCertificatePreview() {
    if (selectedFile != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Image.file(
          selectedFile!,
          height: 120,
          fit: BoxFit.contain,
        ),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    regNoController.dispose();
    courseNameController.dispose();
    feedbackController.dispose();
    super.dispose();
  }

  // -----------------------------------------------------
  // UI
  // -----------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6f9),
      appBar: const Header(),
      drawer: Sidebar(
        selectedIndex: _selectedIndex,
        onItemSelected: (index, title) {
          if (mounted) {
            setState(() => _selectedIndex = index);
          }
        },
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
                            "Certification Upload",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 25),
                          Row(
                            children: [
                              Expanded(
                                child: buildInputField(
                                  "Name",
                                  nameController,
                                  readOnly: true,
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: buildInputField(
                                  "Email",
                                  emailController,
                                  readOnly: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          buildInputField(
                            "Phone No",
                            phoneController,
                            readOnly: true,
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: buildInputField(
                                  "Registration No",
                                  regNoController,
                                  readOnly: true,
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: buildInputField(
                                  "Course Name",
                                  courseNameController,
                                  readOnly: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 25),
                          const Text(
                            "Certification",
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 5),
                          InkWell(
                            onTap: isSubmitting ? null : pickDocument,
                            child: Container(
                              height: 55,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.grey.shade400,
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  "Choose Image",
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                          ),
                          _buildCertificatePreview(),
                          const SizedBox(height: 25),
                          const Text(
                            "Feedback *",
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 5),
                          TextFormField(
                            controller: feedbackController,
                            maxLines: 4,
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? "Please enter feedback"
                                    : null,
                            decoration: const InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 30),
                          Row(
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xff198754),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 14,
                                  ),
                                ),
                                onPressed:
                                    isSubmitting ? null : updateCertificate,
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
                                        "Update",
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