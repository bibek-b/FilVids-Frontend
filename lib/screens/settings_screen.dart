import 'package:flutter/material.dart';
import '../models/topic.dart';
import 'topic_selection_screen.dart';

class SettingsScreen extends StatelessWidget {
  final List<Topic> topics;

  const SettingsScreen({super.key, required this.topics});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.topic),
            title: const Text('Manage approved topics'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TopicSelectionScreen(topics: topics),
                ),
              );
            },
          ),
          // Basic preferences can be added here later.
        ],
      ),
    );
  }
}
