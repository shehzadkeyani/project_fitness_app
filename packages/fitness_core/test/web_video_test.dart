import 'package:fitness_core/fitness_core.dart';
import 'package:test/test.dart';

void main() {
  const id = 'dQw4w9WgXcQ';

  test('YouTube addresses of every shape are the same video', () {
    for (final address in [
      'https://www.youtube.com/watch?v=$id&list=PL1&index=2',
      'https://youtu.be/$id?si=tracking',
      'youtube.com/watch?v=$id',
      ' https://m.youtube.com/watch?feature=share&v=$id ',
      'https://www.youtube.com/embed/$id',
      'https://www.youtube.com/live/$id?feature=share',
    ]) {
      final video = WebVideo.parse(address)!;
      expect(video.url, 'https://www.youtube.com/watch?v=$id');
      expect(video.playerPath, '/watch/youtube/$id');
      expect(video.tall, isFalse);
    }
    final short = WebVideo.parse('https://youtube.com/shorts/$id?si=x')!;
    expect(short.url, 'https://www.youtube.com/shorts/$id');
    expect(short.tall, isTrue);
  });

  test('a YouTube video can start later', () {
    for (final MapEntry(key: text, value: start) in {
      '90': 90,
      '90s': 90,
      '1m30s': 90,
      '1h': 3600,
      '0': null,
      'soon': null,
    }.entries) {
      final video = WebVideo.parse('https://youtu.be/$id?t=$text')!;
      expect(video.start, start, reason: text);
      // Reading what was stored gives the same video.
      expect(WebVideo.parse(video.url)!.playerPath, video.playerPath);
    }
  });

  test('a TikTok video loses its tracking', () {
    final video = WebVideo.parse(
      'https://www.tiktok.com/@coach.k/video/6718335390845095173?_r=1',
    )!;
    expect(
      video.url,
      'https://www.tiktok.com/@coach.k/video/6718335390845095173',
    );
    expect(video.playerPath, '/watch/tiktok/6718335390845095173');
    expect(video.tall, isTrue);
  });

  test('other pages are links only', () {
    for (final (address, place) in [
      ('https://www.instagram.com/reel/abc/', 'instagram.com'),
      ('https://vimeo.com/12345', 'vimeo.com'),
      ('https://www.youtube.com/@channel', 'youtube.com'),
      ('https://vm.tiktok.com/ZMabc/', 'vm.tiktok.com'),
      (
        'https://youtube.com.example.com/watch?v=$id',
        'youtube.com.example.com',
      ),
      ('https://www.youtube.com/watch?v="><script>', 'youtube.com'),
    ]) {
      final video = WebVideo.parse(address)!;
      expect(video.canEmbed, isFalse, reason: address);
      expect(video.embedded(true).embed, isFalse);
      expect(video.place, place);
    }
  });

  test('what is not a safe web address is refused', () {
    for (final address in [
      '',
      'squat',
      'http://youtu.be/$id',
      'javascript:alert(1)',
      'intent://x#Intent;end',
      'file:///etc/passwd',
      'https://localhost/x',
      'https://127.0.0.1/x',
      'https://user:pass@youtu.be/$id',
      'https://youtu.be:8443/$id',
      'https://youtu.be/%E0%A4%A',
      'https://a.com/${'x' * 500}',
    ]) {
      expect(WebVideo.parse(address), isNull, reason: address);
    }
  });

  test('an exercise keeps its web video', () {
    final plain = exerciseToJson(builtInExercises['bench-press']!);
    Exercise read(Object? web) =>
        exerciseFromJson({...plain, 'web_video': web});
    final good = {'url': 'https://www.youtube.com/watch?v=$id', 'embed': true};
    expect(exerciseToJson(read(good))['web_video'], good);
    expect(read(null).webVideo, isNull);
    // Written before there were web videos.
    expect(exerciseFromJson({...plain}..remove('web_video')).webVideo, isNull);
    for (final bad in [
      'https://youtu.be/$id',
      {'url': 'https://youtu.be/$id'},
      {'url': 'http://youtu.be/$id', 'embed': true},
      {'url': 'https://vimeo.com/1', 'embed': true},
    ]) {
      expect(
        () => read(bad),
        throwsA(
          isA<InvalidRecord>().having((e) => e.field, 'field', 'web_video'),
        ),
      );
    }
  });
}
