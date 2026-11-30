import 'package:flutter/material.dart';

/// Tempat awal (home) untuk flow Staff.
/// UI utama akan diisi pada step berikutnya (staff dashboard).
class StaffHomeScreen extends StatelessWidget {
  const StaffHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StokFlow - Staff'),
      ),
      body: const Center(
        child: Text('Staff Home'),
      ),
    );
  }
}
