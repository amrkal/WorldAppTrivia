import 'package:flutter/material.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar with the title
      appBar: AppBar(
        title: const Text('🌍 Choose Game Mode'),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
      ),
      // Gradient background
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
        // Main content
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1) Quiz Game
              _buildGameCard(
                title: "🎯 Quiz Game",
                description: "Guess flags, capitals, or country names!",
                icon: Icons.flag,
                color: Colors.green,
                onTap: () => Navigator.pushNamed(context, '/home'),
              ),
              const SizedBox(height: 30),

              // 2) Compare Game
              _buildGameCard(
                title: "📊 Compare Game",
                description: "Compare country population & size!",
                icon: Icons.compare_arrows,
                color: Colors.orange,
                onTap: () => Navigator.pushNamed(context, '/compare'),
              ),
              const SizedBox(height: 30),

              // 3) Write Quiz
              _buildGameCard(
                title: "✍️ Write Quiz",
                description: "Type the correct answers before time runs out!",
                icon: Icons.edit,
                color: Colors.blue,
                onTap: () => Navigator.pushNamed(context, '/write_quiz'),
              ),
              const SizedBox(height: 30),

              // 4) Write Race
              _buildGameCard(
                title: "🏁 Write Race",
                description: "Race to type the correct answers quickly!",
                icon: Icons.directions_run,
                color: Colors.red,
                onTap: () => Navigator.pushNamed(context, '/write_race'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(color: Colors.black26, blurRadius: 6, spreadRadius: 2),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Game Title
                  Text(
                    title,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
                  ),
                  const SizedBox(height: 8),
                  // Short Description
                  Text(
                    description,
                    style: const TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
