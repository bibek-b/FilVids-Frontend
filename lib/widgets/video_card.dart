import 'package:flutter/material.dart';
import '../models/video.dart';

class VideoCard extends StatelessWidget {
  final Video video;
  final VoidCallback onPlay;

  const VideoCard({super.key, required this.video, required this.onPlay});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildThumbnail(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(video.channelTitle),
                const SizedBox(height: 4),
                Text('Duration: ${video.duration}'),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: onPlay,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Play'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnail() {
    const placeholder = ColoredBox(
      color: Colors.black12,
      child: Center(child: Icon(Icons.videocam, size: 48)),
    );

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: video.thumbnailUrl.isEmpty
          ? placeholder
          : Image.network(
              video.thumbnailUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
            ),
    );
  }
}
