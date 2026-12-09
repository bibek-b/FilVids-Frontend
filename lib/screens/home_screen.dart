import 'package:flutter/material.dart';
import '../models/topic.dart';
import '../services/api_services.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();

  List<Topic> _topics = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTopics();
  }

  Future<void> _loadTopics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final topics = await _api.getTopics();
      setState(() {
        _topics = topics;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e is ApiException
            ? e.userMessage
            : 'Something went wrong. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SettingsScreen(topics: _topics)),
    );
    // Topics may have been toggled, so rebuild the list.
    setState(() {});
  }

  void _openSearch(Topic topic) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SearchScreen(topic: topic)),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FocusTube'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _isLoading ? null : _openSettings,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadTopics, child: const Text('Retry')),
          ],
        ),
      );
    }

    final enabledTopics = _topics.where((t) => t.enabled).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(_greeting(), style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        const Text('What would you like to learn today?'),
        const SizedBox(height: 24),
        if (enabledTopics.isEmpty)
          const Text('No topics enabled. Open Settings to approve some.')
        else
          ...enabledTopics.map(
            (topic) => Card(
              child: ListTile(
                title: Text(topic.name),
                subtitle: Text(topic.category),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openSearch(topic),
              ),
            ),
          ),
      ],
    );
  }
}