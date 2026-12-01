import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.onRetry, super.key});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
      leading: const Icon(Icons.offline_bolt_outlined),
      content: const Text('Saved data · no connection · Retry'),
      actions: [
        TextButton(
          onPressed: () async => onRetry(),
          child: const Text('Retry'),
        ),
      ],
    );
  }
}