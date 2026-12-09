import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'screens/beranda_screen.dart';
import 'screens/detail_giling_screen.dart';
import 'screens/edit_profil_screen.dart';
import 'screens/form_petani_screen.dart';
import 'screens/gabah_screen.dart';
import 'screens/giling_selesai_screen.dart';
import 'screens/laporan_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/petani_screen.dart';
import 'screens/profil_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/terima_gabah_screen.dart';
import 'services/db_service.dart';
import 'state/app_state.dart';
import 'state/home_tabs.dart';
import 'theme/app_tokens.dart';
import 'widgets/app_bottom_nav.dart';
import 'widgets/state_views.dart';

void main() {
  runApp(const GilingKuApp());
}

class GilingKuApp extends StatelessWidget {
  const GilingKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppState(DbService.instance)..muat(),
        ),
        ChangeNotifierProvider(create: (_) => HomeTabs()),
      ],
      child: MaterialApp.router(
        title: 'GilingKu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: _router,
      ),
    );
  }
}

final GoRouter _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomeShell()),
    GoRoute(
      path: '/petani/tambah',
      builder: (_, __) => const FormPetaniScreen(),
    ),
    GoRoute(
      path: '/petani/:id/ubah',
      builder: (_, state) =>
          FormPetaniScreen(id: int.parse(state.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/gabah/terima',
      builder: (_, __) => const TerimaGabahScreen(),
    ),
    GoRoute(
      path: '/gabah/:id/detail',
      builder: (_, state) =>
          DetailGilingScreen(id: int.parse(state.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/gabah/:id/selesai',
      builder: (_, state) =>
          GilingSelesaiScreen(id: int.parse(state.pathParameters['id']!)),
    ),
    GoRoute(path: '/profil', builder: (_, __) => const ProfilScreen()),
    GoRoute(path: '/profil/ubah', builder: (_, __) => const EditProfilScreen()),
  ],
);

/// Kerangka 4 tab utama dengan navigasi bawah melayang.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _halaman = [
    BerandaScreen(),
    PetaniScreen(),
    GabahScreen(),
    LaporanScreen(),
  ];

  bool _splashSelesai = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final tabs = context.watch<HomeTabs>();

    if (state.status == StatusData.error) {
      return Scaffold(
        body: ErrorView(message: state.pesanError, onRetry: state.muat),
      );
    }
    if (!_splashSelesai) {
      return SplashScreen(
        siap: state.status == StatusData.siap,
        onSelesai: () => setState(() => _splashSelesai = true),
      );
    }
    // Nama operator belum diisi -> onboarding sekali saja.
    if (state.namaOperator.isEmpty) {
      return const OnboardingScreen();
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: tabs.index, children: _halaman),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.screenPadding,
          0,
          AppSizes.screenPadding,
          AppSizes.screenPadding,
        ),
        child: AppBottomNav(currentIndex: tabs.index, onTap: tabs.goto),
      ),
    );
  }
}
