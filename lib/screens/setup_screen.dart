import 'package:flutter/material.dart';
import '../models/game_settings.dart';

class SetupScreen extends StatefulWidget {
  @override
  _SetupScreenState createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  List<String> selectedLanguages = [];
  List<String> selectedDecades = [];
  List<String> selectedDifficulties = [];
  double timerMinutes = 2.0; // Default 2 minutes

  final List<String> allLanguages = ['English','Hindi', 'Tamil', 'Telugu', 'Malayalam', 'Disney'];
  final List<String> allDecades = ['1980s', '1990s', '2000s', '2010s', '2020s'];
  final List<String> allDifficulties = ['Easy', 'Medium', 'Hard'];

  String _formatTime(double minutes) {
    if (minutes == 0) return 'No Time Limit';
    int totalSeconds = (minutes * 60).round();
    int mins = totalSeconds ~/ 60;
    int secs = totalSeconds % 60;
    if (mins > 0) {
      return secs > 0 ? '$mins min $secs sec' : '$mins min';
    } else {
      return '$secs sec';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Game Setup')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Select Languages'),
            Wrap(
              spacing: 5,
              children: allLanguages.map((lang) {
                return FilterChip(
                  label: Text(lang),
                  selected: selectedLanguages.contains(lang),
                  showCheckmark: false,
                  onSelected: (val) {
                    setState(() {
                      val ? selectedLanguages.add(lang) : selectedLanguages.remove(lang);
                      print('Selected languages: $selectedLanguages');
                    });
                  },
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            Text('Select Decades'),
            Wrap(
              spacing: 8.0,
              children: allDecades.map((lang) {
                return FilterChip(
                  label: Text(lang),
                  selected: selectedDecades.contains(lang),
                  showCheckmark: false,
                  onSelected: (val) {
                    setState(() {
                      val ? selectedDecades.add(lang) : selectedDecades.remove(lang);
                      print('Selected decades: $selectedDecades');
                    });
                  },
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            Text('Select Difficulty'),
            Wrap(
              spacing: 8.0,
              children: allDifficulties.map((lang) {
                return FilterChip(
                  label: Text(lang),
                  selected: selectedDifficulties.contains(lang),
                  showCheckmark: false,
                  onSelected: (val) {
                    setState(() {
                      val ? selectedDifficulties.add(lang) : selectedDifficulties.remove(lang);
                      print('Selected difficulty: $selectedDifficulties');
                    });
                  },
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            Text('Timer Duration: ${_formatTime(timerMinutes)}'),
            Slider(
              value: timerMinutes,
              min: 0.0,
              max: 10.0,
              divisions: 20, // 10 minutes / 0.5 minutes = 20 divisions
              label: _formatTime(timerMinutes),
              onChanged: (value) {
                setState(() {
                  timerMinutes = value;
                });
              },
            ),
            Text('0 min - 10 min (30 sec increments)'),
            Spacer(),
            ElevatedButton(
              onPressed: () {
                final settings = GameSettings(
                  selectedLanguages: selectedLanguages,
                  selectedDecades: selectedDecades,
                  selectedDifficulties: selectedDifficulties,
                  timerSeconds: (timerMinutes * 60).round(),
                );

                Navigator.pushNamed(
                  context,
                  '/movie',
                  arguments: settings,
                );
              },
              child: Text('Start Game'),
            ),
          ],
        ),
      ),
    );
  }
}