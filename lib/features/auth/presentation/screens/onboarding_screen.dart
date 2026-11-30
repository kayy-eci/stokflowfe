import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../providers/onboarding_provider.dart';

/// Satu slide onboarding. Ilustrasi sengaja dibangun dari garis dan ikon,
/// bukan foto stok atau data contoh — design.md melarang dummy di hasil akhir.
class OnboardingSlide {
  const OnboardingSlide({
    required this.title,
    required this.description,
    required this.icon,
    required this.caption,
  });

  final String title;
  final String description;
  final IconData icon;
  final String caption;
}

const onboardingSlides = <OnboardingSlide>[
  OnboardingSlide(
    title: 'Stok tercatat rapi',
    description:
        'Daftar produk dan stok dalam satu buku kas. Mudah dibaca, mudah diperbarui.',
    icon: Icons.inventory_2_outlined,
    caption: 'Produk dan stok',
  ),
  OnboardingSlide(
    title: 'Transaksi lebih cepat',
    description:
        'Pilih barang, catat pembayaran, dan struk langsung tersimpan di riwayat.',
    icon: Icons.receipt_long_outlined,
    caption: 'Kasir dan struk',
  ),
  OnboardingSlide(
    title: 'Kondisi toko terlihat jelas',
    description:
        'Pantau omzet dan stok menipis supaya tidak kehabisan barang saat ramai.',
    icon: Icons.insights_outlined,
    caption: 'Laporan dan stok menipis',
  ),
];

/// Onboarding tiga slide, ditampilkan sekali saat aplikasi pertama dibuka
/// dan pengguna belum masuk. Susunannya mengikuti patokan: ilustrasi di atas,
/// judul dan deskripsi di tengah, indikator, lalu satu tombol utama.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(onboardingProvider.notifier).finish();
    if (!mounted) return;
    context.go('/role');
  }

  void _next() {
    if (_index < onboardingSlides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = onboardingSlides[_index];
    final last = _index == onboardingSlides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('StokFlow'),
        actions: [
          TextButton(
            onPressed: _finish,
            child: const Text('Lewati'),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxWidth),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: onboardingSlides.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (_, i) => _Slide(slide: onboardingSlides[i]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.x6,
                    AppSpace.x4,
                    AppSpace.x6,
                    AppSpace.x6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        slide.title,
                        style: AppType.headingLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpace.x2),
                      Text(
                        slide.description,
                        style: AppType.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpace.x5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < onboardingSlides.length; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.x1,
                              ),
                              child: Container(
                                width: i == _index ? 18 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: i == _index
                                      ? AppColors.primary
                                      : AppColors.line,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.x5),
                      ElevatedButton(
                        onPressed: _next,
                        child: Text(last ? 'Mulai' : 'Lanjut'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ilustrasi buku kas: garis dan ikon, tanpa angka atau foto palsu.
class _Slide extends StatelessWidget {
  const _Slide({required this.slide});

  final OnboardingSlide slide;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.x6,
            vertical: AppSpace.x6,
          ),
          child: _Illustration(slide: slide),
        ),
      );
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.slide});

  final OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.x6),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: const Border.fromBorderSide(
          BorderSide(color: AppColors.line),
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: [
          Container(
            height: 72,
            width: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(slide.icon, size: 36, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpace.x6),
          Text(slide.caption, style: AppType.headingSmall),
          const SizedBox(height: AppSpace.x6),
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.x3),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                  const SizedBox(width: AppSpace.x3),
                  Expanded(
                    child: Container(
                      height: i == 0 ? 10 : 8,
                      width: (180 - i * 32).toDouble(),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                    ),
                  ),
                  Container(
                    width: 36,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: AppSpace.x6),
          Row(
            children: [
              const Expanded(
                child: Text('Ringkasan', style: AppType.bodySmall),
              ),
              Container(
                width: 56,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
