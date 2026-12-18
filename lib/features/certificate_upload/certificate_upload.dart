import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/Footer/Footer.dart';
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
  String? existingCertificateUrl;
  bool isLoading = false;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    fetchCertificateData();
  }

  // -----------------------------------------------------
  // FETCH CANDIDATE CERTIFICATE DATA
  // -----------------------------------------------------
  Future<void> fetchCertificateData() async {
    if (isLoading) return;
    setState(() => isLoading = true);

    try {
      final res = await CertificateService.getCertificate();
      debugPrint(
        '[fetchCertificateData] status=${res.statusCode} data=${res.data}',
      );
      if (!mounted) return;

      if (!res.isSuccess) {
        final msg = (res.data['response_message'] ?? res.data['message'] ?? '')
            .toString()
            .trim();
        await AppAlert.show(
          context,
          title: 'Load Failed',
          message: msg.isEmpty ? 'Unable to load certificate details.' : msg,
          isError: true,
        );
        return;
      }

      Map<String, dynamic> extractMap(dynamic source) {
        if (source is List && source.isNotEmpty && source.first is Map) {
          source = source.first;
        }
        if (source is Map) {
          final map = Map<String, dynamic>.from(source);
          for (final key in [
            'data',
            'result',
            'certificate',
            'candidate',
            'details',
          ]) {
            final nested = map[key];
            if (nested is Map) {
              return extractMap(nested);
            }
            if (nested is List && nested.isNotEmpty && nested.first is Map) {
              return Map<String, dynamic>.from(nested.first as Map);
            }
          }
          return map;
        }
        return <String, dynamic>{};
      }

      String readValue(Map<String, dynamic> map, List<String> keys) {
        for (final k in keys) {
          final v = map[k];
          if (v != null &&
              v.toString().trim().isNotEmpty &&
              v.toString().trim() != 'null') {
            return v.toString().trim();
          }
        }
        return '';
      }

      final info = extractMap(res.data);

      final name = readValue(info, ['name', 'candidate_name', 'full_name']);
      final email = readValue(info, ['email', 'email_address']);
      final phone = readValue(info, [
        'phoneno',
        'phone',
        'phone_number',
        'mobile',
        'mobile_no',
      ]);
      final regNo = readValue(info, [
        'registration_no',
        'reg_no',
        'registration_number',
        'roll_no',
      ]);
      final courseName = readValue(info, [
        'course_name',
        'course',
        'course_title',
      ]);
      final feedback = readValue(info, ['feedback', 'remarks', 'comment']);

      final doc = readValue(info, [
        'document_url',
        'document',
        'certificate_url',
        'certificate_image',
        'document_new',
      ]);

      String? resolvedDocUrl;
      if (doc.isNotEmpty) {
        if (doc.startsWith('http://') || doc.startsWith('https://')) {
          resolvedDocUrl = doc;
        } else {
          resolvedDocUrl =
              'https://digiexmedia.com/${doc.replaceFirst(RegExp(r'^/'), '')}';
        }
      }

      setState(() {
        nameController.text = name;
        emailController.text = email;
        phoneController.text = phone;
        regNoController.text = regNo;
        courseNameController.text = courseName;
        feedbackController.text = feedback;
        existingCertificateUrl = resolvedDocUrl;
      });

      debugPrint(
        '[fetchCertificateData] populated -> name="$name", email="$email", '
        'phone="$phone", regNo="$regNo", course="$courseName", doc="$resolvedDocUrl"',
      );
    } catch (e) {
      debugPrint('fetchCertificateData error: $e');
      if (!mounted) return;
      await AppAlert.show(
        context,
        title: 'Error',
        message: 'Failed to load certificate details: $e',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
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

      final message = (result.data["response_message"] ?? result.data["message"])
          ?.toString()
          .trim();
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

    if (!isError && mounted) {
      await fetchCertificateData();
    }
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
          enabled: true,
          readOnly: readOnly,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.black, fontSize: 15),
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

    if (existingCertificateUrl != null && existingCertificateUrl!.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Image.network(
          existingCertificateUrl!,
          height: 120,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Text(
            'Unable to load existing certificate image',
            style: TextStyle(color: Colors.grey),
          ),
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
    final bool isBusy = isLoading || isSubmitting;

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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Certification Upload",
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (isLoading)
                                const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                ),
                            ],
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
                            onTap: isBusy ? null : pickDocument,
                            child: Container(
                              height: 55,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.grey.shade400,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  selectedFile == null
                                      ? "Choose Image"
                                      : "Change Image (${selectedFile!.path.split(Platform.pathSeparator).last})",
                                  style: const TextStyle(fontSize: 16),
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
                            readOnly: isLoading,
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
                                onPressed: isBusy ? null : updateCertificate,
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
                                onPressed: isBusy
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