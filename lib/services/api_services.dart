import '../config/app_config.dart';
import '../models/topic.dart';
import '../models/usage.dart';
import '../models/video.dart';

/// Thrown when the backend returns an error code such as DAILY_LIMIT_REACHED.
class ApiException implements Exception {
  final String code;

  ApiException(this.code);

  @override
  String toString() => 'ApiException($code)';
}

/// Result of a successful search: one video plus updated usage.
class SearchResult {
  final Video video;
  final Usage usage;

  SearchResult({required this.video, required this.usage});
}

class ApiService {
  // Mock only: remembers searches used per topic while the app is running.
  // "static" so every screen shares the same numbers. Removed in Phase 4.
  static final Map<String, int> _mockUsed = {};

  // Phase 2: mock data. Phase 4: replace with a real GET /api/topics call.
  Future<List<Topic>> getTopics() async {
    await Future.delayed(const Duration(milliseconds: 300));

    final mockJson = [
      {'id': 'guitar', 'name': 'Guitar', 'category': 'Music', 'enabled': true},
      {'id': 'music-theory', 'name': 'Music Theory', 'category': 'Music', 'enabled': true},
      {'id': 'music-production', 'name': 'Music Production', 'category': 'Music', 'enabled': false},
      {'id': 'mathematics', 'name': 'Mathematics', 'category': 'Education', 'enabled': true},
      {'id': 'science', 'name': 'Science', 'category': 'Education', 'enabled': true},
      {'id': 'programming', 'name': 'Programming', 'category': 'Education', 'enabled': true},
      {'id': 'software-engineering', 'name': 'Software Engineering', 'category': 'Technology', 'enabled': true},
      {'id': 'system-design', 'name': 'System Design', 'category': 'Technology', 'enabled': false},
    ];

    return mockJson.map((json) => Topic.fromJson(json)).toList();
  }

  // Phase 3: mock. Phase 4: replace with a real GET /api/usage call.
  Future<Usage> getUsage(String topicId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _buildMockUsage(topicId);
  }

  // Phase 3: mock. Phase 4: replace with a real POST /api/search call.
  Future<SearchResult> search(String topicId, String query) async {
    await Future.delayed(const Duration(seconds: 1));

    final cleanQuery = query.trim().toLowerCase();

    // These checks imitate the backend's error codes so we can test the UI.
    if (cleanQuery.isEmpty) throw ApiException('INVALID_SEARCH');
    if (_buildMockUsage(topicId).remaining <= 0) {
      throw ApiException('DAILY_LIMIT_REACHED');
    }
    if (cleanQuery.contains('movie')) throw ApiException('TOPIC_NOT_ALLOWED');
    if (cleanQuery.contains('xyz')) throw ApiException('NO_ELIGIBLE_VIDEO');

    _mockUsed[topicId] = (_mockUsed[topicId] ?? 0) + 1;

    final video = Video(
      videoId: 'dQw4w9WgXcQ',
      title: 'Mock result for "$query"',
      channelTitle: 'Example Channel',
      thumbnailUrl: '', // empty on purpose: the UI shows a placeholder icon
      duration: '10:25',
    );

    return SearchResult(video: video, usage: _buildMockUsage(topicId));
  }

  Usage _buildMockUsage(String topicId) {
    final used = _mockUsed[topicId] ?? 0;
    const limit = AppConfig.dailySearchLimit;
    return Usage(used: used, limit: limit, remaining: limit - used);
  }
}