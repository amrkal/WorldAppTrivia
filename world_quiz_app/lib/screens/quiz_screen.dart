import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

import 'home_screen.dart'; // for QuizMode, Difficulty enums

class QuizScreen extends StatefulWidget {
  const QuizScreen({Key? key}) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  // Quiz settings
  late QuizMode _quizMode;
  late String _region;
  late Difficulty _difficulty;
  late int _timeLimit;
  final List<Map<String, dynamic>> _attempts = [];
  String? _currentConfig;

  // Quiz Data
  List<Map<String, dynamic>> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isLoading = false;

  // Timer
  Timer? _timer;
  int _timeRemaining = 0;
  String? _selectedAnswer;
  bool _showAnswer = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final route = ModalRoute.of(context);
    if (route == null || route.settings.arguments == null) {
      return;
    }

    final args = route.settings.arguments as Map;
    final newConfig =
        '${args['quizMode']}_${args['region']}_${args['difficulty']}_${args['timeLimit']}';

    if (_currentConfig != newConfig) {
      _currentConfig = newConfig;
      _quizMode = args['quizMode'] as QuizMode;
      _region = args['region'] as String;
      _difficulty = args['difficulty'] as Difficulty;
      _timeLimit = args['timeLimit'] as int;

      _questions.clear();
      _currentQuestionIndex = 0;
      _score = 0;

      _fetchQuizData();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ---------------------------------------------
  // Fetch Quiz Data from the backend
  // ---------------------------------------------
Future<void> _fetchQuizData() async {
  setState(() => _isLoading = true);

  try {
    int questionCount =
        _difficulty == Difficulty.easy ? 5 : _difficulty == Difficulty.hard ? 15 : 10;
    
    final modeString = _quizMode.toString().split('.').last;
    final guessType = ModalRoute.of(context)?.settings.arguments is Map
        ? (ModalRoute.of(context)!.settings.arguments as Map)['guessType']
        : null;

    final uri = Uri.http(
      '10.0.2.2:5000',
      '/quiz',
      {
        'mode': modeString,
        'region': _region,
        'count': questionCount.toString(),
        'guessType': guessType ?? 'Capital',  // Pass Guess Type
      },
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data == null || data["questions"] == null) {
        debugPrint("⚠️ Missing 'questions' key in API response!");
        setState(() {
          _isLoading = false;
          _questions = [];
        });
        return;
      }

      final rawList = data["questions"] as List?;
      if (rawList == null || rawList.isEmpty) {
        debugPrint("⚠️ API returned an empty questions list!");
        setState(() {
          _isLoading = false;
          _questions = [];
        });
        return;
      }

      // Shuffle incorrect answers
      final parsed = rawList.map((item) {
        final map = item as Map<String, dynamic>;

        List<String> incorrectAnswers = rawList
            .where((q) => q['answer'] != map['answer'])
            .map((q) => q['answer'].toString())
            .toList();
        incorrectAnswers.shuffle();
        incorrectAnswers = incorrectAnswers.take(3).toList();

        final correctAnswer = map["answer"].toString();
        final options = [correctAnswer, ...incorrectAnswers]..shuffle();

        return {
          "question": map["question"].toString(),
          "answer": correctAnswer,
          "options": options,
          "flag": map.containsKey("flag") ? map["flag"].toString() : null,
        };
      }).toList();

      setState(() {
        _questions = parsed;
        _isLoading = false;
      });

      _startTimer();
    } else {
      debugPrint('⚠️ Error fetching quiz: ${response.statusCode}');
      setState(() {
        _isLoading = false;
      });
    }
  } catch (e) {
    debugPrint('❌ Exception in _fetchQuizData: $e');
    setState(() {
      _isLoading = false;
    });
    }
  }

  // ---------------------------------------------
  // Timer logic
  // ---------------------------------------------
  void _startTimer() {
    _timeRemaining = _timeLimit;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _timeRemaining--;
      });
      if (_timeRemaining <= 0) {
        timer.cancel();
        _endQuiz();
      }
    });
  }

  // ---------------------------------------------
  // On answer selection, highlight & move on
  // ---------------------------------------------
  void _submitAnswer(String userAnswer) {
    if (_questions.isEmpty) return;

    final correctAnswer = _questions[_currentQuestionIndex]['answer']!;
    final bool isCorrect = (userAnswer == correctAnswer);

    setState(() {
      _selectedAnswer = userAnswer;
      _showAnswer = true;
    });

    _attempts.add({
      'question': _questions[_currentQuestionIndex]['question'],
      'userAnswer': userAnswer,
      'correctAnswer': correctAnswer,
      'isCorrect': isCorrect,
    });

    if (isCorrect) {
      _score++;
    }

    // Wait a short time so user sees highlight color
    Future.delayed(const Duration(milliseconds: 900), () {
      if (_currentQuestionIndex < _questions.length - 1) {
        setState(() {
          _currentQuestionIndex++;
          _selectedAnswer = null;
          _showAnswer = false;
        });
      } else {
        _endQuiz();
      }
    });
  }

  // ---------------------------------------------
  // End the quiz and navigate to ResultScreen
  // ---------------------------------------------
  void _endQuiz() {
    _timer?.cancel();
    Navigator.pushReplacementNamed(
      context,
      '/result',
      arguments: {
        'score': _score,
        'total': _questions.length,
        'attempts': _attempts,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Loading...')),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const Center(child: Text('No quiz data available.')),
      );
    }

    final currentQ = _questions[_currentQuestionIndex];
    final questionText = currentQ['question'] ?? '???';
    final List<String> options = List<String>.from(currentQ['options']);
    final correctAnswer = currentQ['answer']!;

    return Scaffold(
      // We'll do a gradient background here too
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade100, Colors.blue.shade300],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Title row with time left
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Time: $_timeRemaining s',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Score: $_score',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Text(
                  'Question ${_currentQuestionIndex + 1} / ${_questions.length}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Display question or flag
                if (_quizMode == QuizMode.flag)
                  Column(
                    children: [
                      Image.network(questionText, height: 150),
                      const SizedBox(height: 16),
                      const Text('Which country does this flag belong to?'),
                    ],
                  )
                else
                  Text(
                    questionText,
                    style: const TextStyle(fontSize: 22),
                    textAlign: TextAlign.center,
                  ),

                const Spacer(),

                // 2x2 grid for the answer choices
                GridView.builder(
                  shrinkWrap: true,
                  itemCount: options.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    final option = options[index];
                    final isFlag = option.startsWith('http'); // Check if it's a flag URL

                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _showAnswer
                            ? (option == correctAnswer
                                ? Colors.green
                                : (option == _selectedAnswer
                                    ? Colors.red
                                    : Colors.grey.shade300))
                            : Colors.blue.shade400,
                      ),
                      onPressed: _showAnswer ? null : () => _submitAnswer(option),
                      child: isFlag
                          ? Image.network(option, height: 40) // Display flag as an image
                          : Text(
                              option,
                              style: const TextStyle(fontSize: 16, color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                    );
                  },
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
