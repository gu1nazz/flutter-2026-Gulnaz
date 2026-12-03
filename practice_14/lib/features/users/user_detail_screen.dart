import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'user.dart';
import 'widgets/copy_token_tile.dart';
import 'widgets/user_address_section.dart';
import 'widgets/user_company_tile.dart';
import 'widgets/user_contact_section.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({required this.user, super.key});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.badge),
            title: Text('@${user.username}'),
            subtitle: Text('id ${user.id}'),
          ),
          UserContactSection(user: user),
          const Divider(),
          UserAddressSection(address: user.address),
          const Divider(),
          UserCompanyTile(company: user.company),
          if (kDebugMode) ...[const Divider(), const CopyTokenTile()],
        ],
      ),
    );
  }
}
