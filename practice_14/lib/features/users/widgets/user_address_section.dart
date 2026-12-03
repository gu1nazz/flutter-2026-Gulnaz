import 'package:flutter/material.dart';

import '../user.dart';

class UserAddressSection extends StatelessWidget {
  const UserAddressSection({required this.address, super.key});

  final Address address;

  @override
  Widget build(BuildContext context) {
    final a = address;
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.home),
          title: Text('${a.street}, ${a.suite}'),
          subtitle: Text('${a.city} ${a.zipcode}'),
        ),
        ListTile(
          leading: const Icon(Icons.place),
          title: Text('lat ${a.geo.lat}, lng ${a.geo.lng}'),
        ),
      ],
    );
  }
}
