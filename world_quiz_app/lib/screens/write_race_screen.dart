// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class WriteRaceScreen extends StatefulWidget {
  const WriteRaceScreen({Key? key}) : super(key: key);

  @override
  State<WriteRaceScreen> createState() => _WriteRaceScreenState();
}

class _WriteRaceScreenState extends State<WriteRaceScreen> {
  // --- UI flow states ---
  bool _showSetup = true;  // Show category setup or main game?
  bool _isPlaying = false; // Is the race active?
  bool _raceEnded = false; // Did time run out or user ended?
  bool _isPaused = false;  // For pause/resume toggle

  // --- Data sets / user picks ---
  String _selectedCategory = "Countries";
  

  List<String> _allItems = [];    // Items to type.
  final Set<String> _typedItems = {};  // Correctly typed items.
  final Set<String> _wrongItems = {};  // Wrongly typed answers.

  int _score = 0;          // Correct answers count.
  int _totalItems = 0;     // Set after category selection.r
  int _timeLeft = 60;      // For example, 60 seconds.
  int _finalScore = 0;     // Final score = _score + bonus (remaining time)
  Timer? _timer;

  final TextEditingController _textController = TextEditingController();

  // ----------------------------------------------------------
  //  BUILD
  // ----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Gradient background (red theme)
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red.shade100, Colors.red.shade300],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: _showSetup
              ? _buildSetupScreen()
              : (_raceEnded ? _buildResultsScreen() : _buildMainGameScreen()),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  //  SETUP SCREEN
  // ----------------------------------------------------------
  Widget _buildSetupScreen() {
    return Column(
      children: [
        _buildBackButton(),
        const SizedBox(height: 10),
        const Text(
          "Write Race",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        // Big Buttons for category selection
        _buildBigButton("Countries"),
        _buildBigButton("U.S. states"),
        const SizedBox(height: 20),
        const Text(
          "Countries by continent",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            _buildBigButton("Africa"),
            _buildBigButton("Asia"),
            _buildBigButton("North America"),
            _buildBigButton("South America"),
            _buildBigButton("Europe"),
            _buildBigButton("Australia"),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          "Countries by letter",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        _buildBigButton("Countries by letter"),
        const Spacer(),
        const SizedBox(height: 20),
      ],
    );
  }

  // A category button that triggers the game start.
  Widget _buildBigButton(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () => _selectCategory(label),
        child: Text(label, style: const TextStyle(fontSize: 18, color: Colors.white)),
      ),
    );
  }

  // When a category is selected, set up the data set and start the race.
void _selectCategory(String label) async {
  setState(() {
    _selectedCategory = label;
  });

  await _fetchAllCountries(); // Fetch dynamically from backend

  setState(() {
    _typedItems.clear();
    _wrongItems.clear();
    _score = 0;
    _timeLeft = 60; // Reset time
    _showSetup = false;
    _isPlaying = true;
    _raceEnded = false;
    _isPaused = false;
  });

  _startTimer(); // Start race timer
}


  // Fetch all countries from the backend endpoint '/countries'
Future<void> _fetchAllCountries() async {
  bool _isLoading;
  setState(() => _isLoading = true); // Show loading state

  try {
    // Construct API request based on selected category
    String endpoint = '/countries';
    Map<String, String> queryParams = {};

    if (_selectedCategory == "U.S. states") {
      queryParams['category'] = 'us_states';
    } else if (["Africa", "Asia", "North America", "South America", "Europe", "Australia"]
        .contains(_selectedCategory)) {
      queryParams['category'] = 'continent';
      queryParams['value'] = _selectedCategory; // e.g., "Africa"
    } else {
      queryParams['category'] = 'all_countries'; // Default: all countries
    }

    // Construct full URI
    final uri = Uri.http('10.0.2.2:5000', endpoint, queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is List) {
        setState(() {
          _allItems = List<String>.from(data);
          _totalItems = _allItems.length;  // ✅ Ensure _totalItems updates dynamically!
          _isLoading = false;
        });
      } else {
        throw Exception("Invalid response format");
      }
    } else {
      throw Exception("Error fetching countries: ${response.statusCode}");
    }
  } catch (e) {
    debugPrint("❌ Exception in _fetchAllCountries: $e");
    setState(() {
      _isLoading = false;
      _allItems = [];
      _totalItems = 0;  // ✅ Set to 0 on failure
    });
  }
}


  // ----------------------------------------------------------
  //  TIMER LOGIC
  // ----------------------------------------------------------
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        if (_timeLeft <= 0) {
          _endRace();
        } else {
          setState(() => _timeLeft--);
        }
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
  }

  void _endRace() {
    _timer?.cancel();
    // Calculate bonus: remaining seconds as bonus points
    int bonus = _timeLeft;
    _finalScore = _score + bonus;
    setState(() {
      _isPlaying = false;
      _raceEnded = true;
    });
  }

  // ----------------------------------------------------------
  //  MAIN GAME SCREEN
  // ----------------------------------------------------------
  Widget _buildMainGameScreen() {
    return Column(
      children: [
        const SizedBox(height: 10),
        _buildTopBar(),
        const SizedBox(height: 20),
        // Display category as prompt
        Text(
          _selectedCategory,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        // Input Field
        _buildTextInput(),
        // Two side-by-side lists: Correct (left) and Wrong (right)
        Expanded(child: _buildTypedItemsLists()),
        // Bottom buttons: Pause and End
        _buildBottomButtons(),
        const SizedBox(height: 10),
      ],
    );
  }

  // ----------------------------------------------------------
  //  TOP BAR: Stats, Progress, Timer
  // ----------------------------------------------------------
Widget _buildTopBar() {
  final double pct = (_totalItems > 0) ? (_score / _totalItems) : 0;
  return Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("${(pct * 100).toStringAsFixed(0)} %", style: const TextStyle(fontSize: 16)),
          Text("$_score/$_totalItems", style: const TextStyle(fontSize: 16)),  // ✅ Ensures _score updates
        ],
      ),
      LinearProgressIndicator(value: pct, minHeight: 8, backgroundColor: Colors.grey.shade300),
      const SizedBox(height: 10),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _formatTime(_timeLeft),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ],
  );
}


  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return "${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }

  // ----------------------------------------------------------
  //  TEXT INPUT
  // ----------------------------------------------------------
  Widget _buildTextInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "Type your answer...",
                border: OutlineInputBorder(),
              ),
              onSubmitted: (val) => _submitAnswer(val),
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: () => _submitAnswer(_textController.text),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("go", style: TextStyle(color: Colors.white, fontSize: 18)),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  //  SUBMIT ANSWER
  // ----------------------------------------------------------
void _submitAnswer(String userText) {
  if (!_isPlaying || userText.trim().isEmpty) return;

  final typed = userText.trim();
  final typedLower = typed.toLowerCase();
  bool found = false;

  for (var item in _allItems) {
    if (item.toLowerCase() == typedLower && !_typedItems.contains(item)) {
      
      // **Ensure the correct category**
      if (_selectedCategory == "Countries" && !_isUSState(typed)) {
        setState(() {
          _typedItems.add(item);
          _score = _typedItems.length;
        });
        found = true;
      } else if (_selectedCategory == "U.S. states" && _isUSState(typed)) {
        setState(() {
          _typedItems.add(item);
          _score = _typedItems.length;
        });
        found = true;
      }

      break;
    }
  }

  if (!found) {
    // If it's incorrect or from the wrong category, add to wrong answers
    setState(() {
      _wrongItems.add(typed);
    });
  }

  _textController.clear();

  // End race only if all items are typed
  if (_score == _totalItems && _totalItems > 0) {
    _endRace();
  }
}

// Helper function to check if a word is a U.S. state
bool _isUSState(String name) {
  const List<String> usStates = [
    "Alabama", "Alaska", "Arizona", "Arkansas", "California", "Colorado", "Connecticut", "Delaware", 
    "Florida", "Georgia", "Hawaii", "Idaho", "Illinois", "Indiana", "Iowa", "Kansas", "Kentucky", 
    "Louisiana", "Maine", "Maryland", "Massachusetts", "Michigan", "Minnesota", "Mississippi", 
    "Missouri", "Montana", "Nebraska", "Nevada", "New Hampshire", "New Jersey", "New Mexico", 
    "New York", "North Carolina", "North Dakota", "Ohio", "Oklahoma", "Oregon", "Pennsylvania", 
    "Rhode Island", "South Carolina", "South Dakota", "Tennessee", "Texas", "Utah", "Vermont", 
    "Virginia", "Washington", "West Virginia", "Wisconsin", "Wyoming"
  ];
  
  return usStates.contains(name);
}

  // ----------------------------------------------------------
  //  TYPED ITEMS LISTS: Correct (left) and Wrong (right)
  // ----------------------------------------------------------
  Widget _buildTypedItemsLists() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // Correct answers column
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                // ignore: duplicate_ignore
                // ignore: deprecated_member_use
                color: Colors.white.withOpacity(0.4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  const Text("Correct", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _typedItems.map((item) {
                          return Chip(
                            label: Text(item),
                            backgroundColor: Colors.green.shade200,
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Wrong answers column
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(left: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  const Text("Wrong", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _wrongItems.map((item) {
                          return Chip(
                            label: Text(item),
                            backgroundColor: Colors.red.shade200,
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  //  BOTTOM BUTTONS: Pause and End
  // ----------------------------------------------------------
  Widget _buildBottomButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton(
          onPressed: _togglePause,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
          child: Text(_isPaused ? "Resume" : "Pause", style: const TextStyle(color: Colors.black)),
        ),
        const SizedBox(width: 20),
        ElevatedButton(
          onPressed: _endRace,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
          child: const Text("End", style: TextStyle(color: Colors.black)),
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  //  RESULTS SCREEN
  // ----------------------------------------------------------
  Widget _buildResultsScreen() {
    final missed = _allItems.where((item) => !_typedItems.contains(item)).toList()..sort();

    return Column(
      children: [
        const SizedBox(height: 20),
        _buildTopBar(), // Final stats
        const SizedBox(height: 20),
        const Text("What have you missed?",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: missed.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Text(
                  missed[index],
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        // Bottom buttons: Menu, Remove ads, Play again
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text("Menu", style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
            ElevatedButton(
              onPressed: () {
                // Remove ads functionality (if implemented)
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text("Remove ads", style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _showSetup = true;
                  _raceEnded = false;
                  _typedItems.clear();
                  _wrongItems.clear();
                });
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text("Play again", style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ----------------------------------------------------------
  //  BACK BUTTON (for setup screen)
  // ----------------------------------------------------------
  Widget _buildBackButton() {
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () => Navigator.pop(context),
          child: const Text("Back", style: TextStyle(fontSize: 18, color: Colors.black)),
        ),
      ),
    );
  }
}
