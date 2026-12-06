import 'package:flutter/material.dart';
import '../models/topic.dart';

class SearchScreen extends StatelessWidget {
  final Topic topic;

  const SearchScreen({super.key, required this.topic});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(topic.name)),
      body: Center(child: Text('Search for ${topic.name} (Phase 3)')),
    );
  }
}