import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../data/datasources/admin_remote_datasource.dart';
import '../bloc/admin_cubit.dart';
import 'admin_shell.dart';

class AdminMenuPublicationPage extends StatefulWidget {
  const AdminMenuPublicationPage({super.key});

  @override
  State<AdminMenuPublicationPage> createState() =>
      _AdminMenuPublicationPageState();
}

class _AdminMenuPublicationPageState extends State<AdminMenuPublicationPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AdminCubit>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: AdminShell.menuButton(),
        title: const Text('Publication des menus'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () => context.read<AdminCubit>().loadAll(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          if (state.status == AdminStatus.loading && state.menus.isEmpty) {
            return const LoadingView(message: 'Chargement des menus...');
          }
          if (state.status == AdminStatus.error && state.menus.isEmpty) {
            return ErrorView(
              message: state.errorMessage ?? 'Erreur de chargement',
              onRetry: () => context.read<AdminCubit>().loadAll(),
            );
          }
          final menus = [...state.menus]
            ..sort((a, b) => a.date.compareTo(b.date));
          return menus.isEmpty
              ? const EmptyView(
                  icon: Icons.menu_book_outlined,
                  title: 'Aucun menu pour le moment',
                  subtitle: 'Créez un menu et ajoutez-y vos plats.',
                )
              : RefreshIndicator(
                  onRefresh: () => context.read<AdminCubit>().loadAll(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                    itemCount: menus.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _menuCard(menus[index]),
                  ),
                );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createMenu,
        icon: const Icon(Icons.add),
        label: const Text('Créer un menu'),
      ),
    );
  }

  Widget _menuCard(AdminMenu menu) {
    final date = '${menu.date.day.toString().padLeft(2, '0')}/'
        '${menu.date.month.toString().padLeft(2, '0')}/${menu.date.year}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.restaurant_menu,
                  color: AppColors.primaryDark),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(menu.title,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('$date · ${menu.dishesCount} plat(s)'),
                  const SizedBox(height: 4),
                  Text(menu.isPublished ? 'Publié' : 'Brouillon'),
                ],
              ),
            ),
            Switch.adaptive(
              value: menu.isPublished,
              onChanged: (_) => context.read<AdminCubit>().togglePublish(menu.id),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createMenu() async {
    final cubit = context.read<AdminCubit>();
    if (cubit.state.dishes.isEmpty) await cubit.loadAll();
    if (!mounted) return;
    final dishes = cubit.state.dishes;
    if (dishes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajoutez d’abord des plats.')),
      );
      return;
    }

    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final selectedIds = <String>{};
    var date = DateTime.now();
    var publishNow = true;
    var saving = false;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Créer un menu'),
          content: SizedBox(
            width: 480,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Titre'),
                      validator: (value) => value == null || value.trim().isEmpty
                          ? 'Le titre est obligatoire'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descriptionController,
                      decoration:
                          const InputDecoration(labelText: 'Description'),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: date,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) setDialogState(() => date = picked);
                      },
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        'Date : ${date.day.toString().padLeft(2, '0')}/'
                        '${date.month.toString().padLeft(2, '0')}/${date.year}',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Plats à inclure',
                          style: Theme.of(context).textTheme.titleSmall),
                    ),
                    const SizedBox(height: 4),
                    ...dishes.map((dish) => CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: selectedIds.contains(dish.id),
                          title: Text(dish.name),
                          subtitle: Text(dish.category),
                          onChanged: (selected) => setDialogState(() {
                            if (selected == true) {
                              selectedIds.add(dish.id);
                            } else {
                              selectedIds.remove(dish.id);
                            }
                          }),
                        )),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Publier immédiatement'),
                      value: publishNow,
                      onChanged: (value) =>
                          setDialogState(() => publishNow = value),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      if (selectedIds.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Sélectionnez au moins un plat.')),
                        );
                        return;
                      }
                      setDialogState(() => saving = true);
                      final ok = await cubit.createMenu(
                        title: titleController.text.trim(),
                        date: date,
                        description: descriptionController.text.trim(),
                        dishIds: selectedIds.toList(),
                        isPublished: publishNow,
                      );
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext, ok);
                      }
                    },
              child: Text(saving ? 'Enregistrement...' : 'Créer'),
            ),
          ],
        ),
      ),
    );
    titleController.dispose();
    descriptionController.dispose();
    if (!mounted || created != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(publishNow ? 'Menu créé et publié.' : 'Menu créé en brouillon.'),
      ),
    );
  }
}
