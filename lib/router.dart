import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/beranda_screen.dart';
import 'screens/daftar_menu_screen.dart';
import 'screens/daftar_pesanan_screen.dart';
import 'screens/detail_pesanan_screen.dart';
import 'screens/form_menu_screen.dart';
import 'screens/form_pesanan_screen.dart';
import 'screens/kalender_screen.dart';
import 'screens/rekap_screen.dart';

final _kunciUtama = GlobalKey<NavigatorState>();

int? _id(GoRouterState state) => int.tryParse(state.pathParameters['id'] ?? '');

/// Halaman form dan detail dibuka di atas navigasi bawah (layar penuh).
final GoRouter router = GoRouter(
  navigatorKey: _kunciUtama,
  initialLocation: '/beranda',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _KerangkaUtama(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/beranda',
            builder: (context, state) => const BerandaScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/pesanan',
            builder: (context, state) => const DaftarPesananScreen(),
            routes: [
              GoRoute(
                path: 'tambah',
                parentNavigatorKey: _kunciUtama,
                builder: (context, state) => const FormPesananScreen(),
              ),
              GoRoute(
                path: ':id',
                parentNavigatorKey: _kunciUtama,
                builder: (context, state) =>
                    DetailPesananScreen(pesananId: _id(state) ?? -1),
                routes: [
                  GoRoute(
                    path: 'ubah',
                    parentNavigatorKey: _kunciUtama,
                    builder: (context, state) =>
                        FormPesananScreen(pesananId: _id(state) ?? -1),
                  ),
                ],
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/kalender',
            builder: (context, state) => const KalenderScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/rekap',
            builder: (context, state) => const RekapScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/menu',
            builder: (context, state) => const DaftarMenuScreen(),
            routes: [
              GoRoute(
                path: 'tambah',
                parentNavigatorKey: _kunciUtama,
                builder: (context, state) => const FormMenuScreen(),
              ),
              GoRoute(
                path: ':id/ubah',
                parentNavigatorKey: _kunciUtama,
                builder: (context, state) =>
                    FormMenuScreen(menuId: _id(state) ?? -1),
              ),
            ],
          ),
        ]),
      ],
    ),
  ],
);

class _KerangkaUtama extends StatelessWidget {
  final StatefulNavigationShell shell;

  const _KerangkaUtama({required this.shell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) => shell.goBranch(
          index,
          initialLocation: index == shell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Kalender',
          ),
          NavigationDestination(
            icon: Icon(Icons.summarize_outlined),
            selectedIcon: Icon(Icons.summarize),
            label: 'Rekap',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
        ],
      ),
    );
  }
}
