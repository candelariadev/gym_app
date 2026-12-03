import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/shared/presentation/widgets/exercise_youtube_player.dart';

void main() {
  group('youtubeVideoId', () {
    test('acepta las variantes soportadas de YouTube', () {
      expect(
        youtubeVideoId('https://www.youtube.com/watch?v=abcdefghijk'),
        'abcdefghijk',
      );
      expect(youtubeVideoId('https://youtu.be/abcdefghijk'), 'abcdefghijk');
      expect(
        youtubeVideoId('https://www.youtube.com/shorts/abcdefghijk'),
        'abcdefghijk',
      );
      expect(
        youtubeVideoId('https://www.youtube-nocookie.com/embed/abcdefghijk'),
        'abcdefghijk',
      );
    });

    test('rechaza hosts, protocolos e identificadores no válidos', () {
      expect(youtubeVideoId('http://youtu.be/abcdefghijk'), isNull);
      expect(youtubeVideoId('https://example.com/abcdefghijk'), isNull);
      expect(youtubeVideoId('https://youtu.be/short'), isNull);
    });
  });

  test('construye la miniatura oficial a partir del video', () {
    expect(
      youtubeThumbnailUrl('https://www.youtube.com/watch?v=abcdefghijk'),
      'https://i.ytimg.com/vi/abcdefghijk/hqdefault.jpg',
    );
    expect(youtubeThumbnailUrl('https://example.com/video'), isNull);
  });
}
