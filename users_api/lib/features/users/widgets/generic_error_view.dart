import 'package:flutter/material.dart';

class GenericErrorView extends StatelessWidget {
  const GenericErrorView({
    required this.onRetry,
    this.detail,
    super.key,
  });

  final String? detail;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bug_report_outlined, size: 48),
            const SizedBox(height: 12),
            const Text(
              'Unexpected response format',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            if (detail != null) ...[
              const SizedBox(height: 8),
              Text(detail ?? '', textAlign: TextAlign.center),
            ],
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