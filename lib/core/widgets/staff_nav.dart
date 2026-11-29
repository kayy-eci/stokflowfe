import 'package:flutter/material.dart';

import 'app_bottom_nav.dart';

/// Bottom navigation staff — satu sumber untuk Beranda, Katalog, Riwayat.
/// Akun (profil + logout) dibuka dari ikon di Beranda, bukan tab tersendiri.
const staffNavItems = <NavItem>[
  (icon: Icons.grid_view_rounded, label: 'Beranda', route: '/staff/home'),
  (icon: Icons.storefront_outlined, label: 'Katalog', route: '/staff/catalog'),
  (icon: Icons.receipt_long_outlined, label: 'Riwayat', route: '/staff/orders'),
];

abstract final class StaffTab {
  static const home = 0;
  static const catalog = 1;
  static const orders = 2;
}
