import 'package:material_ui/material_ui.dart';
import 'package:my_app/Footer/Footer.dart';
import 'package:my_app/widgets/header.dart';
import 'package:my_app/widgets/sidebar.dart';
import 'package:my_app/features/Profile/profile.dart';
import 'package:my_app/features/answerPreview/answerPreview.dart';
import 'package:url_launcher/url_launcher.dart';

class MyCoursePage extends StatefulWidget {
  const MyCoursePage({super.key});

  @override
  State<MyCoursePage> createState() => _MyCoursePageState();
}

class _MyCoursePageState extends State<MyCoursePage> {
  int _selectedIndex = 0;

  void _onSidebarItemSelected(int index, String title) {
    setState(() => _selectedIndex = index);
    if (title == "Settings") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfilePage()),
      );
    }
  }

  Future<void> _openLink(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  final List<Map<String, dynamic>> modules = [
    {
      "title": "Module One",
      "domain": "Security Management",
      "domainUrl":
          "https://digiexmedia.com/api/domaindecription/content/1",
      "pre": {
        "progress": "1 / 35",
        "time": "00:00 / 00:35",
        "preview":
            "https://digiexmedia.com/api/candidate/answerpreview/3/1/1/1/0/0/1",
      },
      "assignment": {
        "status": "Completed",
        "preview":
            "https://digiexmedia.com/api/candidate/answerpreview/3/1/0/2/0/0/1",
      },
      "post": {
        "progress": "0 / 100",
        "time": "00:00 / 01:40",
        "preview":
            "https://digiexmedia.com/api/candidate/answerpreview/3/1/1/3/0/0/1",
      },
    },

    {
      "title": "Module Two",
      "domain": "Crisis Management",
      "domainUrl":
          "https://digiexmedia.com/api/super-admin/domaindecription/content/2",
      "pre": {
        "progress": "3 / 20",
        "time": "00:00 / 00:20",
        "preview":
            "https://digiexmedia.com/api/candidate/answerpreview/3/2/2/1/0/0/1",
      },
      "assignment": {
        "status": "Completed",
        "preview":
            "https://digiexmedia.com/api/candidate/answerpreview/3/2/0/2/0/0/1",
      },
      "post": {
        "progress": "2 / 50",
        "time": "00:00 / 00:50",
        "preview":
            "https://digiexmedia.com/api/candidate/answerpreview/3/2/2/3/0/0/1",
      },
    },
  ];

  final List<Map<String, dynamic>> mockTests = [
    {
      "title": "Mock Test 1",
      "domain": "Full Course Test",
      "domainUrl": "https://digiexmedia.com/api/mock/test/1",
      "pre": {
        "progress": "1 / 150",
        "time": "00:00 / 02:00",
        "preview": "https://digiexmedia.com/api/mock/preview/1",
      },
      "assignment": {
        "status": "In Progress",
        "preview": "https://digiexmedia.com/api/mock/results/1",
      },
      "post": null,
    },
    {
      "title": "Mock Test 2",
      "domain": "Full Course Test",
      "domainUrl": "https://digiexmedia.com/api/mock/test/2",
      "pre": {
        "progress": "0 / 150",
        "time": "00:00 / 02:00",
        "preview": "https://digiexmedia.com/api/mock/preview/2",
      },
      "assignment": null,
      "post": null,
      "paymentDue": true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: const Header(),
      drawer: Sidebar(
        selectedIndex: _selectedIndex,
        onItemSelected: _onSidebarItemSelected,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildCourseTableCard(
                    title: "My Course: Certified Protection Professional",
                    data: modules,
                  ),
                  const SizedBox(height: 16),
                  _buildCourseTableCard(title: "Mock Test", data: mockTests),
                ],
              ),
            ),
          ),
          const Footer(),
        ],
      ),
    );
  }

  Widget _buildCourseTableCard({
    required String title,
    required List<Map<String, dynamic>> data,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 16),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 900),
                  child: Table(
                    border: TableBorder.all(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    columnWidths: const {
                      0: FlexColumnWidth(1.0),
                      1: FlexColumnWidth(1.3),
                      2: FlexColumnWidth(1.3),
                      3: FlexColumnWidth(1.3),
                    },
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    children: [
                      _buildTableHeader(title),
                      ...data.map(_buildTableRow),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// UPDATED — header changes only for Mock Test table
  TableRow _buildTableHeader(String title) {
    if (title == "Mock Test") {
      return const TableRow(
        decoration: BoxDecoration(color: Color(0xFF198754)),
        children: [
          _HeaderCell("Tests"),
          _HeaderCell("First"),
          _HeaderCell("Second"),
          _HeaderCell("Third"),
        ],
      );
    }

    // Original header for course modules (unchanged)
    return const TableRow(
      decoration: BoxDecoration(color: Color(0xFF198754)),
      children: [
        _HeaderCell("Modules & Domains"),
        _HeaderCell("Pre Assignment"),
        _HeaderCell("Assignment"),
        _HeaderCell("Post Assignment"),
      ],
    );
  }

  TableRow _buildTableRow(Map<String, dynamic> module) {
    final bool paymentDue = module["paymentDue"] == true;

    return TableRow(
      decoration: BoxDecoration(color: Colors.grey.shade50),
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                module["title"],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () => _openLink(module["domainUrl"]),
                child: Text(
                  module["domain"],
                  style: const TextStyle(
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        _buildAssignmentCell(module["pre"], paymentDue),
        _buildAssignmentCell(module["assignment"], paymentDue),
        _buildAssignmentCell(module["post"], paymentDue),
      ],
    );
  }

  Widget _buildAssignmentCell(Map<String, dynamic>? data, bool paymentDue) {
    if (paymentDue) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          "Your next installment is due — please complete the payment to continue your coursework.",
          style: TextStyle(color: Colors.redAccent, fontSize: 12),
        ),
      );
    }

    if (data == null) {
      return const Padding(padding: EdgeInsets.all(12), child: SizedBox());
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (data.containsKey("progress"))
            Chip(
              label: Text(data["progress"]),
              backgroundColor: const Color(0xFFecfdf5),
              labelStyle: const TextStyle(color: Color(0xFF065f46)),
            ),
          if (data.containsKey("status"))
            Chip(
              label: Text(data["status"]),
              backgroundColor: const Color(0xFF198754),
              labelStyle: const TextStyle(color: Colors.white),
            ),
          if (data.containsKey("time"))
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                data["time"],
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ),
          if (data.containsKey("preview")) ...[
            const SizedBox(height: 4),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                  builder: (context) =>
                      AnswerPreviewPage(url: data["preview"] as String),
                  ),
                );
              },
              child: const Icon(
                Icons.remove_red_eye,
                size: 18,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String title;
  const _HeaderCell(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Center(
        child: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
