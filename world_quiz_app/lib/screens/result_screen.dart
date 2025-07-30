import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route == null || route.settings.arguments == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Results')),
        body: const Center(child: Text('No results to display.')),
      );
    }

    final args = route.settings.arguments as Map;
    final int score = args['score'] as int? ?? 0;
    final int total = args['total'] as int? ?? 0;
    final rawAttempts = args['attempts'];

    List<Map<String, dynamic>> attempts = [];
    if (rawAttempts is List) {
      attempts = rawAttempts.cast<Map<String, dynamic>>();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Results')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Score Display
            Text(
              '$score pts',
              style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.blueAccent),
            ),

            const SizedBox(height: 20),

            // Progress Bar with Labels
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$score', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Expanded(
                  child: LinearProgressIndicator(
                    value: total > 0 ? score / total : 0,
                    backgroundColor: Colors.grey.shade300,
                    color: Colors.green,
                    minHeight: 14,
                  ),
                ),
                Text('$total', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),

            const SizedBox(height: 30),

            // Headers
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Your Answer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                Text('Question', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                Text('Correct', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
              ],
            ),

            const Divider(height: 30, thickness: 2),

            // List of Attempts with Spacing and UI Fixes
            Expanded(
              child: ListView.builder(
                itemCount: attempts.length,
                itemBuilder: (context, index) {
                  final item = attempts[index];
                  final question = item['question'] ?? 'N/A';
                  final userAnswer = item['userAnswer'] ?? 'N/A';
                  final correctAnswer = item['correctAnswer'] ?? 'N/A';
                  final isCorrect = item['isCorrect'] == true;
                  final flagUrl = item['flag']; // Get flag URL if available

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: Colors.grey.shade300, blurRadius: 6, spreadRadius: 2),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Show the flag if available, else show the country name
                        if (flagUrl != null && flagUrl.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Image.network(
                              flagUrl,
                              height: 80,
                              width: 120,
                              fit: BoxFit.contain,
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              question,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ),

                        const SizedBox(height: 12),

                        // Guess vs Correct Answer Row with Icons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // User Guess
                            userAnswer.startsWith('http')
                                ? Image.network(userAnswer, height: 50, width: 80, fit: BoxFit.contain)
                                : Text(
                                    userAnswer,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isCorrect ? Colors.green : Colors.red,
                                    ),
                                  ),

                            // Correct/Wrong Icons
                            if (!isCorrect)
                              const Icon(Icons.close, color: Colors.red, size: 28)
                            else
                              const Icon(Icons.check, color: Colors.green, size: 28),

                            // Correct Answer
                            correctAnswer.startsWith('http')
                                ? Image.network(correctAnswer, height: 50, width: 80, fit: BoxFit.contain)
                                : Text(
                                    correctAnswer,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green, // Always green for correct answer
                                    ),
                                  ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // Buttons Row with Spacing
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton('Menu', Icons.menu, Colors.blue, () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                }),
                _buildActionButton('Play Again', Icons.refresh, Colors.green, () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                }),
              ],
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  // Styled Action Buttons
  Widget _buildActionButton(String text, IconData icon, Color color, VoidCallback onPressed) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white, size: 22),
      label: Text(text, style: const TextStyle(color: Colors.white, fontSize: 18)),
    );
  }
}
