import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_users_screen.dart';
import 'admin_history_screen.dart';
import 'admin_notifications_screen.dart';
import 'admin_medicaments_screen.dart';
import 'admin_traitements_screen.dart';
import 'admin_profile_screen.dart';
import 'admin_statistics_screen.dart';
import 'parametres_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final supabase = Supabase.instance.client;

  static const Color green = Color(0xFF397D70);
  static const Color darkGreen = Color(0xFF24594F);
  static const Color background = Color(0xFFF4F7F6);
  static const Color navy = Color(0xFF243B4A);

  bool _loading = true;
  String? _error;

  int _totalUsers = 0;
  int _totalMedicaments = 0;
  int _traitementsActifs = 0;
  int _unreadNotifications = 0;

  List<Map<String, dynamic>> _recentLogs = [];
  List<Map<String, dynamic>> _recentNotifications = [];

  RealtimeChannel? _notificationsChannel;

  @override
  void initState() {
    super.initState();
    _chargerDashboard();
    _ecouterNotifications();
  }

  // =========================
  // CHARGEMENT DASHBOARD
  // =========================

  Future<void> _chargerDashboard() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final results = await Future.wait<dynamic>([
        supabase.functions.invoke('list-users'),
        supabase.from('medicaments').select('id'),
        supabase.from('traitements').select('id, actif'),
        supabase
            .from('admin_action_logs')
            .select()
            .order('created_at', ascending: false)
            .limit(5),
        supabase
            .from('admin_notifications')
            .select()
            .order('created_at', ascending: false)
            .limit(5),
        supabase.from('admin_notifications').select('id').eq('is_read', false),
      ]);

      final usersData = results[0].data;

      final List<dynamic> users = usersData is Map && usersData['users'] is List
          ? usersData['users'] as List
          : [];

      final medicaments = List<Map<String, dynamic>>.from(results[1] as List);

      final traitements = List<Map<String, dynamic>>.from(results[2] as List);

      final logs = List<Map<String, dynamic>>.from(results[3] as List);

      final notifications = List<Map<String, dynamic>>.from(results[4] as List);

      final unread = results[5] as List;

      if (!mounted) return;

      setState(() {
        _totalUsers = users.length;
        _totalMedicaments = medicaments.length;

        _traitementsActifs = traitements
            .where((t) => t['actif'] == true)
            .length;

        _recentLogs = logs;
        _recentNotifications = notifications;
        _unreadNotifications = unread.length;

        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'Impossible de charger les données.';
      });

      debugPrint('Erreur Dashboard : $e');
    }
  }

  // =========================
  // REALTIME NOTIFICATIONS
  // =========================

  void _ecouterNotifications() {
    _notificationsChannel = supabase
        .channel('admin_dashboard_notifications')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'admin_notifications',
          callback: (payload) {
            _chargerDashboard();
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    if (_notificationsChannel != null) {
      supabase.removeChannel(_notificationsChannel!);
    }
    super.dispose();
  }

  // =========================
  // NAVIGATION
  // =========================

  void _ouvrirUtilisateurs() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
    );
  }

  void _ouvrirHistorique() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminHistoryScreen()),
    );
  }

  Future<void> _ouvrirNotifications() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminNotificationsScreen()),
    );

    if (!mounted) return;
    _chargerDashboard();
  }

  void _ouvrirMedicaments() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminMedicamentsScreen()),
    );
  }

  void _ouvrirTraitements() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminTraitementsScreen()),
    );
  }

  void _ouvrirStatistiques() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminStatisticsScreen()),
    );
  }

  void _ouvrirProfil() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminProfileScreen()),
    );
  }

  void _ouvrirParametres() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ParametresScreen()),
    );
  }

  // =========================
  // DECONNEXION
  // =========================

  Future<void> _deconnexion() async {
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: green),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );

    if (confirmer != true || !mounted) return;

    try {
      await supabase.auth.signOut();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de déconnexion : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =========================
  // FORMAT DATE
  // =========================

  String _formaterDate(dynamic value) {
    if (value == null) return 'Date inconnue';

    final date = DateTime.tryParse(value.toString())?.toLocal();

    if (date == null) return 'Date inconnue';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} à '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  // =========================
  // TRADUCTION DES ACTIVITES
  // =========================

  String _traduireActivite(String action) {
    const traductions = {
      'update_role': 'Modification du rôle',
      'create_user': 'Ajout d’un utilisateur',
      'delete_user': 'Suppression d’un utilisateur',
      'disable_user': 'Désactivation d’un compte',
      'enable_user': 'Activation d’un compte',
      'add_medicament': 'Ajout d’un médicament',
      'update_medicament': 'Modification d’un médicament',
      'delete_medicament': 'Suppression d’un médicament',
      'add_traitement': 'Ajout d’un traitement',
      'update_traitement': 'Modification d’un traitement',
      'delete_traitement': 'Suppression d’un traitement',
      'send_notification': 'Envoi d’une notification',
    };

    return traductions[action] ?? action;
  }

  String _traduireDetails(dynamic details) {
    if (details is! Map) {
      return details?.toString() ?? '';
    }

    final valeurs = <String>[];

    details.forEach((key, value) {
      String cle = key.toString();
      String valeur = value.toString();

      if (cle == 'old_role') {
        cle = 'Ancien rôle';
      } else if (cle == 'new_role') {
        cle = 'Nouveau rôle';
      }

      if (valeur == 'admin') {
        valeur = 'Administrateur';
      } else if (valeur == 'user') {
        valeur = 'Utilisateur';
      }

      valeurs.add('$cle : $valeur');
    });

    return valeurs.join(' • ');
  }

  // =========================
  // BUILD
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.menu_rounded, color: navy),
          ),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Administration',
              style: TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Vue générale de votre application',
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: _ouvrirNotifications,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: navy,
                  size: 25,
                ),
                if (_unreadNotifications > 0)
                  Positioned(right: -7, top: -5, child: _notificationBadge()),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _chargerDashboard,
            icon: const Icon(Icons.refresh_rounded, color: navy),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: RefreshIndicator(
        color: green,
        onRefresh: _chargerDashboard,
        child: _loading
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 220),
                  Center(child: CircularProgressIndicator(color: green)),
                ],
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 900;
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      isWide ? 32 : 16,
                      18,
                      isWide ? 32 : 16,
                      30,
                    ),
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1180),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildWelcome(),
                              const SizedBox(height: 25),
                              if (_error != null) ...[
                                _buildError(),
                                const SizedBox(height: 20),
                              ],
                              _sectionHeader('Vue d’ensemble'),
                              const SizedBox(height: 14),
                              _buildOverview(),
                              const SizedBox(height: 27),
                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _sectionHeader('Activité récente'),
                                          const SizedBox(height: 12),
                                          _buildRecentActivity(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 20),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _sectionHeader(
                                            'Notifications récentes',
                                          ),
                                          const SizedBox(height: 12),
                                          _buildRecentNotifications(),
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                _sectionHeader('Activité récente'),
                                const SizedBox(height: 12),
                                _buildRecentActivity(),
                                const SizedBox(height: 27),
                                _sectionHeader('Notifications récentes'),
                                const SizedBox(height: 12),
                                _buildRecentNotifications(),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  // =========================
  // ERROR
  // =========================

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _error!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: _chargerDashboard,
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  // =========================
  // NOTIFICATION BADGE
  // =========================

  Widget _notificationBadge() {
    return Container(
      padding: const EdgeInsets.all(4),
      constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
      decoration: const BoxDecoration(
        color: Colors.red,
        shape: BoxShape.circle,
      ),
      child: Text(
        _unreadNotifications > 99 ? '99+' : '$_unreadNotifications',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // =========================
  // DRAWER
  // =========================

  Widget _buildDrawer() {
    final email = supabase.auth.currentUser?.email ?? 'Administrateur';

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 30, 22, 25),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [darkGreen, green],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 29,
                    backgroundColor: Colors.white24,
                    child: Icon(
                      Icons.admin_panel_settings_rounded,
                      color: Colors.white,
                      size: 33,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Administration',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    email,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'ADMINISTRATEUR',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 12),
                children: [
                  _drawerItem(
                    icon: Icons.dashboard_rounded,
                    title: 'Tableau de bord',
                    selected: true,
                    onTap: () => Navigator.pop(context),
                  ),
                  _drawerItem(
                    icon: Icons.people_alt_rounded,
                    title: 'Gestion des utilisateurs',
                    onTap: () {
                      Navigator.pop(context);
                      _ouvrirUtilisateurs();
                    },
                  ),
                  _drawerItem(
                    icon: Icons.medication_rounded,
                    title: 'Gestion des médicaments',
                    onTap: () {
                      Navigator.pop(context);
                      _ouvrirMedicaments();
                    },
                  ),
                  _drawerItem(
                    icon: Icons.medical_services_rounded,
                    title: 'Gestion des traitements',
                    onTap: () {
                      Navigator.pop(context);
                      _ouvrirTraitements();
                    },
                  ),
                  _drawerItem(
                    icon: Icons.bar_chart_rounded,
                    title: 'Statistiques et rapports',
                    onTap: () {
                      Navigator.pop(context);
                      _ouvrirStatistiques();
                    },
                  ),
                  _drawerItem(
                    icon: Icons.history_rounded,
                    title: 'Historique des activités',
                    onTap: () {
                      Navigator.pop(context);
                      _ouvrirHistorique();
                    },
                  ),
                  _drawerItem(
                    icon: Icons.notifications_active_outlined,
                    title: 'Notifications',
                    badgeCount: _unreadNotifications,
                    onTap: () {
                      Navigator.pop(context);
                      _ouvrirNotifications();
                    },
                  ),
                  const Divider(height: 25),
                  _drawerItem(
                    icon: Icons.account_circle_outlined,
                    title: 'Mon profil',
                    onTap: () {
                      Navigator.pop(context);
                      _ouvrirProfil();
                    },
                  ),
                  _drawerItem(
                    icon: Icons.settings_outlined,
                    title: 'Paramètres',
                    onTap: () {
                      Navigator.pop(context);
                      _ouvrirParametres();
                    },
                  ),
                  _drawerItem(
                    icon: Icons.logout_rounded,
                    title: 'Déconnexion',
                    onTap: () {
                      Navigator.pop(context);
                      _deconnexion();
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, color: green),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Suivi Traitement • Administration',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool selected = false,
    int badgeCount = 0,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: ListTile(
        onTap: onTap,
        selected: selected,
        selectedTileColor: green.withValues(alpha: 0.10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, color: selected ? green : Colors.grey.shade600),
        title: Text(
          title,
          style: TextStyle(
            color: selected ? darkGreen : navy,
            fontSize: 13,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        trailing: badgeCount > 0
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : selected
            ? const Icon(Icons.circle, color: green, size: 8)
            : null,
      ),
    );
  }

  // =========================
  // WELCOME
  // =========================

  Widget _buildWelcome() {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [darkGreen, green],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: green.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bienvenue, Administrateur !',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 9),
                Text(
                  'Suivez l’activité et l’état général de votre application.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 15),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Espace sécurisé',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.17),
              borderRadius: BorderRadius.circular(19),
            ),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: Colors.white,
              size: 38,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // SECTION HEADER
  // =========================

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: navy,
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // =========================
  // OVERVIEW
  // =========================

  Widget _buildOverview() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 520
            ? 3
            : 2;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: constraints.maxWidth >= 900 ? 1.75 : 1.45,
          children: [
            _statCard(
              title: 'Utilisateurs',
              value: _totalUsers,
              icon: Icons.people_alt_outlined,
              color: green,
            ),
            _statCard(
              title: 'Médicaments',
              value: _totalMedicaments,
              icon: Icons.medication_outlined,
              color: const Color(0xFF5798C5),
            ),
            _statCard(
              title: 'Traitements actifs',
              value: _traitementsActifs,
              icon: Icons.medical_services_outlined,
              color: const Color(0xFF9B79C5),
            ),
            _statCard(
              title: 'Notifications non lues',
              value: _unreadNotifications,
              icon: Icons.notifications_active_outlined,
              color: const Color(0xFFD66B6B),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.13)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const Spacer(),
              Text(
                '$value',
                style: TextStyle(
                  color: color,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Text(
            title,
            style: const TextStyle(
              color: navy,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // RECENT ACTIVITY
  // =========================

  Widget _buildRecentActivity() {
    if (_recentLogs.isEmpty) {
      return _emptyCard(Icons.history, 'Aucune activité récente');
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: _recentLogs.map((log) {
          final action = log['action']?.toString() ?? 'Opération';

          final description = _traduireDetails(log['details']);

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: green.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.history_rounded,
                    color: green,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _traduireActivite(action),
                        style: const TextStyle(
                          color: navy,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        _formaterDate(log['created_at']),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // =========================
  // RECENT NOTIFICATIONS
  // =========================

  Widget _buildRecentNotifications() {
    if (_recentNotifications.isEmpty) {
      return _emptyCard(
        Icons.notifications_none,
        'Aucune notification récente',
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: _recentNotifications.map((notification) {
          final title = notification['title']?.toString() ?? 'Notification';

          final message = notification['message']?.toString() ?? '';

          final isRead = notification['is_read'] == true;

          return InkWell(
            onTap: _ouvrirNotifications,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 19,
                    backgroundColor: isRead
                        ? Colors.grey.withValues(alpha: 0.10)
                        : green.withValues(alpha: 0.12),
                    child: Icon(
                      isRead
                          ? Icons.notifications_none
                          : Icons.notifications_active_outlined,
                      color: isRead ? Colors.grey : green,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: navy,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (message.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            message,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          _formaterDate(notification['created_at']),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isRead)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(top: 5),
                      decoration: const BoxDecoration(
                        color: green,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // =========================
  // EMPTY STATE
  // =========================

  Widget _emptyCard(IconData icon, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: Colors.grey.shade400),
          const SizedBox(height: 9),
          Text(
            message,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
