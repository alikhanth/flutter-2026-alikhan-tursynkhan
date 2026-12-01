import 'package:flutter/material.dart';

import '../user.dart';

class UserTile extends StatelessWidget {
  const UserTile({
    required this.user,
    required this.onTap,
    super.key,
  });

  final User user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(child: Text('${user.id}')),
      title: Text(user.name),
      subtitle: Text('${user.email} •${user.address.city}'),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}