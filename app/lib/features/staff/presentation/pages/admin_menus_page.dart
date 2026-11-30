import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../data/datasources/admin_remote_datasource.dart';
import '../bloc/admin_cubit.dart';
import 'admin_shell.dart';

class AdminMenusPage extends StatefulWidget {
  const AdminMenusPage({super.key});

  @override
  State<AdminMenusPage> createState() => _AdminMenusPageState();
}

class _AdminMenusPageState extends State<AdminMenusPage> {
  static const _categories = ['Tous', 'Entrées', 'Plats', 'Desserts'];
  String _category = 'Tous';

  String _normalizeDishCategory(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'entrée':
      case 'entrées':
        return 'Entrée';
      case 'plat':
      case 'plats':
        return 'Plat';
      case 'dessert':
      case 'desserts':
        return 'Dessert';
      default:
        return 'Plat';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: AdminShell.menuButton(),
        title: const Text('Gestion des plats'),
        actions: [
          IconButton(
            onPressed: () => context.read<AdminCubit>().loadAll(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          if (state.status == AdminStatus.loading && state.dishes.isEmpty) {
            return const LoadingView(message: 'Chargement des plats...');
          }
          if (state.status == AdminStatus.error && state.dishes.isEmpty) {
            return ErrorView(
              message: state.errorMessage ?? 'Erreur',
              onRetry: () => context.read<AdminCubit>().loadAll(),
            );
          }
          final dishes =
              state.dishes
                  .where(
                    (dish) =>
                        _category == 'Tous' ||
                        dish.category.toLowerCase() ==
                            _categoryValue.toLowerCase(),
                  )
                  .toList();
          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: Row(
                  children: [
                    for (final category in _categories) ...[
                      if (category != _categories.first)
                        const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(category),
                        selected: _category == category,
                        onSelected: (_) => setState(() => _category = category),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child:
                    dishes.isEmpty
                        ? const EmptyView(
                          icon: Icons.restaurant_menu,
                          title: 'Aucun plat',
                          subtitle: 'Ajoutez un plat pour composer le menu.',
                        )
                        : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                          itemCount: dishes.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 12),
                          itemBuilder:
                              (context, index) =>
                                  _DishCard(dish: dishes[index]),
                        ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editDish(context),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
    );
  }

  String get _categoryValue {
    switch (_category) {
      case 'Entrées':
        return 'Entrée';
      case 'Plats':
        return 'Plat';
      case 'Desserts':
        return 'Dessert';
      default:
        return _category;
    }
  }

  Future<void> _editDish(BuildContext context, {AdminDish? dish}) async {
    final picker = ImagePicker();
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: dish?.name ?? '');
    final description = TextEditingController(text: dish?.description ?? '');
    final price = TextEditingController(
      text: dish == null ? '' : dish.priceFcfa.toString(),
    );
    var category = _normalizeDishCategory(dish?.category);
    Uint8List? selectedImageBytes;
    String? selectedImageMimeType;
    String? selectedImageName;
    var isSaving = false;
    await showDialog<void>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (dialogContext, setDialogState) => AlertDialog(
                  title: Text(
                    dish == null ? 'Ajouter un plat' : 'Modifier le plat',
                  ),
                  content: Form(
                    key: formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextFormField(
                            controller: name,
                            decoration: const InputDecoration(labelText: 'Nom'),
                            validator:
                                (v) =>
                                    v == null || v.trim().isEmpty
                                        ? 'Nom requis'
                                        : null,
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: description,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                            ),
                            maxLines: 2,
                            validator:
                                (v) =>
                                    v == null || v.trim().isEmpty
                                        ? 'Description requise'
                                        : null,
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: price,
                            decoration: const InputDecoration(
                              labelText: 'Prix (FCFA)',
                            ),
                            keyboardType: TextInputType.number,
                            validator:
                                (v) =>
                                    (int.tryParse(v ?? '') ?? -1) < 0
                                        ? 'Prix invalide'
                                        : null,
                          ),
                          const SizedBox(height: 10),
                          DropdownButtonFormField<String>(
                            initialValue: category,
                            decoration: const InputDecoration(
                              labelText: 'Catégorie',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Entrée',
                                child: Text('Entrées'),
                              ),
                              DropdownMenuItem(
                                value: 'Plat',
                                child: Text('Plats'),
                              ),
                              DropdownMenuItem(
                                value: 'Dessert',
                                child: Text('Desserts'),
                              ),
                            ],
                            onChanged:
                                (value) => setDialogState(
                                  () => category = value ?? 'Plat',
                                ),
                          ),
                          const SizedBox(height: 16),
                          if (selectedImageBytes != null ||
                              (dish?.imageUrl.isNotEmpty ?? false)) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: double.infinity,
                                height: 140,
                                child:
                                    selectedImageBytes != null
                                        ? Image.memory(
                                          selectedImageBytes!,
                                          fit: BoxFit.cover,
                                        )
                                        : Image.network(
                                          dish!.imageUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (_, __, ___) => const Icon(
                                                Icons.broken_image_outlined,
                                              ),
                                        ),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          OutlinedButton.icon(
                            onPressed: () async {
                              try {
                                final pickedImage = await _pickDishImage(
                                  picker,
                                );
                                if (pickedImage == null ||
                                    !dialogContext.mounted) {
                                  return;
                                }
                                if (pickedImage.bytes.length >
                                    5 * 1024 * 1024) {
                                  ScaffoldMessenger.of(
                                    dialogContext,
                                  ).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'L’image doit faire 5 Mo maximum.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                final mimeType = _imageMimeType(
                                  fileName: pickedImage.name,
                                  mimeType: pickedImage.mimeType,
                                  bytes: pickedImage.bytes,
                                );
                                if (mimeType == null) {
                                  ScaffoldMessenger.of(
                                    dialogContext,
                                  ).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Format non pris en charge. Choisissez une image JPG, PNG ou WebP.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                setDialogState(() {
                                  selectedImageBytes = pickedImage.bytes;
                                  selectedImageMimeType = mimeType;
                                  selectedImageName = pickedImage.name;
                                });
                              } catch (error) {
                                if (!dialogContext.mounted) return;
                                ScaffoldMessenger.of(
                                  dialogContext,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Sélection impossible : $error',
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.photo_library_outlined),
                            label: Text(
                              selectedImageName ??
                                  (dish?.imageUrl.isNotEmpty ?? false
                                      ? 'Changer l’image'
                                      : 'Choisir une image'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Annuler'),
                    ),
                    ElevatedButton(
                      onPressed:
                          isSaving
                              ? null
                              : () async {
                                if (!formKey.currentState!.validate()) return;
                                setDialogState(() => isSaving = true);
                                final saved = await context
                                    .read<AdminCubit>()
                                    .saveDish(
                                      id: dish?.id,
                                      name: name.text.trim(),
                                      description: description.text.trim(),
                                      category: category,
                                      imageUrl: dish?.imageUrl ?? '',
                                      priceFcfa: int.parse(price.text.trim()),
                                      isAvailable: dish?.isAvailable ?? true,
                                      imageBytes: selectedImageBytes,
                                      imageMimeType: selectedImageMimeType,
                                    );
                                if (!dialogContext.mounted) return;
                                if (saved) {
                                  Navigator.pop(dialogContext);
                                } else {
                                  setDialogState(() => isSaving = false);
                                  ScaffoldMessenger.of(
                                    dialogContext,
                                  ).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        context
                                                .read<AdminCubit>()
                                                .state
                                                .errorMessage ??
                                            'Impossible d’enregistrer le plat.',
                                      ),
                                    ),
                                  );
                                }
                              },
                      child: Text(
                        isSaving ? 'Enregistrement...' : 'Enregistrer',
                      ),
                    ),
                  ],
                ),
          ),
    );
    name.dispose();
    description.dispose();
    price.dispose();
  }

  Future<_PickedDishImage?> _pickDishImage(ImagePicker picker) async {
    if (defaultTargetPlatform == TargetPlatform.linux) {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      );
      if (file == null) return null;
      final bytes = await file.readAsBytes();
      return _PickedDishImage(name: file.name, bytes: bytes);
    }

    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return null;
    return _PickedDishImage(
      name: file.name,
      mimeType: file.mimeType,
      bytes: await file.readAsBytes(),
    );
  }

  String? _imageMimeType({
    required String fileName,
    String? mimeType,
    required Uint8List bytes,
  }) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff) {
      return 'image/jpeg';
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4e &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0d &&
        bytes[5] == 0x0a &&
        bytes[6] == 0x1a &&
        bytes[7] == 0x0a) {
      return 'image/png';
    }
    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'image/webp';
    }

    final mime = mimeType?.toLowerCase();
    if (mime == 'image/jpeg' || mime == 'image/png' || mime == 'image/webp') {
      return mime;
    }
    final extension = fileName.split('.').last.toLowerCase();
    return switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => null,
    };
  }
}

class _PickedDishImage {
  const _PickedDishImage({
    required this.name,
    required this.bytes,
    this.mimeType,
  });

  final String name;
  final Uint8List bytes;
  final String? mimeType;
}

class _DishCard extends StatelessWidget {
  final AdminDish dish;
  const _DishCard({required this.dish});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdminCubit>();
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child:
                      dish.imageUrl.isEmpty
                          ? Container(
                            color: AppColors.primarySoft,
                            child: const Icon(
                              Icons.restaurant,
                              color: AppColors.primaryDark,
                            ),
                          )
                          : Image.network(
                            dish.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, __, ___) => Container(
                                  color: AppColors.primarySoft,
                                  child: const Icon(
                                    Icons.restaurant,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                          ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dish.name,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      CurrencyFormatter.formatFcfa(dish.priceFcfa),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: dish.isAvailable,
                activeThumbColor: AppColors.primary,
                onChanged:
                    (available) => cubit.saveDish(
                      id: dish.id,
                      name: dish.name,
                      description: dish.description,
                      category: dish.category,
                      imageUrl: dish.imageUrl,
                      priceFcfa: dish.priceFcfa,
                      isAvailable: available,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed:
                      () => (context
                              .findAncestorStateOfType<_AdminMenusPageState>())
                          ?._editDish(context, dish: dish),
                  child: const Text('Modifier'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
