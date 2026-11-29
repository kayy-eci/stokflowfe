import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Thumbnail produk: foto Cloudinary kalau ada, kalau tidak penanda posisi
/// berupa huruf awal di atas Primary Tint. Semua warna lain dihapus supaya
/// satu sistem desain tetap konsisten.
class ProductThumb extends StatelessWidget {
  const ProductThumb({
    super.key,
    required this.label,
    this.seed,
    this.imageUrl,
    this.size = 48,
    this.radius = AppRadius.md,
  });

  final String label;
  final String? seed;
  final String? imageUrl;
  final double size;
  final double radius;

  String get _initials {
    final words = label.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      return words.first.characters.take(2).toString().toUpperCase();
    }
    return (words[0].characters.first + words[1].characters.first).toUpperCase();
  }

  Widget _placeholder() {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(
        _initials,
        style: TextStyle(
          fontFamily: AppType.family,
          fontSize: size * 0.32,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryDeep,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) return _placeholder();

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(),
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : _placeholder(),
      ),
    );
  }
}
