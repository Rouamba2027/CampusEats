import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/datasources/admin_remote_datasource.dart';
import '../bloc/admin_cubit.dart';
import 'admin_shell.dart';

class AdminSettingsPage extends StatefulWidget {
  const AdminSettingsPage({super.key});
  @override
  State<AdminSettingsPage> createState() => _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  AdminSettings? _settings;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  AdminRemoteDataSource get _source =>
      context.read<AdminCubit>().remoteDataSource;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final value = await _source.getSettings();
      if (mounted) setState(() => _settings = value);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save(Map<String, dynamic> values) async {
    setState(() => _saving = true);
    try {
      final updated = await _source.updateSettings(values);
      if (mounted) {
        setState(() => _settings = updated);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Paramètres enregistrés')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editEstablishment() async {
    final current = _settings!;
    final name = TextEditingController(text: current.restaurantName);
    final address = TextEditingController(text: current.address);
    final phone = TextEditingController(text: current.phone);
    final formKey = GlobalKey<FormState>();
    final values = await showDialog<Map<String, dynamic>>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Informations de l’établissement'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Nom'),
                    validator:
                        (v) =>
                            v == null || v.trim().isEmpty
                                ? 'Nom obligatoire'
                                : null,
                  ),
                  TextFormField(
                    controller: address,
                    decoration: const InputDecoration(labelText: 'Adresse'),
                  ),
                  TextFormField(
                    controller: phone,
                    decoration: const InputDecoration(labelText: 'Téléphone'),
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(context, {
                      'restaurantName': name.text.trim(),
                      'address': address.text.trim(),
                      'phone': phone.text.trim(),
                    });
                  }
                },
                child: const Text('Enregistrer'),
              ),
            ],
          ),
    );
    if (values != null) await _save(values);
  }

  Future<void> _editHours() async {
    final current = _settings!;
    Future<String?> pick(String initial) async {
      final parts = initial.split(':');
      final value = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
          hour: int.tryParse(parts.first) ?? 11,
          minute: int.tryParse(parts.last) ?? 0,
        ),
        initialEntryMode: TimePickerEntryMode.input,
      );
      return value == null
          ? null
          : '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
    }

    final opening = await pick(current.openingTime);
    if (opening == null || !mounted) return;
    final closing = await pick(current.closingTime);
    if (closing != null) {
      await _save({'openingTime': opening, 'closingTime': closing});
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    return Scaffold(
      appBar: AppBar(
        leading: AdminShell.menuButton(),
        title: const Text('Paramètres'),
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _load,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              )
              : settings == null
              ? const SizedBox.shrink()
              : Stack(
                children: [
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _Section(
                        title: 'Établissement',
                        children: [
                          _SettingsTile(
                            icon: Icons.store_outlined,
                            label: 'Informations du restaurant',
                            value:
                                '${settings.restaurantName} · ${settings.address.isEmpty ? 'Adresse à renseigner' : settings.address}',
                            onTap: _saving ? null : _editEstablishment,
                          ),
                          _SettingsTile(
                            icon: Icons.access_time,
                            label: 'Horaires d’ouverture',
                            value:
                                '${settings.openingTime} – ${settings.closingTime}',
                            onTap: _saving ? null : _editHours,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _Section(
                        title: 'Commandes',
                        children: [
                          SwitchListTile(
                            secondary: const Icon(
                              Icons.notifications_outlined,
                              color: AppColors.primaryDark,
                            ),
                            title: const Text('Notifications'),
                            subtitle: Text(
                              settings.notificationsEnabled
                                  ? 'Notifications activées'
                                  : 'Notifications désactivées',
                            ),
                            value: settings.notificationsEnabled,
                            onChanged:
                                _saving
                                    ? null
                                    : (value) =>
                                        _save({'notificationsEnabled': value}),
                          ),
                          SwitchListTile(
                            secondary: const Icon(
                              Icons.payments_outlined,
                              color: AppColors.primaryDark,
                            ),
                            title: const Text('Paiement à la remise'),
                            subtitle: Text(
                              settings.cashPaymentEnabled
                                  ? 'Espèces acceptées à la remise du repas'
                                  : 'Option désactivée',
                            ),
                            value: settings.cashPaymentEnabled,
                            onChanged:
                                _saving
                                    ? null
                                    : (value) =>
                                        _save({'cashPaymentEnabled': value}),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Les horaires indiquent la plage habituelle de l’établissement. Les créneaux de commande restent gérés dans la section Créneaux.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  if (_saving)
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: LinearProgressIndicator(),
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
  Widget build(BuildContext context) => Container(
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

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final VoidCallback? onTap;
  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: AppColors.primaryDark),
    title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(value),
    trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
    onTap: onTap,
  );
}
