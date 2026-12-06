
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminHistoryScreen extends StatefulWidget {
  const AdminHistoryScreen({super.key});

  @override
  State<AdminHistoryScreen> createState() =>
      _AdminHistoryScreenState();
}

class _AdminHistoryScreenState extends State<AdminHistoryScreen> {
  static const Color green = Color(0xFF397D70);

  bool _loading = true;
  String? _error;

  List<Map<String, dynamic>> _logs = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await Supabase.instance.client.functions
          .invoke('list-admin-actions');

      if (response.status != 200) {
        throw Exception('Erreur serveur : ${response.status}');
      }

      final result = response.data;

      if (result is! Map || result['logs'] is! List) {
        throw Exception('Réponse serveur invalide');
      }

      final loadedLogs =
          (result['logs'] as List).map((item) {
        return Map<String, dynamic>.from(item as Map);
      }).toList();

      if (!mounted) return;

      setState(() {
        _logs = loadedLogs;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _actionLabel(String action) {
    switch (action) {
      case 'update_role':
        return 'Modification du rôle';
      case 'disable_user':
        return 'Désactivation du compte';
      case 'enable_user':
        return 'Activation du compte';
      case 'delete_user':
        return 'Suppression du compte';
      default:
        return 'Autre opération';
    }
  }

  IconData _actionIcon(String action) {
    switch (action) {
      case 'update_role':
        return Icons.admin_panel_settings_rounded;
      case 'disable_user':
        return Icons.block_rounded;
      case 'enable_user':
        return Icons.check_circle_rounded;
      case 'delete_user':
        return Icons.delete_forever_rounded;
      default:
        return Icons.history_rounded;
    }
  }

  Color _actionColor(String action) {
    switch (action) {
      case 'update_role':
        return Colors.orange;
      case 'disable_user':
        return Colors.red;
      case 'enable_user':
        return Colors.green;
      case 'delete_user':
        return Colors.redAccent;
      default:
        return green;
    }
  }

  String _formatDate(dynamic value) {
    if (value == null) return 'Date inconnue';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return 'Date inconnue';

    final local = date.toLocal();

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year} à '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  String _userName(dynamic user) {
    if (user is! Map) return 'Utilisateur inconnu';

    final name = user['full_name']?.toString().trim() ?? '';
    final email = user['email']?.toString().trim() ?? '';

    if (name.isNotEmpty) return name;
    if (email.isNotEmpty) return email;

    return 'Utilisateur inconnu';
  }

  String _userEmail(dynamic user) {
    if (user is! Map) return '';

    final email = user['email']?.toString().trim() ?? '';
    return email;
  }

  String _actionDetails(Map<String, dynamic> log) {
    final details = log['details'];

    if (details is! Map) return '';

    switch (log['action']) {
      case 'update_role':
        final oldRole = details['old_role'] ?? '?';
        final newRole = details['new_role'] ?? '?';

        return 'Ancien rôle : $oldRole  →  Nouveau rôle : $newRole';

      case 'disable_user':
        return 'Le compte a été désactivé';

      case 'enable_user':
        return 'Le compte a été activé';

      case 'delete_user':
        return 'ID : ${details['deleted_user_id'] ?? 'Inconnu'}';

      default:
        return '';
    }
  }

  Widget _buildSummary(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: green.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: green.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: green.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.history_rounded,
              color: green,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Historique des opérations',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Suivi des actions effectuées par les administrateurs',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '${_logs.length}',
            style: const TextStyle(
              color: green,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfo({
    required String label,
    required String name,
    required String email,
    required IconData icon,
    required ThemeData theme,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 17,
          color: theme.hintColor,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              if (email.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  email,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 10,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLogCard(
    Map<String, dynamic> log,
    ThemeData theme,
  ) {
    final action = log['action']?.toString() ?? '';
    final color = _actionColor(action);

    final admin = log['admin'];
    final target = log['target'];

    return Card(
      elevation: 0,
      color: theme.cardColor,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: theme.dividerColor.withValues(alpha: 0.20),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    _actionIcon(action),
                    color: color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    _actionLabel(action),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Action',
                    style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _buildUserInfo(
              label: 'Administrateur',
              name: _userName(admin),
              email: _userEmail(admin),
              icon: Icons.admin_panel_settings_outlined,
              theme: theme,
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1),
            ),

            _buildUserInfo(
              label: 'Utilisateur concerné',
              name: _userName(target),
              email: _userEmail(target),
              icon: Icons.person_outline_rounded,
              theme: theme,
            ),

            if (_actionDetails(log).isNotEmpty) ...[
              const SizedBox(height: 13),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _actionDetails(log),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 14),

            Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 15,
                  color: theme.hintColor,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatDate(log['created_at']),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 65),
      child: Column(
        children: [
          Icon(
            Icons.history_toggle_off_rounded,
            size: 58,
            color: theme.hintColor,
          ),
          const SizedBox(height: 15),
          const Text(
            'Aucune opération enregistrée',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 7),
          Text(
            'Les actions administratives apparaîtront ici.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildError(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.redAccent,
              size: 48,
            ),
            const SizedBox(height: 14),
            const Text(
              'Erreur de chargement',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'Une erreur est survenue',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _loadLogs,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Historique des actions',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Journal des opérations administratives',
              style: TextStyle(fontSize: 10),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _loading ? null : _loadLogs,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _error != null
              ? _buildError(theme)
              : RefreshIndicator(
                  onRefresh: _loadLogs,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildSummary(theme),
                      const SizedBox(height: 22),

                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Activités récentes',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            '100 maximum',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),

                      const SizedBox(height: 13),

                      if (_logs.isEmpty)
                        _buildEmpty(theme),

                      ..._logs.map(
                        (log) => _buildLogCard(log, theme),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }
}
