import 'package:flutter/material.dart';

class TopicSelectionScreen extends StatelessWidget {
  const TopicSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Topics')),
      body: const Center(child: Text('Topic Selection (Phase 2)')),
    );
  }
}