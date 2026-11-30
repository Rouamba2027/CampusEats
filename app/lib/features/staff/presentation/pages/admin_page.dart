import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';

import '../bloc/admin_cubit.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  @override
  void initState() {
    super.initState();
    context.read<AdminCubit>().loadAll();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Administration'),
          actions: [
            IconButton(icon: const Icon(Icons.logout), tooltip: 'Se déconnecter', onPressed: () => context.read<AuthCubit>().logout()),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [Tab(text: 'Vue d\'ensemble'), Tab(text: 'Menus'), Tab(text: 'Créneaux'), Tab(text: 'Personnel')],
          ),
        ),
        body: const TabBarView(children: [_Overview(), _Menus(), _Slots(), _Staff()]),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.45,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: const [
            _Kpi(label: 'Commandes aujourd\'hui', value: '40'),
            _Kpi(label: 'Recettes estimées', value: '68 500 F'),
            _Kpi(label: 'Étudiants inscrits', value: '412'),
            _Kpi(label: 'Plats actifs', value: '8'),
          ],
        ),
        const SizedBox(height: 20),
        Text('Alertes', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 18)),
        const SizedBox(height: 12),
        const Card(
          color: AppColors.errorSoft,
          child: Column(
            children: [
              _AlertRow(text: 'Créneau 11 h 30 complet'),
              Divider(height: 1),
              _AlertRow(text: 'Mangue fraîche : stock bas'),
            ],
          ),
        ),
      ],
    );
  }
}

class _Menus extends StatelessWidget {
  const _Menus();

  @override
  Widget build(BuildContext context) {
    final days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi'];
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: days.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => Card(
        child: ListTile(
          title: Text(days[index], style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: const Text('Gérer les plats du jour'),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}

class _Slots extends StatelessWidget {
  const _Slots();

  @override
  Widget build(BuildContext context) {
    final slots = ['11 h 30 – 12 h 00', '12 h 00 – 12 h 30', '12 h 30 – 13 h 00', '13 h 00 – 13 h 30'];
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: slots.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => Card(
        child: ListTile(
          title: Text(slots[index], style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: const Text('Capacité: 30 · Gérer la disponibilité'),
          trailing: const Icon(Icons.edit_outlined),
        ),
      ),
    );
  }
}

class _Staff extends StatelessWidget {
  const _Staff();

  @override
  Widget build(BuildContext context) {
    const staff = [('M. Koné', 'STAFF001', 'Staff'), ('Mme Traoré', 'ADMIN001', 'Admin')];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ...staff.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: AppColors.primarySoft, child: Text(s.$1.substring(0, 1), style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w800))),
                  title: Text(s.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${s.$2} · ${s.$3}'),
                ),
              ),
            )),
        const SizedBox(height: 8),
        ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.add), label: const Text('Ajouter un membre')),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  final String label;
  final String value;
  const _Kpi({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        ]),
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  final String text;
  const _AlertRow({required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(children: [Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600))), const Text('Voir', style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w800))]),
    );
  }
}
