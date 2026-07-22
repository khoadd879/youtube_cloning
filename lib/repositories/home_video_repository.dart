import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:youtube_clone/data/video.dart';

/// Tải video thật từ Internet Archive. Metadata, thumbnail và file MP4 đều
/// cùng thuộc một item, nên card Home và màn hình chi tiết luôn khớp nhau.
class HomeVideoRepository {
  HomeVideoRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  /// Tải lại một video đã lưu trong playlist bằng ID ổn định của Archive.
  /// Hỗ trợ các playlist cũ vốn mới chỉ lưu `videoId`, chưa có snapshot.
  Future<Video?> fetchVideoById(String videoId) async {
    const prefix = 'archive-';
    if (!videoId.startsWith(prefix) || videoId.length == prefix.length) {
      return null;
    }
    return _loadVideo({
      'identifier': videoId.substring(prefix.length),
    }, kind: VideoKind.video);
  }

  Future<List<Video>> fetchVideos({
    int page = 1,
    int rows = 18,
    VideoKind kind = VideoKind.video,
  }) async {
    final searchUri = Uri.https('archive.org', '/advancedsearch.php', {
      'q': kind == VideoKind.shorts
          ? 'mediatype:movies AND collection:opensource_movies '
                'AND format:"h.264" AND subject:"Short films"'
          : 'mediatype:movies AND collection:opensource_movies '
                'AND format:"h.264"',
      'fl[]': ['identifier', 'title', 'creator', 'downloads', 'date'],
      'sort[]': 'downloads desc',
      'rows': '$rows',
      'page': '$page',
      'output': 'json',
    });
    final response = await _client
        .get(searchUri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw HomeFeedException(
        'Không tải được danh sách video (${response.statusCode}).',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final responseData = body['response'] as Map<String, dynamic>?;
    final docs = responseData?['docs'] as List<dynamic>? ?? const [];
    final videos = await Future.wait([
      for (final doc in docs)
        _loadVideo(
          doc as Map<String, dynamic>,
          kind: kind,
        ).catchError((_) => null),
    ]);
    final playable = videos.whereType<Video>().toList();
    if (playable.isEmpty) {
      throw const HomeFeedException(
        'Nguồn mạng chưa trả về video MP4 phù hợp.',
      );
    }
    return playable;
  }

  Future<Video?> _loadVideo(
    Map<String, dynamic> searchDoc, {
    required VideoKind kind,
  }) async {
    final identifier = searchDoc['identifier'] as String?;
    if (identifier == null || identifier.isEmpty) return null;

    final metadataUri = Uri.https('archive.org', '/metadata/$identifier');
    final response = await _client
        .get(metadataUri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) return null;

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final metadata = json['metadata'] as Map<String, dynamic>? ?? const {};
    final files = json['files'] as List<dynamic>? ?? const [];
    final mp4 = _bestMp4File(files);
    if (mp4 == null) return null;

    final name = mp4['name'] as String?;
    if (name == null || name.isEmpty) return null;
    final duration = _durationFrom(mp4['length'] ?? metadata['runtime']);
    final title = _text(metadata['title'] ?? searchDoc['title']) ?? identifier;
    final creator =
        _text(metadata['creator'] ?? searchDoc['creator']) ??
        'Internet Archive';
    final publishedAt = _dateFrom(metadata['date'] ?? searchDoc['date']);
    final views = (searchDoc['downloads'] as num?)?.toInt() ?? 0;
    final topic = _topicFor('$title $creator');
    final encodedIdentifier = Uri.encodeComponent(identifier);
    final encodedName = Uri.encodeComponent(name);

    return Video(
      id: 'archive-$identifier',
      title: title,
      channelName: creator,
      thumbnailUrl: 'https://archive.org/services/img/$encodedIdentifier',
      channelAvatarUrl: 'https://archive.org/services/img/$encodedIdentifier',
      viewCount: views,
      publishedAt: publishedAt,
      duration: duration,
      kind: kind,
      topics: topic,
      videoUrl: 'https://archive.org/download/$encodedIdentifier/$encodedName',
    );
  }

  Map<String, dynamic>? _bestMp4File(List<dynamic> files) {
    final candidates = files.whereType<Map<String, dynamic>>().where((file) {
      final name = (file['name'] as String? ?? '').toLowerCase();
      final format = (file['format'] as String? ?? '').toLowerCase();
      final size = int.tryParse('${file['size'] ?? 0}') ?? 0;
      return name.endsWith('.mp4') &&
          (format.contains('h.264') || format == 'mpeg4') &&
          size > 0 &&
          size <= 120 * 1024 * 1024;
    }).toList();
    if (candidates.isEmpty) return null;
    candidates.sort((a, b) {
      final aDerivative = a['source'] == 'derivative' ? 0 : 1;
      final bDerivative = b['source'] == 'derivative' ? 0 : 1;
      if (aDerivative != bDerivative) return aDerivative - bDerivative;
      final aSize = int.tryParse('${a['size'] ?? 0}') ?? 0;
      final bSize = int.tryParse('${b['size'] ?? 0}') ?? 0;
      return aSize.compareTo(bSize);
    });
    return candidates.first;
  }

  String? _text(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is List && value.isNotEmpty) return _text(value.first);
    return null;
  }

  Duration _durationFrom(Object? value) {
    final seconds = double.tryParse('$value');
    if (seconds != null && seconds.isFinite && seconds > 0) {
      return Duration(seconds: seconds.round());
    }
    final parts = '$value'.split(':').map(int.tryParse).toList();
    if (parts.length == 3 && parts.every((part) => part != null)) {
      return Duration(hours: parts[0]!, minutes: parts[1]!, seconds: parts[2]!);
    }
    return Duration.zero;
  }

  DateTime _dateFrom(Object? value) {
    final text = _text(value);
    if (text == null) return DateTime.now();
    return DateTime.tryParse(text)?.toLocal() ?? DateTime.now();
  }

  Set<VideoTopic> _topicFor(String value) {
    final text = value.toLowerCase();
    if (text.contains('flutter') || text.contains('dart')) {
      return const {VideoTopic.flutter, VideoTopic.learning};
    }
    if (text.contains('music') || text.contains('song')) {
      return const {VideoTopic.music};
    }
    if (text.contains('sport') ||
        text.contains('football') ||
        text.contains('soccer') ||
        text.contains('basketball')) {
      return const {VideoTopic.sports};
    }
    if (text.contains('game')) return const {VideoTopic.gaming};
    if (text.contains('news')) return const {VideoTopic.news};
    if (text.contains('tutorial') ||
        text.contains('learn') ||
        text.contains('guide')) {
      return const {VideoTopic.learning};
    }
    return const {VideoTopic.mix};
  }
}

class HomeFeedException implements Exception {
  const HomeFeedException(this.message);

  final String message;

  @override
  String toString() => message;
}
