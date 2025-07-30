import 'package:flutter/material.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({Key? key}) : super(key: key);

  @override
  State<CompareScreen> createState() => _ComparisonGameScreenState();
}

class _ComparisonGameScreenState extends State<CompareScreen> {
  String _selectedRegion = 'World';
  String _selectedQuestionType = 'Population';
  String _selectedDifficulty = 'Easy';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        leading: IconButton(
          icon: const Text('Back'),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade300, Colors.blue.shade600],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            _buildTitle('Region'),
            _buildRegionButtons(),
            _buildTitle('Question'),
            _buildQuestionTypeButtons(),
            _buildTitle('Difficulty'),
            _buildDifficultyButtons(),
            const Spacer(),
            _buildStartButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(text, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
    );
  }

  Widget _buildRegionButtons() {
    return Wrap(
      spacing: 10,
      children: ['World', 'Americas', 'Africa', 'Asia', 'Europe', 'Australia']
          .map((region) => _buildToggleButton(region, _selectedRegion, () {
                setState(() => _selectedRegion = region);
              }))
          .toList(),
    );
  }

  Widget _buildQuestionTypeButtons() {
    return Wrap(
      spacing: 10,
      children: ['Population', 'Surface Area']
          .map((type) => _buildToggleButton(type, _selectedQuestionType, () {
                setState(() => _selectedQuestionType = type);
              }))
          .toList(),
    );
  }

  Widget _buildDifficultyButtons() {
    return Wrap(
      spacing: 10,
      children: ['Easy', 'Normal', 'Hard']
          .map((difficulty) => _buildToggleButton(difficulty, _selectedDifficulty, () {
                setState(() => _selectedDifficulty = difficulty);
              }))
          .toList(),
    );
  }

  Widget _buildToggleButton(String text, String selected, VoidCallback onPressed) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: selected == text ? Colors.blue.shade800 : Colors.blue.shade400,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      onPressed: onPressed,
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 16)),
    );
  }

  Widget _buildStartButton(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
      ),
      onPressed: () {
        Navigator.pushNamed(context, '/comparisonPlay', arguments: {
          'region': _selectedRegion,
          'questionType': _selectedQuestionType,
          'difficulty': _selectedDifficulty,
        });
      },
      child: const Text('Start!', style: TextStyle(fontSize: 22, color: Colors.white)),
    );
  }
}
