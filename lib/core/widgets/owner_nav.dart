import 'package:flutter/material.dart';

import 'app_bottom_nav.dart';

/// Bottom navigation owner — satu sumber supaya semua tab selalu
/// menampilkan tujuan yang sama di setiap layar.
const ownerNavItems = <NavItem>[
  (icon: Icons.grid_view_rounded, label: 'Beranda', route: '/owner/home'),
  (icon: Icons.inventory_2_outlined, label: 'Produk', route: '/owner/products'),
  (icon: Icons.swap_vert_rounded, label: 'Stok', route: '/owner/stock'),
  (icon: Icons.insights_outlined, label: 'Laporan', route: '/owner/reports'),
  (icon: Icons.more_horiz_rounded, label: 'Lainnya', route: '/owner/more'),
];

/// Indeks tab aktif untuk payload const.
abstract final class OwnerTab {
  static const home = 0;
  static const products = 1;
  static const stock = 2;
  static const reports = 3;
  static const more = 4;
}
