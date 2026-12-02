import 'package:flutter/material.dart';

import '../user.dart';
import '../user_detail_screen.dart';

/// One row of the list; a tap opens the details.
class UserTile extends StatelessWidget {
  const UserTile({required this.user, super.key});

  final User user;

  @override
  Widget build(BuildContext context) {
    final city = user.address.city;
    return ListTile(
      leading: CircleAvatar(child: Text('${user.id}')),
      title: Text(user.name),
      subtitle: Text(city.isEmpty ? user.email : '${user.email} · $city'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => UserDetailScreen(user: user),
        ),
      ),
    );
  }
}
