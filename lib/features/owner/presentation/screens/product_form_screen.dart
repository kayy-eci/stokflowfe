import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_padding.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/form_bits.dart';
import '../../data/models/product_model.dart';
import '../../providers/owner_provider.dart';

/// Form tambah (id null) / edit produk.
/// Validasi: harga & stok tidak boleh negatif, threshold >= 0.
///
/// Foto dipilih lokal dulu lalu diunggah setelah produk tersimpan, karena
/// endpoint upload butuh id produk. Saat tambah produk baru, foto baru
/// terkirim setelah server mengembalikan id.
class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({super.key, this.productId});

  final int? productId;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _sku = TextEditingController();
  final _cost = TextEditingController();
  final _sell = TextEditingController();
  final _stock = TextEditingController();
  final _threshold = TextEditingController(text: '5');
  int? _categoryId;
  bool _ready = false;
  bool _saving = false;

  /// Foto yang baru dipilih, belum diunggah.
  Uint8List? _pickedBytes;
  String? _pickedName;
  String? _pickedMime;

  /// Foto lama dari server.
  String? _imageUrl;
  bool _removeImage = false;

  bool get _isEdit => widget.productId != null;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final n = ref.read(ownerProvider.notifier);
      if (n.products.isEmpty) await n.fetch();
      final owner = ref.read(ownerProvider);
      ProductModel? p;
      for (final e in owner.products) {
        if (e.id == widget.productId) p = e;
      }
      if (p != null) {
        _name.text = p.name;
        _sku.text = p.sku;
        _cost.text = p.costPrice.toString();
        _sell.text = p.sellPrice.toString();
        _stock.text = p.stockQty.toString();
        _threshold.text = p.lowStockThreshold.toString();
        _categoryId = p.categoryId;
        _imageUrl = p.imageUrl;
      }
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _sku.dispose();
    _cost.dispose();
    _sell.dispose();
    _stock.dispose();
    _threshold.dispose();
    super.dispose();
  }

  num? _num(String s) =>
      num.tryParse(s.trim().replaceAll('.', '').replaceAll(',', '.'));

  String? _harga(String? v) {
    final n = _num(v ?? '');
    if (v == null || v.trim().isEmpty) return 'Wajib diisi';
    if (n == null) return 'Harus angka';
    if (n < 0) return 'Tidak boleh negatif';
    return null;
  }

  String? _intNonNeg(String? v) {
    final n = int.tryParse((v ?? '').trim());
    if (v == null || v.trim().isEmpty) return 'Wajib diisi';
    if (n == null) return 'Harus angka bulat';
    if (n < 0) return 'Tidak boleh negatif';
    return null;
  }

  /// `image_picker` tidak selalu mengisi mimeType (mis. di web), jadi
  /// tebak dari ekstensi supaya backend bisa memvalidasi `image/*`.
  String? _mimeFromName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    return null;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    if (!mounted) return;
    // Batas backend 5 MB; dicek di klien supaya tidak menunggu upload penuh
    // hanya untuk ditolak.
    if (bytes.lengthInBytes > 5 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ukuran gambar maksimal 5 MB')),
      );
      return;
    }
    setState(() {
      _pickedBytes = bytes;
      _pickedName = file.name.isEmpty ? 'produk.jpg' : file.name;
      _pickedMime = file.mimeType ?? _mimeFromName(_pickedName!);
      _removeImage = false;
    });
  }

  void _clearImage() {
    setState(() {
      _pickedBytes = null;
      _pickedName = null;
      _pickedMime = null;
      _removeImage = true;
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final product = ProductModel(
      id: widget.productId ?? 0,
      sku: _sku.text.trim(),
      name: _name.text.trim(),
      categoryId: _categoryId,
      costPrice: _num(_cost.text) ?? 0,
      sellPrice: _num(_sell.text) ?? 0,
      stockQty: int.tryParse(_stock.text.trim()) ?? 0,
      lowStockThreshold: int.tryParse(_threshold.text.trim()) ?? 5,
      isActive: true,
      imageUrl: _removeImage ? null : _imageUrl,
    );
    final saved = await ref
        .read(ownerProvider.notifier)
        .saveProduct(product, editId: widget.productId);
    if (!mounted) return;

    if (saved == null) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ref.read(ownerProvider).error ?? 'Gagal menyimpan'),
        ),
      );
      return;
    }

    // Unggah/hapus foto setelah produk punya id. Produk tetap tersimpan
    // walau langkah ini gagal — kegagalan foto dilaporkan terpisah.
    final notifier = ref.read(ownerProvider.notifier);
    var imageOk = true;
    if (_pickedBytes != null) {
      imageOk = await notifier.uploadImage(
        saved.id,
        bytes: _pickedBytes!,
        filename: _pickedName ?? 'produk.jpg',
        contentType: _pickedMime,
      );
    } else if (_removeImage && _imageUrl != null) {
      imageOk = await notifier.removeImage(saved.id);
    }
    if (!mounted) return;
    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          imageOk
              ? 'Produk disimpan'
              : 'Produk tersimpan, tapi foto gagal diperbarui',
        ),
      ),
    );
    context.go('/owner/products');
  }

  Widget _imagePreview() {
    final bytes = _pickedBytes;
    if (bytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Image.memory(
          bytes,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
        ),
      );
    }
    final url = _removeImage ? null : _imageUrl;
    if (url != null && url.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Image.network(
          url,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _imagePlaceholder(),
        ),
      );
    }
    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 96,
      height: 96,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: const Icon(
        Icons.image_outlined,
        size: 30,
        color: AppColors.inkFaint,
      ),
    );
  }

  bool get _hasImage =>
      _pickedBytes != null || (!_removeImage && (_imageUrl?.isNotEmpty ?? false));

  @override
  Widget build(BuildContext context) {
    final owner = ref.watch(ownerProvider);

    return AppScreen(
      title: _isEdit ? 'Edit produk' : 'Tambah produk',
      backTo: '/owner/products',
      child: !_ready
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2.4))
          : SingleChildScrollView(
              padding: AppPadding.page,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHeader(title: 'Foto produk'),
                    AppCard(
                      child: Row(
                        children: [
                          _imagePreview(),
                          const SizedBox(width: AppSpace.x4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: _saving ? null : _pickImage,
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _hasImage ? 'Ganti foto' : 'Pilih foto',
                                  ),
                                ),
                                if (_hasImage) ...[
                                  const SizedBox(height: AppSpace.x1),
                                  TextButton(
                                    onPressed: _saving ? null : _clearImage,
                                    child: const Text(
                                      'Hapus foto',
                                      style: TextStyle(color: AppColors.danger),
                                    ),
                                  ),
                                ],
                                Text(
                                  'JPG/PNG/WebP, maks 5 MB.',
                                  textAlign: TextAlign.center,
                                  style:
                                      Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppPadding.sectionGap,
                    const SectionHeader(title: 'Informasi produk'),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const FieldLabel('Nama produk'),
                          TextFormField(
                            controller: _name,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              hintText: 'Contoh: Teh Botol 350ml',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: AppSpace.x4),
                          const FieldLabel('SKU'),
                          TextFormField(
                            controller: _sku,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                              hintText: 'Contoh: MIN-001',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: AppSpace.x4),
                          const FieldLabel('Kategori'),
                          DropdownButtonFormField<int>(
                            initialValue: _categoryId,
                            hint: const Text('Pilih kategori'),
                            items: [
                              const DropdownMenuItem<int>(
                                value: null,
                                child: Text('Tanpa kategori'),
                              ),
                              for (final c in owner.categories)
                                DropdownMenuItem<int>(
                                  value: c.id,
                                  child: Text(c.name),
                                ),
                            ],
                            onChanged: (v) => setState(() => _categoryId = v),
                          ),
                        ],
                      ),
                    ),
                    AppPadding.sectionGap,
                    const SectionHeader(title: 'Harga & stok'),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const FieldLabel('Harga modal'),
                                    TextFormField(
                                      controller: _cost,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: '0',
                                        prefixText: 'Rp ',
                                      ),
                                      validator: _harga,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpace.x3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const FieldLabel('Harga jual'),
                                    TextFormField(
                                      controller: _sell,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: '0',
                                        prefixText: 'Rp ',
                                      ),
                                      validator: _harga,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.x4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const FieldLabel('Stok awal'),
                                    TextFormField(
                                      controller: _stock,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        hintText: '0',
                                      ),
                                      validator: _intNonNeg,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpace.x3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const FieldLabel('Batas menipis'),
                                    TextFormField(
                                      controller: _threshold,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        hintText: '5',
                                      ),
                                      validator: _intNonNeg,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.x3),
                          Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 15,
                                color: AppColors.inkFaint,
                              ),
                              const SizedBox(width: AppSpace.x2),
                              Expanded(
                                child: Text(
                                  'Stok dianggap menipis saat jumlahnya ≤ batas ini.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    AppPadding.sectionGap,
                    ElevatedButton(
                      onPressed: _saving ? null : _submit,
                      child: _saving
                          ? const ButtonSpinner()
                          : Text(
                              _isEdit ? 'Simpan perubahan' : 'Simpan produk',
                            ),
                    ),
                    if (kIsWeb) ...[
                      const SizedBox(height: AppSpace.x2),
                      Text(
                        'Di browser, foto dipilih dari file di perangkat ini.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}
