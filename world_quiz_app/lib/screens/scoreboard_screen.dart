// lib/screens/scoreboard_screen.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ScoreboardScreen extends StatefulWidget {
  const ScoreboardScreen({Key? key}) : super(key: key);

  @override
  State<ScoreboardScreen> createState() => _ScoreboardScreenState();
}

class _ScoreboardScreenState extends State<ScoreboardScreen> {
  // Existing dummy scores
  final List<Map<String, dynamic>> dummyScores = [
    {'name': 'Alice', 'score': 10},
    {'name': 'Bob', 'score': 8},
    {'name': 'Charlie', 'score': 7},
  ];

  // We'll store fetched scores here
  List<Map<String, dynamic>> _fetchedScores = [];
  bool _isLoading = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _fetchMongoScores();
  }

  Future<void> _fetchMongoScores() async {
    setState(() {
      _isLoading = true;
      _error = false;
    });

    try {
      // e.g. GET /scores from your Mongo-based server
      final uri = Uri.http('10.0.2.2:5000', '/scores');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // data might look like: { "scores": [ { "_id":..., "username":..., "score":... }, ... ] }
        final List<dynamic> scores = data["scores"] ?? [];
        _fetchedScores = scores.map((s) {
          return {
            "name": s["username"] ?? "Unknown",
            "score": s["score"] ?? 0,
          };
        }).toList();
      } else {
        _error = true;
      }
    } catch (e) {
      _error = true;
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Keep your structure but wrap in a gradient for "pro" UI
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade300, Colors.blue.shade600],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Scoreboard')),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error) {
      // If there's an error, fallback to dummy scores
      return ListView.builder(
        itemCount: dummyScores.length,
        itemBuilder: (context, index) {
          final entry = dummyScores[index];
          return ListTile(
            leading: Text('#${index + 1}',
                style: const TextStyle(color: Colors.white)),
            title: Text(
              entry['name'].toString(),
              style: const TextStyle(color: Colors.white),
            ),
            trailing: Text('Score: ${entry['score']}',
                style: const TextStyle(color: Colors.white)),
          );
        },
      );
    }

    // Otherwise, show fetched scores if not empty, fallback to dummy if empty
    final List<Map<String, dynamic>> displayScores =
        _fetchedScores.isEmpty ? dummyScores : _fetchedScores;

    return ListView.builder(
      itemCount: displayScores.length,
      itemBuilder: (context, index) {
        final entry = displayScores[index];
        final rank = index + 1;
        final name = entry["name"] ?? "Unknown";
        final score = entry["score"] ?? 0;

        return Card(
          color: Colors.blue.shade200,
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: ListTile(
            leading: Text('#$rank', style: const TextStyle(fontWeight: FontWeight.bold)),
            title: Text(name),
            trailing: Text('Score: $score'),
          ),
        );
      },
    );
  }
}
