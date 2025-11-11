import 'package:flutter/material.dart';
import 'services/movie_service.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/movie_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/howto_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MovieService.loadMovies(); // preload movie data
  runApp(DesiCharadesApp());
}

class DesiCharadesApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movie Charades',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/home': (context) => HomeScreen(),
        '/setup': (context) => SetupScreen(),
        '/movie': (context) => MovieScreen(),
      },
    );
  }
}