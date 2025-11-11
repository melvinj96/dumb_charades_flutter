class Movie {
  final String title;
  final String language;
  final String decade;
  final String difficulty;
  String? posterUrl; // will be filled by API
  final List<String> cast;

  Movie({
    required this.title, 
    required this.language, 
    required this.decade,
    required this.difficulty,
    this.posterUrl,
    required this.cast,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      title: json['title'],
      language: json['language'],
      decade: json['decade'],
      difficulty: json['difficulty'],
      cast: List<String>.from(json['cast'] ?? []),
    );
  }
}