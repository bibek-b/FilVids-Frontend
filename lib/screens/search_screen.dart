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
  static const int _maxQueryLength = 100;
  final ApiService _api = ApiService();
  final TextEditingController _queryController = TextEditingController();

  // Usage state
  Usage? _usage;
  bool _isLoadingUsage = true;
  String? _usageError;

  // Search state
  Video? _video;
  bool _isSearching = false;
  String? _searchError;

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

  // ---------- usage ----------

  Future<void> _loadUsage() async {
    setState(() {
      _isLoadingUsage = true;
      _usageError = null;
    });

    try {
      final usage = await _api.getUsage(widget.topic.id);
      if (!mounted) return;
      setState(() {
        _usage = usage;
        _isLoadingUsage = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _usageError = e.userMessage;
        _isLoadingUsage = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _usageError = 'Could not load your daily usage.';
        _isLoadingUsage = false;
      });
    }
  }

  /// Refreshes usage after a failed search. Never throws.
  /// Returns true if the refresh worked.
  Future<bool> _refreshUsageQuietly() async {
    try {
      final usage = await _api.getUsage(widget.topic.id);
      if (!mounted) return false;
      setState(() {
        _usage = usage;
        _usageError = null;
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  bool get _limitReached => _usage != null && _usage!.remaining <= 0;

  // ---------- search ----------

  Future<void> _search() async {
    final query = _queryController.text.trim();
    if (query.isEmpty) {
      setState(() => _searchError = 'Please enter what you want to learn.');
      return;
    }
    if (query.length > _maxQueryLength) {
      setState(() {
        _searchError =
            'Please keep your search under $_maxQueryLength characters.';
      });
      return;
    }

    FocusScope.of(context).unfocus(); // hide keyboard

    setState(() {
      _isSearching = true;
      _searchError = null;
      _video = null;
    });

    try {
      final result = await _api.search(widget.topic.id, query);
      if (!mounted) return;
      setState(() {
        _video = result.video;
        _usage = result.usage; // numbers come from the backend only
        _usageError = null;
        _isSearching = false;
      });
    } on ApiException catch (e) {
      // The backend may have changed the numbers (for example, the limit
      // was reached), so ask it again.
      final refreshed = await _refreshUsageQuietly();
      if (!mounted) return;
      setState(() {
        // If the limit message is already shown under the counter,
        // don't repeat it here.
        _searchError =
            (e.code == 'DAILY_LIMIT_REACHED' && refreshed && _limitReached)
            ? null
            : e.userMessage;
        _isSearching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _searchError = 'Something went wrong. Please try again.';
        _isSearching = false;
      });
    }
  }

  void _openVideo() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VideoScreen(video: _video!)),
    );
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.topic.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildUsageArea(),
          const SizedBox(height: 16),
          TextField(
            controller: _queryController,
            enabled: !_limitReached,
            maxLength: _maxQueryLength,
            textInputAction: TextInputAction.search,
            onChanged: (_) {
              // Clear the old error as soon as the user edits the query.
              if (_searchError != null) {
                setState(() => _searchError = null);
              }
            },
            onSubmitted: (_) =>
                _isSearching || _limitReached ? null : _search(),
            decoration: const InputDecoration(
              labelText: 'What"s the reason you being here ?',
              hintText: '...',
              border: OutlineInputBorder(),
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

  Widget _buildUsageArea() {
    if (_isLoadingUsage) {
      return const Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Text('Loading daily usage...'),
        ],
      );
    }

    if (_usage == null) {
      // Loading failed and we have no numbers to show.
      return Row(
        children: [
          Expanded(
            child: Text(
              _usageError ?? 'Could not load your daily usage.',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
          TextButton(onPressed: _loadUsage, child: const Text('Retry')),
        ],
      );
    }

    final usage = _usage!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Searches left today: ${usage.remaining} of ${usage.limit}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (_limitReached) ...[
          const SizedBox(height: 8),
          Text(
            'You have used all ${usage.limit} searches for this topic today. '
            'Come back tomorrow.',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }

  Widget _buildResultArea() {
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_searchError != null) {
      return Text(
        _searchError!,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      );
    }

    if (_video != null) {
      return VideoCard(video: _video!, onPlay: _openVideo);
    }

    return const SizedBox.shrink();
  }
}
