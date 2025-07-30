import 'package:flutter/material.dart';
import 'screens/menu_screen.dart';
import 'screens/home_screen.dart';
import 'screens/result_screen.dart';
import 'screens/scoreboard_screen.dart';
import 'screens/compare_screen.dart';
import 'screens/compare_play_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/write_quiz_screen.dart';
import 'screens/write_race_screen.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Country Games',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/menu',  // Load Menu first
    routes: {
      '/menu': (context) => const MenuScreen(),
      '/quiz': (context) => const QuizScreen(),
      '/compare': (context) => const CompareScreen(),
      '/comparisonPlay': (context) => const ComparisonPlayScreen(),
      '/result': (context) => const ResultScreen(),
      '/scoreboard': (context) => const ScoreboardScreen(),
      '/home': (context) => const HomeScreen(),
      '/write_quiz': (context) => const WriteQuizScreen(),
      '/write_race': (context) => const WriteRaceScreen(),
    },

    );
  }
}
