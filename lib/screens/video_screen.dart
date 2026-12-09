import 'package:flutter/material.dart';
import '../models/video.dart';

class VideoScreen extends StatelessWidget {
  final Video video;

  const VideoScreen({super.key, required this.video});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Video')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const AspectRatio(
            aspectRatio: 16 / 9,
            child: ColoredBox(
              color: Colors.black12,
              child: Center(child: Text('YouTube player (Phase 5)')),
            ),
          ),
          const SizedBox(height: 16),
          Text(video.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(video.channelTitle),
          const SizedBox(height: 4),
          Text('Duration: ${video.duration}'),
        ],
      ),
    );
  }
}