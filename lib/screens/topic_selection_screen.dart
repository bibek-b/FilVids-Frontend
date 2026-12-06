import 'package:flutter/material.dart';
import '../models/topic.dart';

class TopicSelectionScreen extends StatefulWidget {
  final List<Topic> topics;

  const TopicSelectionScreen({super.key, required this.topics});

  @override
  State<TopicSelectionScreen> createState() => _TopicSelectionScreenState();
}

class _TopicSelectionScreenState extends State<TopicSelectionScreen> {
  List<String> _categories() {
    // Unique category names, keeping original order.
    return widget.topics.map((t) => t.category).toSet().toList();
  }

  void _toggleTopic(Topic topic, bool value) {
    setState(() {
      topic.enabled = value;
    });
    // Phase 4: call PUT /api/topics/:topicId here.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Approved Topics')),
      body: ListView(
        children: [
          for (final category in _categories()) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
              child: Text(
                category,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ...widget.topics
                .where((t) => t.category == category)
                .map(
                  (topic) => SwitchListTile(
                    title: Text(topic.name),
                    value: topic.enabled,
                    onChanged: (value) => _toggleTopic(topic, value),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}