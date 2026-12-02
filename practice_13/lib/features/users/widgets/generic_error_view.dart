import 'package:flutter/material.dart';

import 'message_view.dart';

/// BadResponseException: a bug report, not a Retry.
class GenericErrorView extends StatelessWidget {
  const GenericErrorView({super.key});

  @override
  Widget build(BuildContext context) => const MessageView(
        icon: Icons.bug_report,
        title: 'Something went wrong',
        subtitle: 'Could not read the server response.',
      );
}
