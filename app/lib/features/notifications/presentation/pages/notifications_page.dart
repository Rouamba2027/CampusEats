import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_widgets.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: const EmptyView(
        icon: Icons.notifications_none,
        title: 'Aucune notification',
        subtitle:
            'Vous recevrez une notification lorsque votre commande sera prête.',
      ),
      backgroundColor: AppColors.background,
    );
  }
}
