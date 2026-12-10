import 'dart:async';
import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../models/video.dart';

class VideoScreen extends StatefulWidget {
  final Video video;

  const VideoScreen({super.key, required this.video});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  late YoutubePlayerController _controller;
  StreamSubscription<YoutubePlayerValue>? _subscription;
  bool _videoEnded = false;

  @override
  void initState() {
    super.initState();
    _controller = _createController();
  }

  YoutubePlayerController _createController() {
    final controller = YoutubePlayerController.fromVideoId(
      videoId: widget.video.videoId,
      autoPlay: false, // never autoplay
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true, // rel=0
      ),
    );

    _subscription = controller.listen((value) {
      if (value.playerState == PlayerState.ended && !_videoEnded) {
        setState(() => _videoEnded = true);
      }
    });

    return controller;
  }

  void _watchAgain() {
    // Start with a fresh player, so we never reuse one that was removed.
    _subscription?.cancel();
    _controller.close();
    setState(() {
      _controller = _createController();
      _videoEnded = false;
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // YoutubePlayerScaffold handles fullscreen for us.
    return YoutubePlayerScaffold(
      controller: _controller,
      aspectRatio: 16 / 9,
      builder: (context, player) {
        return Scaffold(
          appBar: AppBar(title: const Text('Video')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_videoEnded) _buildEndedPanel() else player,
              const SizedBox(height: 16),
              Text(
                widget.video.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(widget.video.channelTitle),
              const SizedBox(height: 4),
              Text('Duration: ${widget.video.duration}'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEndedPanel() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Card(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Video finished',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: _watchAgain,
                  child: const Text('Watch again'),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
