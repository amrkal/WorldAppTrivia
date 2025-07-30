import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math';
import 'dart:async'; // ✅ Import to use Timer
import 'package:http/http.dart' as http;

class ComparisonPlayScreen extends StatefulWidget {
  const ComparisonPlayScreen({Key? key}) : super(key: key);

  @override
  State<ComparisonPlayScreen> createState() => _ComparisonPlayScreenState();
}

class _ComparisonPlayScreenState extends State<ComparisonPlayScreen> {
  late String _region;
  late String _questionType;
  int _score = 0;
  int _questionIndex = 0;
  int _timeRemaining = 15;
  bool _isLoading = true;
  bool _showAnswer = false;
  Map<String, dynamic>? _country1;
  Map<String, dynamic>? _country2;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    if (args == null) return;

    _region = args['region'];
    _questionType = args['questionType'];

    _fetchNewQuestion();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Fetches two random countries based on the selected region.
  Future<void> _fetchNewQuestion() async {
    setState(() => _isLoading = true);

    try {
      final response = await http.get(Uri.parse("https://restcountries.com/v3.1/all"));
      if (response.statusCode != 200) throw Exception("Failed to fetch countries");

      List<dynamic> allCountries = jsonDecode(response.body);

      // Filter countries based on the selected region
      if (_region != "World") {
        allCountries = allCountries.where((c) => c["region"] == _region).toList();
      }

      if (allCountries.length < 2) throw Exception("Not enough countries in this region");

      // Randomly pick two different countries
      final random = Random();
      _country1 = allCountries[random.nextInt(allCountries.length)];
      _country2 = allCountries[random.nextInt(allCountries.length)];

      // Ensure both countries are different
      while (_country1!["name"]["common"] == _country2!["name"]["common"]) {
        _country2 = allCountries[random.nextInt(allCountries.length)];
      }

      _startTimer();
    } catch (e) {
      debugPrint("Error fetching countries: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Starts the countdown timer.
  void _startTimer() {
    _timeRemaining = 15;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _timeRemaining--;
      });

      if (_timeRemaining <= 0) {
        timer.cancel();
        _showCorrectAnswer();
      }
    });
  }

  /// Reveals the correct answer when time runs out.
  void _showCorrectAnswer() {
    setState(() {
      _showAnswer = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (_questionIndex < 14) {
        setState(() {
          _questionIndex++;
          _showAnswer = false;
        });
        _fetchNewQuestion();
      } else {
        _endGame();
      }
    });
  }

  /// Handles user selection and checks the answer.
  void _submitAnswer(String selectedCountry) {
    if (_showAnswer) return;

    final value1 = (_country1 != null && _country1![_questionType == "Population" ? "population" : "area"] != null)
        ? _country1![_questionType == "Population" ? "population" : "area"]
        : 0;

    final value2 = (_country2 != null && _country2![_questionType == "Population" ? "population" : "area"] != null)
        ? _country2![_questionType == "Population" ? "population" : "area"]
        : 0;


    bool isCorrect = (selectedCountry == _country1?["name"]["common"] && value1 > value2) ||
        (selectedCountry == _country2?["name"]["common"] && value2 > value1);

    setState(() {
      _showAnswer = true;
      if (isCorrect) _score++;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (_questionIndex < 14) {
        setState(() {
          _questionIndex++;
          _showAnswer = false;
        });
        _fetchNewQuestion();
      } else {
        _endGame();
      }
    });
  }

  /// Ends the game and navigates to the results screen.
  void _endGame() {
    _timer?.cancel();
    Navigator.pushReplacementNamed(context, '/result', arguments: {
      'score': _score,
      'total': 15,
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final name1 = _country1 != null ? _country1!["name"]["common"] ?? "Unknown" : "Unknown";
    final name2 = _country2 != null ? _country2!["name"]["common"] ?? "Unknown" : "Unknown";
    final flag1 = _country1 != null ? _country1!["flags"]["png"] ?? "" : "";
    final flag2 = _country2 != null ? _country2!["flags"]["png"] ?? "" : "";

    final value1 = (_country1 != null)
        ? (_questionType == "Population"
            ? (_country1!["population"] ?? 0)
            : (_country1!["area"] ?? 0))
        : 0;

    final value2 = (_country2 != null)
        ? (_questionType == "Population"
            ? (_country2!["population"] ?? 0)
            : (_country2!["area"] ?? 0))
        : 0;


    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade300, Colors.blue.shade600],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const Spacer(),
              _buildQuestion(),
              const Spacer(),
              _buildCountryButtons(name1, flag1, value1, name2, flag2, value2),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildTextButton('Pause', () => Navigator.pop(context)),
        Column(
          children: [
            Text('$_score pts', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            Text('${_questionIndex + 1}/15', style: const TextStyle(fontSize: 18, color: Colors.white)),
          ],
        ),
        _buildTextButton('End', _endGame),
      ],
    );
  }

  Widget _buildQuestion() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        "Which has a bigger $_questionType?",
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }

  Widget _buildCountryButtons(String name1, String flag1, int value1, String name2, String flag2, int value2) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildCountryButton(name1, flag1, value1),
        const SizedBox(width: 20),
        _buildCountryButton(name2, flag2, value2),
      ],
    );
  }

  Widget _buildCountryButton(String name, String flag, int value) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueAccent,
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      onPressed: () => _submitAnswer(name),
      child: Column(
        children: [
          Image.network(flag, height: 50, width: 80, fit: BoxFit.contain),
          Text(name, style: const TextStyle(color: Colors.white, fontSize: 18)),
          if (_showAnswer) Text("($value)", style: const TextStyle(color: Colors.yellow, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildTextButton(String text, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      child: Text(text, style: const TextStyle(fontSize: 18, color: Colors.white)),
    );
  }
}
