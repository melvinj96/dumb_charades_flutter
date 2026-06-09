import 'package:dumb_charades/models/movie.dart';
import 'package:dumb_charades/services/movie_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MovieService', () {
    setUp(() async {
      await MovieService.loadMovies();
    });

    test('filters by language', () {
      final list = MovieService.getFilteredMovies(
        ['Hindi'],
        [],
        [],
      );
      expect(list.every((m) => m.language == 'Hindi'), isTrue);
      expect(list, isNotEmpty);
    });

    test('empty decades means all decades', () {
      final all = MovieService.getFilteredMovies(['English'], [], []);
      final filtered = MovieService.getFilteredMovies(
        ['English'],
        ['1990s'],
        [],
      );
      expect(filtered.length, lessThanOrEqualTo(all.length));
    });

    test('regenerate avoids same id when possible', () async {
      final langs = ['Hindi'];
      final first = await MovieService.getRandomMovie(langs, [], []);
      expect(first.isEmptyResult, isFalse);

      var sameCount = 0;
      for (var i = 0; i < 5; i++) {
        final next = await MovieService.getRandomMovie(
          langs,
          [],
          [],
          excludeId: first.id,
        );
        if (next.id == first.id) sameCount++;
      }
      final pool = MovieService.getFilteredMovies(langs, [], []);
      if (pool.length > 1) {
        expect(sameCount, 0);
      }
    });

    test('pickFromPool excludes current movie', () {
      final pool = <Movie>[
        Movie(
          id: 'a',
          title: 'A',
          language: 'Hindi',
          decade: '2000s',
          difficulty: 'Easy',
          cast: [],
        ),
        Movie(
          id: 'b',
          title: 'B',
          language: 'Hindi',
          decade: '2000s',
          difficulty: 'Easy',
          cast: [],
        ),
      ];

      final picked = MovieService.pickFromPool(pool, excludeIds: {'a'});
      expect(picked, isNotNull);
      expect(picked!.id, 'b');
    });

    test('pickNextInOrder cycles skipped movies in order', () {
      final pool = <Movie>[
        Movie(
          id: 'a',
          title: 'A',
          language: 'Hindi',
          decade: '2000s',
          difficulty: 'Easy',
          cast: [],
        ),
        Movie(
          id: 'b',
          title: 'B',
          language: 'Hindi',
          decade: '2000s',
          difficulty: 'Easy',
          cast: [],
        ),
        Movie(
          id: 'c',
          title: 'C',
          language: 'Hindi',
          decade: '2000s',
          difficulty: 'Easy',
          cast: [],
        ),
      ];

      expect(
        MovieService.pickNextInOrder(pool, currentId: 'a')!.id,
        'b',
      );
      expect(
        MovieService.pickNextInOrder(pool, currentId: 'c')!.id,
        'a',
      );
      expect(
        MovieService.pickNextInOrder(pool, currentId: 'unknown')!.id,
        'a',
      );
    });

    test('pickFromPool returns null when only excluded movie remains', () {
      final pool = <Movie>[
        Movie(
          id: 'a',
          title: 'A',
          language: 'Hindi',
          decade: '2000s',
          difficulty: 'Easy',
          cast: [],
        ),
      ];

      expect(MovieService.pickFromPool(pool, excludeIds: {'a'}), isNull);
    });

    test('Movie.fromJson normalizes Disney', () {
      final m = Movie.fromJson({
        'title': 'Frozen',
        'language': 'Disney',
        'decade': '2010s',
        'difficulty': 'Easy',
      });
      expect(m.language, 'Disney/Kids');
    });
  });
}
