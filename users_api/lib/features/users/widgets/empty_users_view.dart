import 'package:flutter/material.dart';

class EmptyUsersView extends StatelessWidget {
  const EmptyUsersView({
    required this.hasFilter,
    required this.onResetFilter,
    super.key,
  });

  final bool hasFilter;
  final VoidCallback onResetFilter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.people_outline, size: 48),
            const SizedBox(height: 12),
            Text(
              hasFilter ? 'No users match this city' : 'No users found',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            if (hasFilter) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: onResetFilter,
                child: const Text('Show all cities'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}