import 'package:flutter/material.dart';
import 'dart:async';

class WriteQuizScreen extends StatefulWidget {
  const WriteQuizScreen({Key? key}) : super(key: key);

  @override
  State<WriteQuizScreen> createState() => _WriteQuizScreenState();
}

class _WriteQuizScreenState extends State<WriteQuizScreen> {
  // Selected mode: "Countries", "U.S. states," or "Continent"
  String _selectedMode = "Countries";

  // Question / Answer choices:
  String _questionType = "Name"; // e.g. "Name," "Capital," "Map," "Flag"
  String _answerType = "Name"; // Will change dynamically based on selection

  // Difficulty
  String _difficulty = "Easy";

  // Quiz states
  bool _isQuizStarted = false;
  String _currentQuestion = "";
  String _correctAnswer = "";
  String _userAnswer = "";
  int _score = 0;
  int _timeLeft = 10;
  Timer? _timer;

  final TextEditingController _textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.yellow.shade200, Colors.yellow.shade600],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: _isQuizStarted ? _buildQuizScreen() : _buildSetupScreen(),
        ),
      ),
    );
  }

  // -------------------------------
  //  SETUP SCREEN
  // -------------------------------
  Widget _buildSetupScreen() {
    return Column(
      children: [
        _buildBackButton(),
        const SizedBox(height: 10),
        const Text(
          "Write Quiz",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

        _buildModeButtons(),

        const SizedBox(height: 20),
        _buildSectionHeader("Question / Answer"),
        _buildQuestionAnswerSelection(),

        const SizedBox(height: 20),
        _buildSectionHeader("Difficulty"),
        _buildDifficultyRow(),

        const Spacer(),

        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: _startQuiz,
          child: const Text("Start!", style: TextStyle(fontSize: 22, color: Colors.white)),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildBackButton() {
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            if (_isQuizStarted) {
              setState(() {
                _isQuizStarted = false;
              });
            } else {
              Navigator.pop(context);
            }
          },
          child: const Text('Back', style: TextStyle(fontSize: 18, color: Colors.black)),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.blue.shade700,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }

  Widget _buildModeButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildModeButton("Countries"),
        _buildModeButton("U.S. states"),
        _buildModeButton("Continent"),
      ],
    );
  }

  Widget _buildModeButton(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _selectedMode == label ? Colors.yellow.shade800 : Colors.yellow.shade700,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () {
          setState(() {
            _selectedMode = label;
          });
        },
        child: Text(label, style: const TextStyle(fontSize: 16, color: Colors.white)),
      ),
    );
  }

  Widget _buildQuestionAnswerSelection() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildQuestionAnswerButton("Name", isQuestion: true),
              _buildQuestionAnswerButton("Capital", isQuestion: true),
              _buildQuestionAnswerButton("Map", isQuestion: true),
              _buildQuestionAnswerButton("Flag", isQuestion: true),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildQuestionAnswerButton("Name", isQuestion: false),
              _buildQuestionAnswerButton("Capital", isQuestion: false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionAnswerButton(String label, {required bool isQuestion}) {
    bool isEnabled = true;

    if (!isQuestion) {
      if (_questionType == "Name" || _questionType == "Capital") {
        isEnabled = label == "Capital" || label == "Name";
      } else if (_questionType == "Map" || _questionType == "Flag") {
        isEnabled = label == "Name" || label == "Capital";
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: (isQuestion ? _questionType : _answerType) == label
              ? Colors.yellow.shade800
              : isEnabled
                  ? Colors.yellow.shade600
                  : Colors.grey,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: isEnabled
            ? () {
                setState(() {
                  if (isQuestion) {
                    _questionType = label;
                  } else {
                    _answerType = label;
                  }
                });
              }
            : null,
        child: Text(label, style: const TextStyle(fontSize: 16, color: Colors.white)),
      ),
    );
  }

  Widget _buildDifficultyRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildDifficultyButton("Easy"),
        _buildDifficultyButton("Normal"),
        _buildDifficultyButton("Hard"),
      ],
    );
  }

  Widget _buildDifficultyButton(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _difficulty == label ? Colors.yellow.shade800 : Colors.yellow.shade600,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () {
          setState(() {
            _difficulty = label;
          });
        },
        child: Text(label, style: const TextStyle(fontSize: 16, color: Colors.white)),
      ),
    );
  }

  void _startQuiz() {
    setState(() {
      _isQuizStarted = true;
      _score = 0;
      _timeLeft = 10;
      _currentQuestion = "What is the capital of France?";
      _correctAnswer = "Paris";
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  Widget _buildQuizScreen() {
    return Center(
      child: Text("Quiz screen with question and timer"),
    );
  }
}
