import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../settings/settings_model.dart';
import '../users_model.dart';
import 'generic_error_view.dart';
import 'loading_view.dart';
import 'message_view.dart';
import 'offline_view.dart';
import 'server_error_view.dart';
import 'users_content.dart';

/// Picks one view for the model's state.
class UsersBody extends StatelessWidget {
  const UsersBody({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    // Nullable: a widget test may pump the screen without SettingsModel.
    final city = context.watch<SettingsModel?>()?.city;
    if (m.loading) return const LoadingView();

    // Exhaustive: ApiException is sealed, so no default.
    return switch (m.error) {
      null => UsersContent(
          users: m.items,
          city: city,
          fromCache: m.fromCache,
          onRefresh: m.load,
        ),
      NoConnectionException() => OfflineView(onRetry: m.load),
      NotFoundException() || UnauthorizedException() => const MessageView(
          icon: Icons.block,
          title: 'Request rejected',
          subtitle: 'The server said no (4xx).',
        ),
      ServerException(:final status) =>
        ServerErrorView(status: status, onRetry: m.load),
      BadResponseException() => const GenericErrorView(),
    };
  }
}
