class Usage {
  final int used;
  final int limit;
  final int remaining;

  Usage({required this.used, required this.limit, required this.remaining});

  factory Usage.fromJson(Map<String, dynamic> json) {
    return Usage(
      used: json['used'] as int,
      limit: json['limit'] as int,
      remaining: json['remaining'] as int,
    );
  }
}
