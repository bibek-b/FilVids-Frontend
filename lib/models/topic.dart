class Topic {
  final String id;
  final String name;
  final String category;
  bool enabled;

  Topic({
    required this.id,
    required this.name,
    required this.category,
    required this.enabled,
  });

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      enabled: json['enabled'] as bool,
    );
  }
}
