import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Layar transisi singkat saat aplikasi mengecek sesi dan status onboarding.
/// Sengaja statis: tidak ada animasi berulang yang mengganggu pembacaan.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.storefront_outlined, size: 44, color: AppColors.primary),
            SizedBox(height: AppSpace.x4),
            Text('StokFlow', style: AppType.headingMedium),
          ],
        ),
      ),
    );
  }
}
