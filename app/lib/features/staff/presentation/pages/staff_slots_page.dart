import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../../cart_and_slots/domain/entities/time_slot.dart';
import '../../../cart_and_slots/data/datasources/time_slot_remote_datasource.dart';

class StaffSlotsPage extends StatefulWidget {
  final TimeSlotRemoteDataSource timeSlotRemoteDataSource;
  const StaffSlotsPage({super.key, required this.timeSlotRemoteDataSource});

  @override
  State<StaffSlotsPage> createState() => _StaffSlotsPageState();
}

class _StaffSlotsPageState extends State<StaffSlotsPage> {
  bool _loading = true;
  String? _error;
  List<TimeSlot> _slots = const [];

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
      final slots = await widget.timeSlotRemoteDataSource.getTimeSlots();
      if (!mounted) return;
      setState(() {
        _slots = slots;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créneaux'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const LoadingView(message: 'Chargement des créneaux...')
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _slots.isEmpty
                  ? const EmptyView(
                      icon: Icons.schedule,
                      title: 'Aucun créneau disponible',
                      subtitle: 'Les créneaux configurés apparaîtront ici.',
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _slots.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final slot = _slots[index];
                          final isFull = slot.isFull;
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        slot.label,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${slot.reserved}/${slot.capacity} réservés • ${slot.remaining} places restantes',
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isFull
                                        ? AppColors.errorSoft
                                        : AppColors.successSoft,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    isFull ? 'Complet' : 'Ouvert',
                                    style: TextStyle(
                                      color: isFull
                                          ? AppColors.error
                                          : AppColors.success,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
