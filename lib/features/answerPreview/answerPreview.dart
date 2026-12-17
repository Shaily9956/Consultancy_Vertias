import 'package:material_ui/material_ui.dart';
import 'package:my_app/Footer/Footer.dart';
import 'package:my_app/widgets/header.dart';
import 'package:my_app/widgets/sidebar.dart';
import 'package:my_app/features/Profile/profile.dart';

class AnswerPreviewPage extends StatefulWidget {
  final String url;

  const AnswerPreviewPage({super.key, required this.url});

  @override
  State<AnswerPreviewPage> createState() => _AnswerPreviewPageState();
}

class _AnswerPreviewPageState extends State<AnswerPreviewPage> {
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

  // Example data from HTML
  final List<Map<String, dynamic>> _questions = [
    {
      "question":
          "What are the two key objectives established by the Board from the adoption of ESRM?",
      "options": [
        "A. Assist the security professional to become an integral part of enterprise business leadership.",
        "B. Transition the security practice from managing programs to risk management.",
        "C. B only",
        "D. Both A & B",
      ],
      "correctIndex": 3,
      "userAnswer": -1,
      "explanation": "POA 2021, security management Ch 1, P 2",
    },
    {
      "question": "Name the two types of transparencies.",
      "options": [
        "A. Transparent policies, Transparent communication",
        "B. Risk Transparency, Process Transparency",
        "C. Transparent business approach, Transparent processes",
        "D. Transparent policies, Transparent risk sharing",
      ],
      "correctIndex": 1,
      "userAnswer": -1,
      "explanation": "POA 2021, security management Ch 1, P 15",
    },
    {
      "question":
          "According to the report, what is the most effective way of dealing with a fraud?",
      "options": [
        "A. According to the report, the most cost-effective way to deal with fraud is timely detection",
        "B. According to the report, the most cost-effective way to deal with fraud is expose the perpetrator in public.",
        "C. According to the report, the most cost-effective way to deal with fraud is to prevent it.",
        "D. According to the report, the most cost-effective way to deal with fraud is to have strong investigative team.",
      ],
      "correctIndex": 2,
      "userAnswer": -1,
      "explanation": "POA 2021, security management Ch 3, P 31",
    },
    // Add more questions similarly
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Course info
                  Text(
                    "Course: Certified Protection Professional | Module: Module One",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Domain: Security Management | Type: Pre assignment",
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 16),
                  // Legend
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        color: Colors.green,
                        margin: const EdgeInsets.only(right: 4),
                      ),
                      const Text("Correct Option"),
                      const SizedBox(width: 16),
                      Container(
                        width: 12,
                        height: 12,
                        color: Colors.red,
                        margin: const EdgeInsets.only(right: 4),
                      ),
                      const Text("Your Wrong Choice"),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Accordion
                  ..._questions.asMap().entries.map((entry) {
                    int index = entry.key;
                    Map<String, dynamic> q = entry.value;
                    return ExpansionTile(
                      key: Key('question_$index'),
                      initiallyExpanded: false,
                      title: Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              q['question'],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...q['options'].asMap().entries.map((optEntry) {
                              int optIndex = optEntry.key;
                              String option = optEntry.value;
                              Color? bgColor;
                              if (optIndex == q['correctIndex']) {
                                bgColor = Colors.green[100];
                              } else if (optIndex == q['userAnswer'] &&
                                  q['userAnswer'] != -1) {
                                bgColor = Colors.red[100];
                              }
                              return Container(
                                width: double.infinity,
                                margin: const EdgeInsets.symmetric(vertical: 2),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                child: Text(option),
                              );
                            }),
                            const SizedBox(height: 8),
                            Text(
                              "Your Answer: ${q['userAnswer'] == -1 ? '—' : q['options'][q['userAnswer']]}",
                            ),
                            Text(
                              "Correct Answer: ${q['options'][q['correctIndex']]}",
                            ),
                            Text("Explanation: ${q['explanation']}"),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
          const Footer(),
        ],
      ),
    );
  }
}
