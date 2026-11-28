import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/bloc/auth_cubit.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Administration'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Se déconnecter',
              onPressed: () => context.read<AuthCubit>().logout(),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Vue d\'ensemble'),
              Tab(text: 'Menus'),
              Tab(text: 'Créneaux'),
              Tab(text: 'Personnel'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _overview(context),
            _menus(context),
            _slots(context),
            _staff(context),
          ],
        ),
      ),
    );
  }

  Widget _overview(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ListTile(leading: Icon(Icons.shopping_bag_outlined), title: Text('Commandes du jour'), trailing: Text('24')),
        ListTile(leading: Icon(Icons.euro_symbol), title: Text('Chiffre d\'affaires estimé'), trailing: Text('52 500 FCFA')),
        ListTile(leading: Icon(Icons.schedule), title: Text('Créneaux actifs'), trailing: Text('4')),
      ],
    );
  }

  Widget _menus(BuildContext context) {
    final days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi'];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: days.length,
      itemBuilder: (context, index) => Card(
        child: ListTile(
          title: Text(days[index]),
          subtitle: const Text('Gérer les plats du jour'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
      ),
    );
  }

  Widget _slots(BuildContext context) {
    final slots = ['11h00-12h00', '12h00-13h00', '13h00-14h00', '14h00-15h00'];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: slots.length,
      itemBuilder: (context, index) => Card(
        child: ListTile(
          title: Text(slots[index]),
          subtitle: const Text('Capacité: 30'),
          trailing: IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () {}),
        ),
      ),
    );
  }

  Widget _staff(BuildContext context) {
    const staff = [
      ('M. Koné', 'STAFF001'),
      ('Mme Traoré', 'ADMIN001'),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...staff.map((s) => Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(s.$1),
                subtitle: Text(s.$2),
              ),
            )),
        const SizedBox(height: 12),
        ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.add), label: const Text('Ajouter un membre')),
      ],
    );
  }
}
