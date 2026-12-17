// lib/features/Dashboard/dashboard.dart
import 'package:material_ui/material_ui.dart';
import 'package:my_app/Footer/Footer.dart';
import 'package:my_app/widgets/header.dart';
import 'package:my_app/widgets/sidebar.dart';
import 'package:my_app/features/Profile/profile.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  final List<Map<String, dynamic>> _moduleResults = [
    {
      "sno": 1,
      "module": "Module One",
      "domain": "Security Management",
      "preTest": {"score": "1 / 35", "percent": 3},
      "assignment": "Completed",
      "postTest": {"score": "0 / 100", "percent": 0},
    },
    {
      "sno": 2,
      "module": "Module Two",
      "domain": "Crisis Management",
      "preTest": {"score": "3 / 20", "percent": 15},
      "assignment": "Completed",
      "postTest": {"score": "2 / 50", "percent": 4},
    },
  ];

  final List<Map<String, dynamic>> _realTests = [
    {"sno": 1, "test": "Simulation One"},
    {"sno": 2, "test": "Simulation Two"},
  ];

  final List<Map<String, dynamic>> _mockTests = [
    {"sno": 1, "test": "Mock Test One"},
    {"sno": 2, "test": "Mock Test Two"},
  ];

  void _onSidebarItemSelected(int index, String title) {
    setState(() => _selectedIndex = index);
    if (title == "Settings") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfilePage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Course: Certified Protection Professional",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Module Test Result",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildModuleResultTable(),
                  const SizedBox(height: 30),
                  _buildSectionTitle("Real Test Result"),
                  const SizedBox(height: 10),
                  _buildSimulationTable(_realTests),
                  const SizedBox(height: 30),
                  _buildSectionTitle("Mock Test Result"),
                  const SizedBox(height: 10),
                  _buildSimulationTable(_mockTests),
                ],
              ),
            ),
          ),
          const Footer(),
        ],
      ),
    );
  }

  // === Helper Widgets ===
  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildModuleResultTable() {
    return Card(
      elevation: 2,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(Colors.black87),
          headingTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          // ignore: deprecated_member_use
          dataRowHeight: 80, // ✅ Sets height for data rows
          headingRowHeight: 50, // ✅ Sets height for header row
          columns: const [
            DataColumn(label: Text("S.no")),
            DataColumn(label: Text("Module")),
            DataColumn(label: Text("Domain")),
            DataColumn(label: Text("Pre Test")),
            DataColumn(label: Text("Assignment")),
            DataColumn(label: Text("Post Test")),
          ],
          rows: _moduleResults.map((data) {
            return DataRow(
              cells: [
                DataCell(Center(child: Text(data['sno'].toString()))),
                DataCell(Text(data['module'])),
                DataCell(Text(data['domain'])),
                DataCell(_buildScoreCell(data['preTest'])),
                DataCell(_buildAssignmentCell(data['assignment'])),
                DataCell(_buildScoreCell(data['postTest'])),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSimulationTable(List<Map<String, dynamic>> tests) {
    return Card(
      elevation: 2,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(Colors.black87),
          headingTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          columns: const [
            DataColumn(label: Text("S.no")),
            DataColumn(label: Text("Tests")),
            DataColumn(label: Text("First Attempt")),
            DataColumn(label: Text("Second Attempt")),
            DataColumn(label: Text("Third Attempt")),
          ],
          rows: tests.map((data) {
            return DataRow(
              cells: [
                DataCell(Center(child: Text(data['sno'].toString()))),
                DataCell(Text(data['test'])),
                DataCell(_buildNotAttemptedCell()),
                DataCell(_buildNotAttemptedCell()),
                DataCell(_buildNotAttemptedCell()),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildNotAttemptedCell() {
    return const Center(
      child: Text(
        "Not attempted",
        style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
      ),
    );
  }

  Widget _buildScoreCell(Map<String, dynamic>? testData) {
    if (testData == null) {
      return const Center(
        child: Text("—", style: TextStyle(color: Colors.grey)),
      );
    }

    int percent = testData['percent'];
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.check_circle, color: Colors.green, size: 16),
        const SizedBox(height: 4),
        Text("Score: ${testData['score']}"),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: percent / 100,
          backgroundColor: Colors.grey.shade300,
          color: Colors.green,
          minHeight: 5,
        ),
        const SizedBox(height: 4),
        Text("$percent% correct", style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildAssignmentCell(String assignment) {
    if (assignment == "Completed") {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.green.shade100,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text(
          "Completed",
          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
      );
    } else {
      return Text(
        assignment,
        style: const TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
      );
    }
  }
}
