import 'package:flutter/material.dart';

import '../user.dart';
import 'city_filter_row.dart';
import 'empty_state.dart';
import 'offline_banner.dart';
import 'user_list.dart';
import 'users_header.dart';

/// The loaded state: banner, header, filter row, then the list or empty.
class UsersContent extends StatelessWidget {
  const UsersContent({
    required this.users,
    required this.city,
    required this.fromCache,
    required this.onRefresh,
    super.key,
  });

  final List<User> users;
  final String? city;
  final bool fromCache;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final c = city;
    final visible = c == null
        ? users
        : [
            for (final u in users)
              if (u.address.city == c) u,
          ];

    return Column(
      children: [
        if (fromCache) OfflineBanner(onRetry: onRefresh),
        UsersHeader(count: visible.length),
        if (c != null) CityFilterRow(city: c),
        Expanded(
          child: visible.isEmpty
              ? EmptyState(city: c)
              : UserList(users: visible, onRefresh: onRefresh),
        ),
      ],
    );
  }
}
