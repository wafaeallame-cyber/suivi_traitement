
import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'l10n/app_localizations.dart';
import 'services/app_locale.dart';
import 'services/app_theme.dart';
import 'services/notification_service.dart';
import 'services/stock_notification_service.dart';
import 'services/sync_service.dart';

import 'domain/medicament.dart';
import 'domain/traitement.dart';

import 'presentation/auth_screen.dart';
import 'presentation/home_screen.dart';
import 'presentation/statistique_screen.dart';
import 'presentation/parametres_screen.dart';
import 'presentation/a_propos_screen.dart';
import 'presentation/medicament_form_screen.dart';
import 'presentation/medicament_detail_screen.dart';
import 'presentation/traitement_form_screen.dart';
import 'presentation/traitement_detail_screen.dart';
import 'presentation/profile_screen.dart';
import 'presentation/admin_dashboard_screen.dart';

late final GoRouter _router;
late final AuthRefreshNotifier _authRefresh;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://uvsrdbkcepbnworkbdod.supabase.co',
    publishableKey:
        'sb_publishable_fwuMSW8jHsL6MbNEwUvPVg_5hkMUfYi',
  );

  _authRefresh = AuthRefreshNotifier();

  _router = GoRouter(
    refreshListenable: _authRefresh,
    redirect: (context, state) async {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      final path = state.uri.path;

      if (user == null) {
        return path == '/login' ? null : '/login';
      }

      try {
        final profile = await supabase
            .from('profiles')
            .select('role')
            .eq('id', user.id)
            .maybeSingle();

        final role = profile?['role'];

        if (role == 'admin') {
          return path == '/admin' ? null : '/admin';
        }

        if (role == 'user') {
          if (path == '/login' || path == '/admin') {
            return '/';
          }
          return null;
        }

        return '/login';
      } catch (e) {
        debugPrint('Erreur vérification du rôle: $e');
        return '/login';
      }
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) =>
            const AdminDashboardScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainNavigationScreen(
            location: state.uri.path,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/statistiques',
            builder: (context, state) =>
                const StatistiquesScreen(),
          ),
          GoRoute(
            path: '/parametres',
            builder: (context, state) =>
                const ParametresScreen(),
          ),
          GoRoute(
            path: '/apropos',
            builder: (context, state) =>
                const AProposScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/ajout',
        builder: (context, state) =>
            const MedicamentFormScreen(),
      ),
      GoRoute(
        path: '/edition',
        builder: (context, state) =>
            MedicamentFormScreen(
          medicament: state.extra as Medicament?,
        ),
      ),
      GoRoute(
        path: '/medicament/detail',
        builder: (context, state) =>
            MedicamentDetailScreen(
          medicament: state.extra as Medicament,
        ),
      ),
      GoRoute(
        path: '/traitement/ajout',
        builder: (context, state) =>
            const TraitementFormScreen(),
      ),
      GoRoute(
        path: '/traitement/edition',
        builder: (context, state) =>
            TraitementFormScreen(
          traitement: state.extra as Traitement,
        ),
      ),
      GoRoute(
        path: '/traitement/detail',
        builder: (context, state) =>
            TraitementDetailScreen(
          traitement: state.extra as Traitement,
        ),
      ),
      GoRoute(
        path: '/profil',
        builder: (context, state) =>
            const ProfileScreen(),
      ),
    ],
  );

  await initializeDateFormatting('fr_FR', null);
  await initializeDateFormatting('en_US', null);
  await initializeDateFormatting('ar', null);

  final prefs = await SharedPreferences.getInstance();

  final savedLanguage = prefs.getString('language') ?? 'fr';
  appLocale.value = Locale(savedLanguage);

  await chargerTheme();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  } else {
    await NotificationService.init();
  }

  runApp(const ProviderScope(child: MyApp()));

  final user = Supabase.instance.client.auth.currentUser;

  if (user != null) {
    try {
      await SyncService().verifierMedicamentsLocaux();
      await SyncService().synchroniserMedicaments();
      await SyncService().synchroniserTraitements();
      await SyncService().synchroniserPrisesPlanifiees();
      await SyncService().synchroniserStockMouvements();

      debugPrint('Synchronisation terminée.');
    } catch (e) {
      debugPrint('Erreur synchronisation: $e');
    }
  }
}

class AuthRefreshNotifier extends ChangeNotifier {
  late final StreamSubscription<AuthState> _subscription;

  String? _activeUserId;

  Future<void> _accountChangeQueue = Future<void>.value();

  AuthRefreshNotifier() {
    _activeUserId =
        Supabase.instance.client.auth.currentUser?.id;

    _subscription =
        Supabase.instance.client.auth.onAuthStateChange.listen(
      (data) {
        _accountChangeQueue = _accountChangeQueue
            .then((_) => _handleAuthChange(data))
            .catchError((Object error, StackTrace stackTrace) {
          debugPrint('Erreur changement de compte: $error');
        });

        notifyListeners();
      },
    );
  }

  Future<void> _handleAuthChange(AuthState data) async {
    final newUserId = data.session?.user.id;

    if (newUserId == _activeUserId) {
      return;
    }

    final previousUserId = _activeUserId;
    _activeUserId = newUserId;

    if (previousUserId != null) {
      await _cancelTreatmentNotifications(previousUserId);

      await StockNotificationService.cancelForUser(
        previousUserId,
      );
    }

    if (newUserId != null && !kIsWeb) {
      await NotificationService.refreshReminders();
      await StockNotificationService.refreshAll();
    }

    if (newUserId != null) {
      try {
        await SyncService().verifierMedicamentsLocaux();
        await SyncService().synchroniserMedicaments();
        await SyncService().synchroniserTraitements();
        await SyncService().synchroniserPrisesPlanifiees();
        await SyncService().synchroniserStockMouvements();

        debugPrint('Synchronisation terminée.');
      } catch (e) {
        debugPrint('Erreur synchronisation: $e');
      }
    }
  }

  Future<void> _cancelTreatmentNotifications(
    String userId,
  ) async {
    final pending =
        await NotificationService.notifications
            .pendingNotificationRequests();

    final prefix = 'traitement_rappel:$userId:';

    for (final notification in pending) {
      if (notification.payload?.startsWith(prefix) ?? false) {
        await NotificationService.notifications.cancel(
          id: notification.id,
        );
      }
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: appLocale,
      builder: (context, locale, child) {
        return ValueListenableBuilder<ThemeMode>(
          valueListenable: appThemeMode,
          builder: (context, themeMode, child) {
            return MaterialApp.router(
              title: 'Suivi Traitement',
              debugShowCheckedModeBanner: false,
              locale: locale,
              themeMode: themeMode,
              supportedLocales: const [
                Locale('fr'),
                Locale('ar'),
                Locale('en'),
              ],
              localizationsDelegates: [
                ...AppLocalizations.localizationsDelegates,
                ...GlobalMaterialLocalizations.delegates,
              ],
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF6B9B83),
                  brightness: Brightness.light,
                ),
              ),
              darkTheme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF6B9B83),
                  brightness: Brightness.dark,
                ),
              ),
              routerConfig: _router,
            );
          },
        );
      },
    );
  }
}

class MainNavigationScreen extends StatelessWidget {
  final String location;
  final Widget child;

  const MainNavigationScreen({
    super.key,
    required this.location,
    required this.child,
  });

  int get selectedIndex {
    switch (location) {
      case '/statistiques':
        return 1;
      case '/parametres':
        return 2;
      case '/apropos':
        return 3;
      default:
        return 0;
    }
  }

  static const List<String> routes = [
    '/',
    '/statistiques',
    '/parametres',
    '/apropos',
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          context.go(routes[index]);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart_rounded),
            label: l.navStatistics,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: l.navSettings,
          ),
          NavigationDestination(
            icon: const Icon(Icons.info_outline_rounded),
            selectedIcon: const Icon(Icons.info_rounded),
            label: l.navAbout,
          ),
        ],
      ),
    );
  }
}
