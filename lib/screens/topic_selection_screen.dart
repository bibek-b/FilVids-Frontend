import 'package:flutter/material.dart';
import '../models/topic.dart';
import '../services/api_services.dart';

class TopicSelectionScreen extends StatefulWidget {
  final List<Topic> topics;

  const TopicSelectionScreen({super.key, required this.topics});

  @override
  State<TopicSelectionScreen> createState() => _TopicSelectionScreenState();
}

class _TopicSelectionScreenState extends State<TopicSelectionScreen> {
  final ApiService _api = ApiService();

  // Topics whose switch is currently being saved.
  final Set<String> _savingIds = {};

  List<String> _categories() {
    // Unique category names, keeping original order.
    return widget.topics.map((t) => t.category).toSet().toList();
  }

  Future<void> _toggleTopic(Topic topic, bool value) async {
    setState(() => _savingIds.add(topic.id));

    try {
      final updated = await _api.updateTopic(topic.id, value);
      topic.enabled = updated.enabled; // trust the backend's answer
    } on ApiException catch (e) {
      _showMessage(e.userMessage);
    } catch (_) {
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _savingIds.remove(topic.id));
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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
                    // null disables the switch while saving
                    onChanged: _savingIds.contains(topic.id)
                        ? null
                        : (value) => _toggleTopic(topic, value),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}
