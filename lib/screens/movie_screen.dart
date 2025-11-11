import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../models/game_settings.dart';
import '../services/movie_service.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';

class MovieScreen extends StatefulWidget {
  @override
  _MovieScreenState createState() => _MovieScreenState();
}

class _MovieScreenState extends State<MovieScreen> {
  bool revealed = false;
  bool isLoading = true;
  bool timerStarted = false;
  bool timeUp = false;
  late Movie currentMovie;
  late List<String> selectedLanguages;
  late List<String> selectedDecades;
  late List<String> selectedDifficulties;
  String? posterUrl;
  int timerSeconds = 0;
  int currentTime = 0;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    final GameSettings settings = ModalRoute.of(context)!.settings.arguments as GameSettings;

    selectedLanguages = settings.selectedLanguages;
    selectedDecades = settings.selectedDecades;
    selectedDifficulties = settings.selectedDifficulties;
    timerSeconds = settings.timerSeconds;
    currentTime = timerSeconds;

    _loadMovieAndPoster();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _playAlarm() async {
    try {
      // Vibrate the device
      HapticFeedback.heavyImpact();
      
      // Additional vibration pattern for alarm effect
      Timer.periodic(Duration(milliseconds: 500), (timer) {
        if (timeUp) {
          HapticFeedback.heavyImpact();
        } else {
          timer.cancel();
        }
      });
    } catch (e) {
      print('Error with alarm: $e');
    }
  }

  void _startTimer() {
    if (timerSeconds > 0 && !timerStarted) {
      setState(() {
        timerStarted = true;
        timeUp = false;
      });
      
      _timer = Timer.periodic(Duration(seconds: 1), (timer) {
        setState(() {
          if (currentTime > 0) {
            currentTime--;
          } else {
            timer.cancel();
            timerStarted = false;
            timeUp = true;
            _playAlarm(); // Play alarm when time runs out
            _showTimeUpDialog();
          }
        });
      });
    }
  }

  void _showTimeUpDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('⏰ Time\'s Up!'),
          content: Text('The time limit has been reached.'),
          backgroundColor: Colors.red[50],
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  timeUp = false;
                });
                Navigator.of(context).pop();
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      timerStarted = false;
      timeUp = false;
    });
  }

  String _formatTime(int seconds) {
    if (seconds <= 0) return 'Time\'s up!';
    int mins = seconds ~/ 60;
    int secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _loadMovieAndPoster() async {
    setState(() {
      isLoading = true;
      revealed = false;
      posterUrl = null;
      timerStarted = false;
      timeUp = false;
    });

    try {
    final movie = await MovieService.getRandomMovie(selectedLanguages, selectedDecades, selectedDifficulties);

    final url = await TmdbService.fetchPoster(movie.title, movie.language);
    print('Poster URL: $url');
    setState(() {
      currentMovie = movie;
      posterUrl = url;
      isLoading = false;
      revealed = true;
      currentTime = timerSeconds; // Reset timer for new movie
    });
    } catch (e) {
      print('Error: $e');
    }
  }

  void revealMovie() {
    setState(() {
      revealed = true;
    });
  }

  Future<void> nextMovie() async {
    _timer?.cancel(); // Stop current timer
    _loadMovieAndPoster();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('Act This Movie!')),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Act This Movie!'),
        backgroundColor: timeUp ? Colors.red : null,
        actions: [
          if (timerSeconds > 0)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                timerStarted ? _formatTime(currentTime) : 'Ready',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: timeUp ? Colors.white : 
                         (timerStarted && currentTime <= 10 ? Colors.red : const Color.fromARGB(255, 34, 26, 143)),
                ),
              ),
            ),
        ],
      ),
      body: Container(
        color: timeUp ? Colors.red[50] : null,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!revealed)
                GestureDetector(
                  onTap: revealMovie,
                  child: Container(
                    padding: EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Tap to Reveal Movie',
                      style: TextStyle(color: Colors.white, fontSize: 22),
                    ),
                  ),
                )
              else
                Column(
                  children: [
                     if (posterUrl != null)
                      Image.network(
                        posterUrl!,
                        height: 300,
                        fit: BoxFit.contain,
                      ),
                    SizedBox(height: 20),
                    Text(
                      currentMovie.title,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Difficulty: ${currentMovie.difficulty}',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Cast: ${currentMovie.cast.join(', ')}',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    SizedBox(height: 30),
                    if (!timerStarted)
                      ElevatedButton(
                        onPressed: nextMovie,
                        child: Text('Next Movie'),
                      ),
                    SizedBox(height: 10),
                    if (timerSeconds > 0 && !timerStarted)
                      ElevatedButton(
                        onPressed: _startTimer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        child: Text('Start Timer'),
                      ),
                    if (timerSeconds > 0 && timerStarted)
                      ElevatedButton(
                        onPressed: _stopTimer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: Text('Stop Timer'),
                      ),
                  ],
                )
            ],
          ),
        ),
      ),
    );
  }
}
