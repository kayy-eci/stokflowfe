import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/owner_nav.dart';
import '../../../../core/widgets/state_view.dart';
import '../../providers/owner_provider.dart';

class CategoryListScreen extends ConsumerStatefulWidget {
  const CategoryListScreen({super.key});

  @override
  ConsumerState<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends ConsumerState<CategoryListScreen> {
  Future<void> _edit(int? id, String initial) async {
    final ctrl = TextEditingController(text: initial);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(id == null ? 'Tambah kategori' : 'Edit kategori'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Nama kategori'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      final ok = await ref.read(ownerProvider.notifier).saveCategory(id, name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Kategori disimpan'
                  : (ref.read(ownerProvider).error ?? 'Gagal menyimpan'),
            ),
          ),
        );
      }
    }
  }

  Future<void> _delete(int id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus kategori?'),
        content: Text('Kategori "$name" dihapus. Produknya jadi tanpa kategori.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final done = await ref.read(ownerProvider.notifier).deleteCategory(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              done
                  ? 'Kategori dihapus'
                  : (ref.read(ownerProvider).error ?? 'Gagal menghapus'),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final owner = ref.watch(ownerProvider);
    final n = ref.read(ownerProvider.notifier);

    return AppScreen(
      title: 'Kategori',
      actions: [
        AppIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'Segarkan',
          background: AppColors.card,
          color: AppColors.inkSoft,
          onTap: n.fetch,
        ),
      ],
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah kategori',
        onPressed: () => _edit(null, ''),
        child: const Icon(Icons.add_rounded),
      ),
      bottomNavigationBar: const AppBottomNav(
        currentIndex: OwnerTab.more,
        items: ownerNavItems,
      ),
      child: StateView(
        isLoading: owner.loading && owner.categories.isEmpty,
        isEmpty: owner.categories.isEmpty,
        emptyIcon: Icons.category_outlined,
        emptyMessage:
            'Belum ada kategori. Buat kategori pertama lewat tombol + di bawah.',
        errorMessage:
            owner.hasError && owner.categories.isEmpty ? owner.error : null,
        onRetry: n.fetch,
        child: RefreshIndicator(
          onRefresh: n.fetch,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.x4,
              AppSpace.x2,
              AppSpace.x4,
              AppSpace.x8 * 2,
            ),
            itemCount: owner.categories.length,
            itemBuilder: (_, i) {
              final c = owner.categories[i];
              final count =
                  owner.products.where((p) => p.categoryId == c.id).length;
              return LedgerRow(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.x4,
                    AppSpace.x3,
                    AppSpace.x2,
                    AppSpace.x3,
                  ),
                  child: Row(
                    children: [
                      const IconBadge(icon: Icons.category_rounded),
                      const SizedBox(width: AppSpace.x3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              c.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$count produk',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit kategori',
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 19,
                          color: AppColors.inkSoft,
                        ),
                        onPressed: () => _edit(c.id, c.name),
                      ),
                      IconButton(
                        tooltip: 'Hapus kategori',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                          color: AppColors.danger,
                        ),
                        onPressed: () => _delete(c.id, c.name),
                      ),
                    ],
                  ),
                );
            },
          ),
        ),
      ),
    );
  }
}
