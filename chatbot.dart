import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(home: ChatbotScreen()));
}

class ChatbotScreen extends StatefulWidget {
  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {

  int currentQuestion = 0;

  // Store answers
  Map<int, String> responses = {};

  // Questions
  final List<Map<String, dynamic>> questions = [
    {
      "question": "Is the person conscious?",
      "options": ["Yes", "No", "Unsure"]
    },
    {
      "question": "Is the person breathing normally?",
      "options": ["Yes", "No", "Unsure"]
    },
    {
      "question": "Is there visible bleeding?",
      "options": ["Heavy", "Minor", "No"]
    },
    {
      "question": "Do you suspect spine injury?",
      "options": ["Yes", "No", "Unsure"]
    },
    {
      "question": "How many people are injured?",
      "options": ["1", "2-5", "More than 5"]
    },
  ];

  // First Aid Steps
  final Map<String, List<String>> firstAid = {
    "CRITICAL": [
      "Call ambulance immediately",
      "Start CPR if not breathing",
      "Do NOT move the victim",
    ],
    "MODERATE": [
      "Apply pressure to bleeding",
      "Keep victim stable",
      "Take to hospital quickly",
    ],
    "LOW": [
      "Keep calm",
      "Clean minor wounds",
      "Monitor for 30 minutes",
    ],
  };

 
  String calculateSeverity() {
    String conscious = responses[0] ?? "";
    String breathing = responses[1] ?? "";
    String bleeding = responses[2] ?? "";
    String spine = responses[3] ?? "";
    String victims = responses[4] ?? "";

    // Rule 1
    if (conscious == "No" && breathing == "No") {
      return "CRITICAL";
    }

    // Rule 2
    if (conscious == "No" && breathing == "Yes") {
      return "CRITICAL";
    }

    // Rule 3
    if (bleeding == "Heavy" && spine == "Yes") {
      return "CRITICAL";
    }

    // Rule 4
    if (bleeding == "Heavy") {
      return "MODERATE";
    }

    // Rule 5
    if (victims == "More than 5") {
      return "CRITICAL";
    }

    // Default safe case
    return "LOW";
  }

  
  String generateSummary(String severity) {
    return "Victim is ${responses[0]}, breathing is ${responses[1]}, bleeding is ${responses[2]} → $severity case.";
  }

  void answerQuestion(String answer) {
    setState(() {
      responses[currentQuestion] = answer;

      if (currentQuestion < questions.length - 1) {
        currentQuestion++;
      } else {
        showResult();
      }
    });
  }

  void showResult() {
    String severity = calculateSeverity();
    String summary = generateSummary(severity);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Result: $severity"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(summary),
            SizedBox(height: 10),
            ...firstAid[severity]!.map((step) => Text("• $step")),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              resetChat();
            },
            child: Text("Restart"),
          )
        ],
      ),
    );
  }

  void resetChat() {
    setState(() {
      currentQuestion = 0;
      responses.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    var q = questions[currentQuestion];

    return Scaffold(
      appBar: AppBar(title: Text("Emergency Chatbot")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              "Q${currentQuestion + 1}: ${q["question"]}",
              style: TextStyle(fontSize: 20),
            ),
            SizedBox(height: 20),

            ...q["options"].map<Widget>((option) {
              return Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(vertical: 5),
                child: ElevatedButton(
                  onPressed: () => answerQuestion(option),
                  child: Text(option),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}