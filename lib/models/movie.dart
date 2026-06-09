class Movie {
  final String id;
  final String title;
  final String language;
  final int? releaseYear;
  final String decade;
  final String difficulty;
  final bool isKidsFriendly;
  final String? cachedPosterUrl;
  final List<String> cast;

  Movie({
    required this.id,
    required this.title,
    required this.language,
    this.releaseYear,
    required this.decade,
    required this.difficulty,
    this.isKidsFriendly = false,
    this.cachedPosterUrl,
    required this.cast,
  });

  bool get hasCast => cast.isNotEmpty;

  bool get isEmptyResult =>
      id.isEmpty || title.startsWith('No movie found');

  factory Movie.fromJson(Map<String, dynamic> json, {int? index}) {
    final title = json['title'] as String? ?? '';
    final language = _normalizeLanguage(json['language'] as String?);
    return Movie(
      id: json['id'] as String? ?? 'movie_${index ?? title.hashCode}',
      title: title,
      language: language,
      releaseYear: json['release_year'] as int? ?? json['releaseYear'] as int?,
      decade: json['decade'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? '',
      isKidsFriendly: json['is_kids_friendly'] as bool? ??
          json['isKidsFriendly'] as bool? ??
          language == 'Disney/Kids',
      cachedPosterUrl:
          json['poster_url'] as String? ?? json['posterUrl'] as String?,
      cast: List<String>.from(
        json['cast_hints'] ?? json['cast'] ?? [],
      ),
    );
  }

  static String _normalizeLanguage(String? lang) {
    if (lang == null || lang.isEmpty) return '';
    if (lang == 'Disney') return 'Disney/Kids';
    return lang;
  }
}
