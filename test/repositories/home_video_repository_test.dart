import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:youtube_clone/repositories/home_video_repository.dart';

void main() {
  test('maps one Archive item to matching thumbnail and MP4 source', () async {
    final client = MockClient((request) async {
      if (request.url.path == '/advancedsearch.php') {
        return http.Response(
          jsonEncode({
            'response': {
              'docs': [
                {
                  'identifier': 'flutter-demo',
                  'title': 'Flutter Demo thật',
                  'creator': 'Khoa Nguyễn',
                  'downloads': 1234,
                  'date': '2026-07-22',
                },
              ],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.url.path == '/metadata/flutter-demo') {
        return http.Response(
          jsonEncode({
            'metadata': {
              'title': 'Flutter Demo thật',
              'creator': 'Khoa Nguyễn',
              'date': '2026-07-22',
            },
            'files': [
              {
                'name': 'flutter demo.mp4',
                'format': 'h.264 IA',
                'source': 'derivative',
                'size': '2048000',
                'length': '92.4',
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('Not found', 404);
    });
    final repository = HomeVideoRepository(client: client);

    final videos = await repository.fetchVideos();

    expect(videos, hasLength(1));
    expect(videos.single.title, 'Flutter Demo thật');
    expect(
      videos.single.thumbnailUrl,
      'https://archive.org/services/img/flutter-demo',
    );
    expect(
      videos.single.videoUrl,
      'https://archive.org/download/flutter-demo/flutter%20demo.mp4',
    );
    expect(videos.single.duration, const Duration(seconds: 92));

    final recovered = await repository.fetchVideoById('archive-flutter-demo');
    expect(recovered?.id, 'archive-flutter-demo');
    expect(
      recovered?.videoUrl,
      'https://archive.org/download/flutter-demo/flutter%20demo.mp4',
    );
  });
}
