import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/movie.dart';

class MovieService {
  static List<Movie> _allMovies = [];

  static Future<void> loadMovies() async {
    if (_allMovies.isNotEmpty) return; // Already loaded
    
    try {
      final String jsonString = await rootBundle.loadString('lib/data/movies.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      
      _allMovies = jsonList.map((json) => Movie.fromJson(json)).toList();
      
      print('Loaded ${_allMovies.length} movies from JSON');
    } catch (e) {
      print('Error loading movies: $e');
      // Fallback to some basic movies if JSON loading fails
      _allMovies = [
        Movie(title: '3 Idiots', language: 'Hindi', decade: '2000s', difficulty: 'Easy', cast: ['Aamir Khan', 'R. Madhavan', 'Sharman Joshi']),
        Movie(title: 'Sholay', language: 'Hindi', decade: '1970s', difficulty: 'Easy', cast: ['Amitabh Bachchan', 'Dharmendra', 'Hema Malini']),
      ];
    }
  }

  static List<Movie> getFilteredMovies(List<String> languages, List<String> decades, List<String> difficulties) {
    print('Total movies: ${_allMovies.length}');
    print('Languages: $languages');
    print('Decades: $decades');
    print('Difficulties: $difficulties');
    
    return _allMovies.where((movie) =>
      (languages.contains(movie.language)) &&
      (decades.isEmpty || decades.contains(movie.decade)) &&
      (difficulties.isEmpty || difficulties.contains(movie.difficulty))
    ).toList();
  }

  static Future<Movie> getRandomMovie(List<String> languages, List<String> decades, List<String> difficulties) async {
    await loadMovies(); // Ensure movies are loaded
    
    final filtered = getFilteredMovies(languages, decades, difficulties);
    filtered.shuffle();
    
    if (filtered.isNotEmpty) {
      return filtered.first;
    } else {
      return Movie(
        title: 'No movie found for selected filters', 
        language: '', 
        decade: '', 
        difficulty: '',
        cast: []
      );
    }
  }
}