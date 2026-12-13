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
    publishableKey: 'sb_publishable_fwuMSW8jHsL6MbNEwUvPVg_5hkMUfYi',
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
      GoRoute(path: '/login', builder: (context, state) => const AuthScreen()),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainNavigationScreen(location: state.uri.path, child: child);
        },
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          GoRoute(
            path: '/statistiques',
            builder: (context, state) => const StatistiquesScreen(),
          ),
          GoRoute(
            path: '/parametres',
            builder: (context, state) => const ParametresScreen(),
          ),
          GoRoute(
            path: '/apropos',
            builder: (context, state) => const AProposScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/ajout',
        builder: (context, state) => const MedicamentFormScreen(),
      ),
      GoRoute(
        path: '/edition',
        builder: (context, state) =>
            MedicamentFormScreen(medicament: state.extra as Medicament?),
      ),
      GoRoute(
        path: '/medicament/detail',
        builder: (context, state) =>
            MedicamentDetailScreen(medicament: state.extra as Medicament),
      ),
      GoRoute(
        path: '/traitement/ajout',
        builder: (context, state) => const TraitementFormScreen(),
      ),
      GoRoute(
        path: '/traitement/edition',
        builder: (context, state) =>
            TraitementFormScreen(traitement: state.extra as Traitement),
      ),
      GoRoute(
        path: '/traitement/detail',
        builder: (context, state) =>
            TraitementDetailScreen(traitement: state.extra as Traitement),
      ),
      GoRoute(
        path: '/profil',
        builder: (context, state) => const ProfileScreen(),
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
    _activeUserId = Supabase.instance.client.auth.currentUser?.id;

    _subscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      data,
    ) {
      _accountChangeQueue = _accountChangeQueue
          .then((_) => _handleAuthChange(data))
          .catchError((Object error, StackTrace stackTrace) {
            debugPrint('Erreur changement de compte: $error');
          });

      notifyListeners();
    });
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

      await StockNotificationService.cancelForUser(previousUserId);
    }

    if (newUserId != null && !kIsWeb) {
      await NotificationService.refreshReminders();
      await StockNotificationService.refreshAll();
    }

    if (newUserId != null) {
      try {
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

  Future<void> _cancelTreatmentNotifications(String userId) async {
    final pending = await NotificationService.notifications
        .pendingNotificationRequests();

    final prefix = 'traitement_rappel:$userId:';

    for (final notification in pending) {
      if (notification.payload?.startsWith(prefix) ?? false) {
        await NotificationService.notifications.cancel(id: notification.id);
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
              theme: buildAppTheme(Brightness.light),
              darkTheme: buildAppTheme(Brightness.dark),
              routerConfig: _router,
            );
          },
        );
      },
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final String location;
  final Widget child;

  const MainNavigationScreen({
    super.key,
    required this.location,
    required this.child,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  bool _sidebarCollapsed = false;

  int get selectedIndex {
    switch (widget.location) {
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

  Future<void> _signOut() async {
    final l = AppLocalizations.of(context)!;
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.logout_rounded,
          color: Theme.of(dialogContext).colorScheme.error,
        ),
        title: Text(l.logout),
        content: Text(l.logoutConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l.logout),
          ),
        ],
      ),
    );

    if (shouldSignOut != true || !mounted) return;

    try {
      await Supabase.instance.client.auth.signOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${l.error}: $error')));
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return Scaffold(
            body: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  width: _sidebarCollapsed ? 82 : 264,
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    border: BorderDirectional(
                      end: BorderSide(
                        color: colorScheme.outlineVariant.withValues(
                          alpha: 0.55,
                        ),
                      ),
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        _sidebarCollapsed ? 10 : 18,
                        22,
                        _sidebarCollapsed ? 10 : 18,
                        18,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_sidebarCollapsed) ...[
                            Center(child: _buildBrandIcon(colorScheme)),
                            const SizedBox(height: 8),
                            IconButton(
                              tooltip: l.showMenu,
                              onPressed: () {
                                setState(() => _sidebarCollapsed = false);
                              },
                              icon: const Icon(Icons.menu_open_rounded),
                            ),
                          ] else
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 0, 4, 26),
                              child: Row(
                                children: [
                                  _buildBrandIcon(colorScheme),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      l.appTitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            height: 1.15,
                                          ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: l.hideMenu,
                                    onPressed: () {
                                      setState(() => _sidebarCollapsed = true);
                                    },
                                    icon: const Icon(Icons.menu_open_rounded),
                                  ),
                                ],
                              ),
                            ),
                          if (!_sidebarCollapsed)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                              child: Text(
                                l.homeHeroTitle,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          _SidebarItem(
                            label: l.home,
                            icon: Icons.home_outlined,
                            selectedIcon: Icons.home_rounded,
                            selected: selectedIndex == 0,
                            collapsed: _sidebarCollapsed,
                            onTap: () => context.go(routes[0]),
                          ),
                          _SidebarItem(
                            label: l.navStatistics,
                            icon: Icons.bar_chart_outlined,
                            selectedIcon: Icons.bar_chart_rounded,
                            selected: selectedIndex == 1,
                            collapsed: _sidebarCollapsed,
                            onTap: () => context.go(routes[1]),
                          ),
                          _SidebarItem(
                            label: l.navSettings,
                            icon: Icons.settings_outlined,
                            selectedIcon: Icons.settings_rounded,
                            selected: selectedIndex == 2,
                            collapsed: _sidebarCollapsed,
                            onTap: () => context.go(routes[2]),
                          ),
                          _SidebarItem(
                            label: l.navAbout,
                            icon: Icons.info_outline_rounded,
                            selectedIcon: Icons.info_rounded,
                            selected: selectedIndex == 3,
                            collapsed: _sidebarCollapsed,
                            onTap: () => context.go(routes[3]),
                          ),
                          const Spacer(),
                          Divider(
                            color: colorScheme.outlineVariant.withValues(
                              alpha: 0.55,
                            ),
                          ),
                          if (!_sidebarCollapsed)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                              child: Text(
                                l.homeHeroDescription,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          _SidebarItem(
                            label: l.logout,
                            icon: Icons.logout_rounded,
                            selectedIcon: Icons.logout_rounded,
                            selected: false,
                            collapsed: _sidebarCollapsed,
                            destructive: true,
                            onTap: _signOut,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(child: widget.child),
              ],
            ),
          );
        }

        return Scaffold(
          body: widget.child,
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) => context.go(routes[index]),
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
      },
    );
  }

  Widget _buildBrandIcon(ColorScheme colorScheme) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        Icons.medication_rounded,
        color: colorScheme.onPrimaryContainer,
        size: 25,
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final bool collapsed;
  final bool destructive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.collapsed,
    this.destructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = destructive
        ? colors.error
        : selected
        ? colors.primary
        : colors.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Tooltip(
        message: label,
        child: Material(
          color: selected
              ? colors.primaryContainer.withValues(alpha: 0.72)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: collapsed ? 0 : 14,
                vertical: 13,
              ),
              child: Row(
                mainAxisAlignment: collapsed
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  Icon(
                    selected ? selectedIcon : icon,
                    color: foreground,
                    size: 21,
                  ),
                  if (!collapsed) ...[
                    const SizedBox(width: 13),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: selected ? colors.onSurface : foreground,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (selected)
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 19,
                        color: colors.primary,
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
