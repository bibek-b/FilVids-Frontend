import 'package:flutter/material.dart';
import '../models/topic.dart';
import '../models/usage.dart';
import '../models/video.dart';
import '../services/api_services.dart';
import '../widgets/video_card.dart';
import 'video_screen.dart';

class SearchScreen extends StatefulWidget {
  final Topic topic;

  const SearchScreen({super.key, required this.topic});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ApiService _api = ApiService();
  final TextEditingController _queryController = TextEditingController();

  Usage? _usage;
  Video? _video;
  bool _isSearching = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUsage();
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _loadUsage() async {
    try {
      final usage = await _api.getUsage(widget.topic.id);
      setState(() => _usage = usage);
    } catch (e) {
      setState(() => _errorMessage = 'Could not load your daily usage.');
    }
  }

  Future<void> _search() async {
    final query = _queryController.text.trim();
    if (query.isEmpty) {
      setState(() => _errorMessage = 'Please enter what you want to learn.');
      return;
    }

    FocusScope.of(context).unfocus(); // hide keyboard

    setState(() {
      _isSearching = true;
      _errorMessage = null;
      _video = null;
    });

    try {
      final result = await _api.search(widget.topic.id, query);
      setState(() {
        _video = result.video;
        _usage = result.usage;
        _isSearching = false;
      });
    } on ApiException catch (e) {
      // The limit may have changed, so refresh the usage numbers.
      final usage = await _api.getUsage(widget.topic.id);
      setState(() {
        _usage = usage;
        _errorMessage = _messageForCode(e.code);
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
        _isSearching = false;
      });
    }
  }

  String _messageForCode(String code) {
    switch (code) {
      case 'DAILY_LIMIT_REACHED':
        return 'You have used all ${_usage?.limit ?? 3} searches for this topic today. Come back tomorrow.';
      case 'TOPIC_NOT_ALLOWED':
        return 'That search is not allowed for this topic.';
      case 'NO_ELIGIBLE_VIDEO':
        return 'No suitable video was found. Try different words.';
      case 'INVALID_SEARCH':
        return 'Please enter a valid search.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  void _openVideo() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VideoScreen(video: _video!)),
    );
  }

  bool get _limitReached => _usage != null && _usage!.remaining <= 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.topic.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildUsageText(),
          const SizedBox(height: 16),
          TextField(
            controller: _queryController,
            enabled: !_limitReached,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _isSearching || _limitReached ? null : _search(),
            decoration: InputDecoration(
              labelText: 'What do you want to learn?',
              hintText: 'e.g. beginner fingerstyle guitar',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: (_isSearching || _limitReached) ? null : _search,
            child: const Text('Search'),
          ),
          const SizedBox(height: 24),
          _buildResultArea(),
        ],
      ),
    );
  }

  Widget _buildUsageText() {
    if (_usage == null) {
      return const Text('Loading daily usage...');
    }
    return Text(
      'Searches left today: ${_usage!.remaining} of ${_usage!.limit}',
      style: Theme.of(context).textTheme.titleMedium,
    );
  }

  Widget _buildResultArea() {
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Text(
        _errorMessage!,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      );
    }

    if (_video != null) {
      return VideoCard(video: _video!, onPlay: _openVideo);
    }

    return const SizedBox.shrink();
  }
}