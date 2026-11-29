import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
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
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Actualiser',
              onPressed: () => context.read<AdminCubit>().loadAll(),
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
        body: BlocConsumer<AdminCubit, AdminState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            }
          },
          builder: (context, state) {
            if (state.status == AdminStatus.loading && state.stats == null) {
              return const LoadingView(
                message: 'Chargement des données admin...',
              );
            }
            if (state.status == AdminStatus.error && state.stats == null) {
              return ErrorView(
                message: state.errorMessage ?? 'Erreur lors du chargement',
                onRetry: () => context.read<AdminCubit>().loadAll(),
              );
            }

            return TabBarView(
              children: [
                _overview(context, state),
                _menus(context, state),
                _slots(context, state),
                _staff(context, state),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _overview(BuildContext context, AdminState state) {
    final stats = state.stats;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.shopping_bag_outlined,
              color: Colors.green,
            ),
            title: const Text('Commandes du jour'),
            trailing: Text(
              '${stats?.todayOrdersCount ?? 0}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.monetization_on_outlined,
              color: Colors.amber,
            ),
            title: const Text('Chiffre d\'affaires estimé'),
            trailing: Text(
              CurrencyFormatter.formatFcfa(stats?.todayRevenue ?? 0),
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.schedule, color: Colors.blue),
            title: const Text('Créneaux actifs'),
            trailing: Text(
              '${stats?.activeSlotsCount ?? 0}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.people_outline, color: Colors.deepPurple),
            title: const Text('Membres du personnel'),
            trailing: Text(
              '${stats?.staffCount ?? 0}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _menus(BuildContext context, AdminState state) {
    if (state.menus.isEmpty) {
      return const EmptyView(
        icon: Icons.restaurant_menu,
        title: 'Aucun menu enregistré',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.menus.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final menu = state.menus[index];
        return Card(
          child: ListTile(
            title: Text('${menu.day} — ${menu.title}'),
            subtitle: Text('${menu.dishesCount} plat(s) au menu'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Chip(
                  label: Text(menu.isPublished ? 'Publié' : 'Brouillon'),
                  backgroundColor: menu.isPublished
                      ? Colors.green.shade50
                      : Colors.grey.shade100,
                ),
                IconButton(
                  icon: Icon(
                    menu.isPublished ? Icons.visibility : Icons.visibility_off,
                    color: menu.isPublished ? Colors.green : Colors.grey,
                  ),
                  tooltip: menu.isPublished ? 'Dépublier' : 'Publier',
                  onPressed: () =>
                      context.read<AdminCubit>().togglePublish(menu.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _slots(BuildContext context, AdminState state) {
    return Scaffold(
      body: state.slots.isEmpty
          ? const EmptyView(icon: Icons.schedule, title: 'Aucun créneau actif')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: state.slots.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final slot = state.slots[index];
                return Card(
                  child: ListTile(
                    title: Text(
                      slot.label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      'Réservés: ${slot.reserved} / Capacité: ${slot.capacity} (${slot.remaining} places restantes)',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Chip(
                          label: Text(slot.isFull ? 'Complet' : 'Ouvert'),
                          backgroundColor: slot.isFull
                              ? Colors.red.shade50
                              : Colors.green.shade50,
                        ),
                        IconButton(
                          icon: const Icon(Icons.block, color: Colors.red),
                          tooltip: 'Fermer ce créneau',
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Fermer le créneau'),
                                content: Text(
                                  'Voulez-vous fermer le créneau ${slot.label} ?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Annuler'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Fermer'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true && context.mounted) {
                              context.read<AdminCubit>().closeSlot(slot.id);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSlotDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau créneau'),
      ),
    );
  }

  Widget _staff(BuildContext context, AdminState state) {
    return Scaffold(
      body: state.staff.isEmpty
          ? const EmptyView(icon: Icons.people_outline, title: 'Aucun membre')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: state.staff.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final member = state.staff[index];
                final isAdmin = member.role.name == 'admin';
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isAdmin
                          ? Colors.amber.shade100
                          : Colors.blue.shade100,
                      child: Icon(
                        isAdmin ? Icons.admin_panel_settings : Icons.person,
                        color: isAdmin
                            ? Colors.amber.shade900
                            : Colors.blue.shade900,
                      ),
                    ),
                    title: Text(member.fullName),
                    subtitle: Text(
                      'Identifiant: ${member.identifier ?? member.email} • ${member.email}',
                    ),
                    trailing: Chip(
                      label: Text(isAdmin ? 'Admin' : 'Personnel'),
                      backgroundColor:
                          isAdmin ? Colors.amber.shade50 : Colors.blue.shade50,
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddStaffDialog(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter un membre'),
      ),
    );
  }

  void _showAddSlotDialog(BuildContext context) {
    final startController = TextEditingController(text: '15h00');
    final endController = TextEditingController(text: '16h00');
    final capController = TextEditingController(text: '30');
    final formKey = GlobalKey<FormState>();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajouter un créneau'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: startController,
                decoration: const InputDecoration(
                  labelText: 'Heure de début (ex: 15h00)',
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Requis' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: endController,
                decoration: const InputDecoration(
                  labelText: 'Heure de fin (ex: 16h00)',
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Requis' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: capController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Capacité'),
                validator: (v) =>
                    (int.tryParse(v ?? '') == null) ? 'Entrez un nombre' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              context.read<AdminCubit>().createSlot(
                    startTime: startController.text.trim(),
                    endTime: endController.text.trim(),
                    capacity: int.parse(capController.text.trim()),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }

  void _showAddStaffDialog(BuildContext context) {
    final nameController = TextEditingController();
    final idController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String role = 'staff';
    final formKey = GlobalKey<FormState>();

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Ajouter un membre'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nom complet'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Requis' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: idController,
                    decoration: const InputDecoration(
                      labelText: 'Identifiant (ex: STAFF002)',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Requis' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'E-mail (optionnel)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Mot de passe',
                    ),
                    validator: (v) =>
                        (v == null || v.length < 6) ? 'Min 6 caractères' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    decoration: const InputDecoration(labelText: 'Rôle'),
                    items: const [
                      DropdownMenuItem(
                        value: 'staff',
                        child: Text('Personnel (Staff)'),
                      ),
                      DropdownMenuItem(
                        value: 'admin',
                        child: Text('Administrateur'),
                      ),
                    ],
                    onChanged: (v) => setDialogState(() => role = v ?? 'staff'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final success = await context.read<AdminCubit>().addStaff(
                      fullName: nameController.text.trim(),
                      identifier: idController.text.trim(),
                      email: emailController.text.trim(),
                      password: passwordController.text,
                      role: role,
                    );
                if (success && ctx.mounted) {
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }
}
