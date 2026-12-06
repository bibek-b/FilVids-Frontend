import '../models/topic.dart';

class ApiService {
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
}