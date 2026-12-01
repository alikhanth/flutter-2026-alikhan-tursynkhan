import 'package:flutter/material.dart';

class UsersFilterBar extends StatelessWidget {
  const UsersFilterBar({
    required this.selectedCity,
    required this.visibleCount,
    required this.onClear,
    super.key,
  });

  final String selectedCity;
  final int visibleCount;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          Chip(
            avatar: const Icon(Icons.location_city, size: 16),
            label: Text('$selectedCity ($visibleCount)'),
            onDeleted: onClear,
          ),
        ],
      ),
    );
  }
}