import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/destinasi_provider.dart';
import 'providers/lokasi_provider.dart';
import 'providers/rencana_provider.dart';
import 'providers/review_provider.dart';
import 'providers/theme_provider.dart';
import 'routes/app_routes.dart';
import 'screens/app_gate.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/destinasi/daftar_destinasi_screen.dart';
import 'screens/rencana/daftar_rencana_screen.dart';
import 'screens/rencana/tambah_rencana_screen.dart';
import 'services/api_client.dart';
import 'services/chat_service.dart';
import 'services/local_storage_service.dart';
import 'services/remote_auth_repository.dart';
import 'services/remote_review_repository.dart';
import 'services/user_sync_service.dart';
import 'theme/app_theme.dart';
import 'widgets/bottom_nav_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(ChatService.bangunkanServer());
  runApp(const TripinApp());
}

class TripinApp extends StatefulWidget {
  final bool gunakanCloud;

  const TripinApp({super.key, this.gunakanCloud = false});

  @override
  State<TripinApp> createState() => _TripinAppState();
}

class _TripinAppState extends State<TripinApp> {
  late final LocalStorageService _storage = LocalStorageService();
  late final ApiClient _api = ApiClient();
  late final UserSyncService? _sync =
      widget.gunakanCloud ? UserSyncService(api: _api, storage: _storage) : null;

  @override
  Widget build(BuildContext context) {
    final sync = _sync;
    return MultiProvider(
      providers: [
        if (sync != null) Provider<UserSyncService>.value(value: sync),
        ChangeNotifierProvider(
          create: (_) {
            if (!widget.gunakanCloud) {
              return AuthProvider(storage: _storage)..muatData();
            }
            final authRepo = RemoteAuthRepository(api: _api, storage: _storage);
            final authProvider = AuthProvider(
              repository: authRepo,
              onLogout: () => _sync?.resetCache(),
            );
            authRepo.onSesiInvalid = authProvider.paksaKeluar;
            return authProvider..muatData();
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, DestinasiProvider>(
          create: (_) => DestinasiProvider(storage: _storage, sync: _sync)..muatData(),
          update: (_, auth, destinasi) =>
              destinasi!..gantiUser(auth.currentUser?.id),
        ),
        ChangeNotifierProxyProvider<AuthProvider, RencanaProvider>(
          create: (_) => RencanaProvider(storage: _storage, sync: _sync)..muatData(),
          update: (_, auth, rencana) =>
              rencana!..gantiUser(auth.currentUser?.id),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..muatData()),
        ChangeNotifierProvider(
          create: (_) => ReviewProvider(
            repo: widget.gunakanCloud
                ? RemoteReviewRepository(api: _api, storage: _storage)
                : null,
          )..muatData(),
        ),
        ChangeNotifierProvider(create: (_) => LokasiProvider()),
        ChangeNotifierProxyProvider<AuthProvider, ChatProvider>(
          create: (_) => ChatProvider(),
          update: (_, auth, chat) => chat!..gantiUser(auth.currentUser?.id),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'TRIPIN',
          theme: buildLightTheme(
            glassIntensity: themeProvider.glassIntensity,
            reduceTransparency: themeProvider.reduceTransparency,
          ),
          darkTheme: buildDarkTheme(
            glassIntensity: themeProvider.glassIntensity,
            reduceTransparency: themeProvider.reduceTransparency,
          ),
          themeMode: themeProvider.themeMode,
          home: const AppGate(),
          routes: {
            AppRoutes.login: (_) => const LoginPage(),
            AppRoutes.register: (_) => const RegisterPage(),
            AppRoutes.home: (_) => const BottomNavShell(),
            AppRoutes.rencanaList: (_) => const DaftarRencanaScreen(),
            AppRoutes.rencanaTambah: (_) => const TambahRencanaScreen(),
            AppRoutes.destinasiList: (_) => const DaftarDestinasiScreen(),
          },
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      ),
    );
  }
}
