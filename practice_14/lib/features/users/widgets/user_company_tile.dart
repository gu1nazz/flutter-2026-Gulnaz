import 'package:flutter/material.dart';

import '../user.dart';

class UserCompanyTile extends StatelessWidget {
  const UserCompanyTile({required this.company, super.key});

  final Company company;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.business),
      title: Text(company.name),
      subtitle: Text('${company.catchPhrase}\n${company.bs}'),
      isThreeLine: true,
    );
  }
}
