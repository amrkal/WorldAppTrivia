import 'package:flutter/material.dart';

// Enums for quiz mode, difficulty
enum QuizMode {
  countryName,
  capital,
  flag,
  blankMap,
}

enum Difficulty {
  easy,
  normal,
  hard,
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // User selections
  QuizMode _selectedQuizMode = QuizMode.countryName;
  String _selectedRegion = 'All';
  Difficulty _selectedDifficulty = Difficulty.easy;
  int _timeLimit = 15;
  String? _selectedGuessType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar with a bold title and scoreboard icon
      appBar: AppBar(
        title: const Text(
          '🌍 Country Quiz',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.leaderboard, size: 30),
            onPressed: () {
              Navigator.pushNamed(context, '/scoreboard');
            },
          ),
        ],
      ),
      // Gradient background for a polished look
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade300, Colors.blue.shade600],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              children: [
                // Header
                _buildHeader("Choose Quiz Settings"),
                const SizedBox(height: 16),

                // Difficulty + Time Limit row for a cohesive layout
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildSettingsCard(
                        title: "📊 Difficulty",
                        child: _buildDifficultyButtons(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildSettingsCard(
                        title: "⏳ Time Limit",
                        child: _buildTimeButtons(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Region
                _buildSettingsCard(
                  title: "🌍 Region",
                  child: _buildRegionButtons(),
                ),
                const SizedBox(height: 16),

                // Quiz Mode + Guess Type
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildSettingsCard(
                        title: "🎯 Quiz Mode",
                        child: _buildModeButtons(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildSettingsCard(
                        title: "🤔 What to Guess?",
                        child: _buildGuessOptions(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Start Quiz button
                _buildStartButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------
  //      UI Helper Methods
  // ---------------------------

  // A card-like container for each section
  Widget _buildSettingsCard({required String title, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  // Larger header text
  Widget _buildHeader(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      textAlign: TextAlign.center,
    );
  }

  // Start Quiz Button
  Widget _buildStartButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      onPressed: _selectedGuessType == null
          ? null
          : () {
              Navigator.pushNamed(
                context,
                '/quiz',
                arguments: {
                  'quizMode': _selectedQuizMode,
                  'region': _selectedRegion,
                  'difficulty': _selectedDifficulty,
                  'timeLimit': _timeLimit,
                  'guessType': _selectedGuessType,
                },
              );
            },
      child: const Text(
        'Start Quiz 🚀',
        style: TextStyle(fontSize: 20, color: Colors.white),
      ),
    );
  }

  // -------------------------------------------------------
  //    Interactive button sets for each setting category
  // -------------------------------------------------------
  Widget _buildDifficultyButtons() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _buildDifficultyButton('Easy', Difficulty.easy),
        _buildDifficultyButton('Normal', Difficulty.normal),
        _buildDifficultyButton('Hard', Difficulty.hard),
      ],
    );
  }

  Widget _buildTimeButtons() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _buildTimeButton(10),
        _buildTimeButton(15),
        _buildTimeButton(30),
        _buildTimeButton(60),
      ],
    );
  }

  Widget _buildRegionButtons() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _buildRegionButton('All'),
        _buildRegionButton('Africa'),
        _buildRegionButton('Asia'),
        _buildRegionButton('Europe'),
        _buildRegionButton('Americas'),
        _buildRegionButton('Oceania'),
      ],
    );
  }

  Widget _buildModeButtons() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _buildModeButton('Country Name', QuizMode.countryName),
        _buildModeButton('Capital', QuizMode.capital),
        _buildModeButton('Flag', QuizMode.flag),
        _buildModeButton('Blank Map', QuizMode.blankMap),
      ],
    );
  }

  Widget _buildGuessOptions() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _getGuessOptions().map((option) {
        return _styledButton(
          option,
          isSelected: _selectedGuessType == option,
          onPressed: () {
            setState(() {
              _selectedGuessType = option;
            });
          },
        );
      }).toList(),
    );
  }

  // -------------------------------------------------------
  //                Generic button builders
  // -------------------------------------------------------
  Widget _buildDifficultyButton(String label, Difficulty difficulty) {
    return _styledButton(
      label,
      isSelected: _selectedDifficulty == difficulty,
      onPressed: () {
        setState(() {
          _selectedDifficulty = difficulty;
        });
      },
    );
  }

  Widget _buildTimeButton(int seconds) {
    return _styledButton(
      '$seconds s',
      isSelected: _timeLimit == seconds,
      onPressed: () {
        setState(() {
          _timeLimit = seconds;
        });
      },
    );
  }

  Widget _buildRegionButton(String region) {
    return _styledButton(
      region,
      isSelected: _selectedRegion == region,
      onPressed: () {
        setState(() {
          _selectedRegion = region;
        });
      },
    );
  }

  Widget _buildModeButton(String label, QuizMode mode) {
    return _styledButton(
      label,
      isSelected: _selectedQuizMode == mode,
      onPressed: () {
        setState(() {
          _selectedQuizMode = mode;
        });
      },
    );
  }

  // Generic reusable styled button
  Widget _styledButton(String label, {required bool isSelected, required VoidCallback onPressed}) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.blue.shade800 : Colors.blue.shade400,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }

  // For "What to Guess?" logic
  List<String> _getGuessOptions() {
    switch (_selectedQuizMode) {
      case QuizMode.countryName:
        return ['Capital', 'Flag', 'Location on Map'];
      case QuizMode.capital:
        return ['Country', 'Flag', 'Location on Map'];
      case QuizMode.flag:
        return ['Country', 'Capital', 'Location on Map'];
      case QuizMode.blankMap:
        return ['Country', 'Capital', 'Flag'];
    }
  }
}
