import 'package:flutter/material.dart';

class ServerErrorView extends StatelessWidget {
  const ServerErrorView({
    required this.status,
    required this.onRetry,
    super.key,
  });

  final int status;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(
              'Server error ($status)',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async => onRetry(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}