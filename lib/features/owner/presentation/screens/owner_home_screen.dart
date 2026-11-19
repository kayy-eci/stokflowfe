import 'package:flutter/material.dart';

/// Tempat awal (home) untuk flow Owner.
/// UI utama akan diisi pada step berikutnya (owner dashboard).
class OwnerHomeScreen extends StatelessWidget {
  const OwnerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StokFlow - Owner'),
      ),
      body: const Center(
        child: Text('Owner Home'),
      ),
    );
  }
}
