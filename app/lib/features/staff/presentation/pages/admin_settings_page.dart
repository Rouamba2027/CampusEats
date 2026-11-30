import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'admin_shell.dart';

class AdminSettingsPage extends StatelessWidget {
  const AdminSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          leading: AdminShell.menuButton(), title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _Section(
            title: 'Établissement',
            children: [
              _PlaceholderTile(
                icon: Icons.store_outlined,
                label: 'Informations du restaurant',
                value: 'Configuration backend requise',
              ),
              _PlaceholderTile(
                icon: Icons.access_time,
                label: 'Horaires d’ouverture',
                value: 'Configuration backend requise',
              ),
            ],
          ),
          const SizedBox(height: 16),
          const _Section(
            title: 'Commandes',
            children: [
              _PlaceholderTile(
                icon: Icons.notifications_outlined,
                label: 'Notifications',
                value: 'Gérées via Firebase/FCM',
              ),
              _PlaceholderTile(
                icon: Icons.payments_outlined,
                label: 'Paiement',
                value: 'À intégrer avec le backend cible',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.warningSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.warning.withOpacity(0.3)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: AppColors.warning),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Certains paramètres nécessitent des endpoints backend dédiés non disponibles dans le workspace actuel. Cette page sert de point d’intégration UX conforme à la maquette A21.',
                    style:
                        TextStyle(color: AppColors.textPrimary, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _PlaceholderTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _PlaceholderTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryDark),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(value),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Paramètre non disponible: endpoint backend requis.'),
          ),
        );
      },
    );
  }
}
