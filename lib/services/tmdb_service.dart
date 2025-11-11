// services/tmdb_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class TmdbService {
  static const _apiKey = '059038c2d6b44414e58f26377a2a9829';
  static const _searchUrl =
      'https://api.themoviedb.org/3/search/movie';

  static Future<String?> fetchPoster(String title, String language) async {
    print('Fetching poster for: $title, $language');
    String languageCode = ''; // default value
    switch (language) {
      case 'Hindi':
        languageCode = 'hi';
        break;
      case 'Telugu':
        languageCode = 'te';
        break;
      case 'Malayalam':
        languageCode = 'ml';
        break;
      case 'Tamil':
        languageCode = 'ta';
        break;
      default:
    }
    
    final uri = Uri.parse('$_searchUrl?query=${Uri.encodeComponent(title)}&api_key=$_apiKey');
    print('URI: $uri');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      print('Response: ${res.body}');
      final json = jsonDecode(utf8.decode(res.bodyBytes));
      print('JSON: $json');
      
      final results = json['results'];
      print('Results: $results');
      
      // Find the result with matching original_language
      final matchingResult = languageCode.isEmpty ? results[0] : results.firstWhere(
        (result) => result['original_language'] == languageCode,
        orElse: () => results.isNotEmpty ? results[0] : null,
      ); 
      
      if (matchingResult != null && matchingResult['poster_path'] != null) {
        print('Found matching result: ${matchingResult['title']} (${matchingResult['original_language']})');
        print('poster: ${matchingResult['poster_path']}');
        return 'https://image.tmdb.org/t/p/w500${matchingResult['poster_path']}';
      }
    }
    print('No poster found');
    return null;
  }
}
