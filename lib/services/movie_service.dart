import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import '../models/movie.dart';

class MovieService {
  static final List<Movie> _allMovies = [];
  static String? _lastPickedId;
  static final Set<String> _sessionGuessedIds = {};
  static final Random _random = Random();

  static Future<void> loadMovies() async {
    if (_allMovies.isNotEmpty) return;

    try {
      final jsonString =
          await rootBundle.loadString('assets/data/movies.json');
      final jsonList = json.decode(jsonString) as List<dynamic>;
      for (var i = 0; i < jsonList.length; i++) {
        _allMovies.add(
          Movie.fromJson(jsonList[i] as Map<String, dynamic>, index: i),
        );
      }
    } catch (e) {
      _allMovies.addAll([
        Movie(
          id: 'fallback_1',
          title: '3 Idiots',
          language: 'Hindi',
          decade: '2000s',
          difficulty: 'Easy',
          cast: ['Aamir Khan', 'R. Madhavan', 'Sharman Joshi'],
        ),
      ]);
    }
  }

  static List<Movie> getFilteredMovies(
    List<String> languages,
    List<String> decades,
    List<String> difficulties,
  ) {
    return _allMovies.where((movie) {
      return languages.contains(movie.language) &&
          (decades.isEmpty || decades.contains(movie.decade)) &&
          (difficulties.isEmpty || difficulties.contains(movie.difficulty));
    }).toList();
  }

  static List<Movie> _moviesExcluding(
    List<Movie> movies,
    Set<String> exclusions,
  ) {
    if (exclusions.isEmpty) return movies;
    return movies.where((m) => !exclusions.contains(m.id)).toList();
  }

  /// Records a correctly guessed movie for the active game session.
  static void markGuessed(String movieId) {
    if (movieId.isEmpty) return;
    _sessionGuessedIds.add(movieId);
  }

  static Future<Movie?> pickRandomMovie({
    required List<String> languages,
    required List<String> decades,
    required List<String> difficulties,
    String? excludeId,
    Iterable<String>? excludeIds,
  }) async {
    await loadMovies();

    final filtered = getFilteredMovies(languages, decades, difficulties);
    if (filtered.isEmpty) return null;

    final baseExclusions = <String>{
      ...?excludeIds,
      if (excludeId != null) excludeId,
    };

    var candidates = _moviesExcluding(
      filtered,
      {...baseExclusions, ..._sessionGuessedIds},
    );

    // Fall back to previously guessed titles only when no other movies remain.
    if (candidates.isEmpty && _sessionGuessedIds.isNotEmpty) {
      candidates = _moviesExcluding(filtered, baseExclusions);
    }

    if (candidates.isEmpty) return null;

    return candidates[_random.nextInt(candidates.length)];
  }

  static Future<Movie> getRandomMovie(
    List<String> languages,
    List<String> decades,
    List<String> difficulties, {
    String? excludeId,
    Iterable<String>? excludeIds,
  }) async {
    final movie = await pickRandomMovie(
      languages: languages,
      decades: decades,
      difficulties: difficulties,
      excludeId: excludeId ?? _lastPickedId,
      excludeIds: excludeIds,
    );

    if (movie != null) {
      _lastPickedId = movie.id;
      return movie;
    }

    return Movie(
      id: '',
      title: 'No movie found for selected filters',
      language: '',
      decade: '',
      difficulty: '',
      cast: [],
    );
  }

  /// Picks a random movie from [pool], excluding any IDs in [excludeIds].
  static Movie? pickFromPool(
    List<Movie> pool, {
    Iterable<String>? excludeIds,
  }) {
    if (pool.isEmpty) return null;

    final exclusions = <String>{...?excludeIds};
    final available =
        pool.where((m) => !exclusions.contains(m.id)).toList();
    if (available.isEmpty) return null;

    return available[_random.nextInt(available.length)];
  }

  /// Returns the next movie in [pool] after [currentId], wrapping in skip order.
  static Movie? pickNextInOrder(
    List<Movie> pool, {
    String? currentId,
  }) {
    if (pool.isEmpty) return null;
    if (currentId == null) return pool.first;

    final idx = pool.indexWhere((m) => m.id == currentId);
    if (idx == -1) return pool.first;

    return pool[(idx + 1) % pool.length];
  }

  static void resetSession() {
    _lastPickedId = null;
    _sessionGuessedIds.clear();
  }
}
