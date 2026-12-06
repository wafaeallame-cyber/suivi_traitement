
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminNotificationsScreen extends StatefulWidget {
  const AdminNotificationsScreen({super.key});

  @override
  State<AdminNotificationsScreen> createState() =>
      _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState
    extends State<AdminNotificationsScreen> {
  static const Color green = Color(0xFF397D70);
  static const Color darkGreen = Color(0xFF24594F);
  static const Color background = Color(0xFFF4F7F6);

  final _supabase = Supabase.instance.client;

  RealtimeChannel? _notificationsChannel;

  bool _loading = true;
  bool _updating = false;
  String? _error;

  List<Map<String, dynamic>> _notifications = [];

  int get _unreadCount =>
      _notifications.where((n) => n['is_read'] != true).length;

  @override
  void initState() {
    super.initState();
    _chargerNotifications();
    _ecouterNotifications();
  }

  // Chargement des notifications
  Future<void> _chargerNotifications({
    bool showLoading = true,
  }) async {
    if (!mounted) return;

    setState(() {
      if (showLoading) _loading = true;
      _error = null;
    });

    try {
      final response = await _supabase
          .from('admin_notifications')
          .select()
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        _notifications =
            List<Map<String, dynamic>>.from(response);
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

  // Ecoute des nouvelles notifications en temps réel
  void _ecouterNotifications() {
    _notificationsChannel = _supabase
        .channel('admin-notifications')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'admin_notifications',
          callback: (payload) {
            if (mounted) {
              _chargerNotifications(showLoading: false);
            }
          },
        )
        .subscribe();
  }

  // Marquer une notification comme lue
  Future<void> _marquerCommeLue(
    Map<String, dynamic> notification,
  ) async {
    if (notification['is_read'] == true) return;

    try {
      await _supabase
          .from('admin_notifications')
          .update({'is_read': true})
          .eq('id', notification['id']);

      if (!mounted) return;

      setState(() {
        final index = _notifications.indexWhere(
          (n) => n['id'] == notification['id'],
        );

        if (index != -1) {
          _notifications[index]['is_read'] = true;
        }
      });
    } catch (e) {
      _showMessage('Impossible de modifier la notification.');
    }
  }

  // Marquer toutes les notifications comme lues
  Future<void> _marquerToutCommeLu() async {
    if (_unreadCount == 0 || _updating) return;

    setState(() => _updating = true);

    try {
      await _supabase
          .from('admin_notifications')
          .update({'is_read': true})
          .eq('is_read', false);

      if (!mounted) return;

      setState(() {
        for (final notification in _notifications) {
          notification['is_read'] = true;
        }
        _updating = false;
      });

      _showMessage('Toutes les notifications sont lues.');
    } catch (e) {
      if (!mounted) return;

      setState(() => _updating = false);
      _showMessage('Impossible de modifier les notifications.');
    }
  }

  // Supprimer une notification
  Future<void> _supprimerNotification(
    Map<String, dynamic> notification,
  ) async {
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la notification ?'),
        content: const Text(
          'Cette notification sera supprimée définitivement.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmer != true) return;

    try {
      await _supabase
          .from('admin_notifications')
          .delete()
          .eq('id', notification['id']);

      if (!mounted) return;

      setState(() {
        _notifications.removeWhere(
          (n) => n['id'] == notification['id'],
        );
      });

      _showMessage('Notification supprimée.');
    } catch (e) {
      _showMessage('Impossible de supprimer la notification.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Titre selon le type d'événement
  String _titre(String eventType) {
    switch (eventType) {
      case 'medicaments_insert':
        return 'Nouveau médicament';
      case 'medicaments_delete':
        return 'Médicament supprimé';
      case 'traitements_insert':
        return 'Nouveau traitement';
      case 'traitements_delete':
        return 'Traitement supprimé';
      case 'stock_mouvements_insert':
        return 'Mouvement de stock';
      default:
        return 'Notification administrative';
    }
  }

  IconData _icone(String entityType, String eventType) {
    if (entityType == 'medicaments') {
      return eventType.endsWith('delete')
          ? Icons.medication_outlined
          : Icons.medication_rounded;
    }

    if (entityType == 'traitements') {
      return Icons.medical_services_rounded;
    }

    if (entityType == 'stock_mouvements') {
      return Icons.inventory_2_rounded;
    }

    return Icons.notifications_active_rounded;
  }

  Color _couleur(String entityType, String eventType) {
    if (eventType.endsWith('delete')) {
      return Colors.redAccent;
    }

    if (entityType == 'stock_mouvements') {
      return Colors.orange;
    }

    if (entityType == 'traitements') {
      return const Color(0xFF5687B5);
    }

    return green;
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? null : background,
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_unreadCount > 0)
            IconButton(
              tooltip: 'Tout marquer comme lu',
              onPressed:
                  _updating ? null : _marquerToutCommeLu,
              icon: const Icon(Icons.done_all_rounded),
            ),
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _loading
                ? null
                : () => _chargerNotifications(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError(theme)
              : RefreshIndicator(
                  onRefresh: _chargerNotifications,
                  child: ListView(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 20),
                      if (_notifications.isEmpty)
                        _buildEmpty(theme)
                      else ...[
                        Row(
                          children: [
                            const Text(
                              'Toutes les notifications',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${_notifications.length} au total',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ..._notifications.map(
                          (item) => _notificationCard(
                            item,
                            theme,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [green, darkGreen],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: green.withValues(alpha: 0.18),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white24,
            child: Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Centre de notifications',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_notifications.length} notification(s) enregistrée(s)',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$_unreadCount non lue(s)',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (_unreadCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                '$_unreadCount',
                style: const TextStyle(
                  color: darkGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _notificationCard(
    Map<String, dynamic> item,
    ThemeData theme,
  ) {
    final eventType =
        item['event_type']?.toString() ?? '';
    final entityType =
        item['entity_type']?.toString() ?? '';
    final isRead = item['is_read'] == true;
    final color = _couleur(entityType, eventType);

    return Card(
      elevation: 0,
      color: theme.cardColor,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(
          color: isRead
              ? theme.dividerColor.withValues(alpha: 0.2)
              : green.withValues(alpha: 0.45),
          width: isRead ? 1 : 1.3,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                _icone(entityType, eventType),
                color: color,
                size: 23,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: InkWell(
                onTap: isRead
                    ? null
                    : () => _marquerCommeLue(item),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item['title']?.toString() ??
                                _titre(eventType),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (!isRead)
                          Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: green,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      item['message']?.toString() ?? '',
                      style:
                          theme.textTheme.bodyMedium?.copyWith(
                        height: 1.4,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 13,
                          color: theme.hintColor,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            _formatDate(item['created_at']),
                            style: theme.textTheme.bodySmall
                                ?.copyWith(fontSize: 10),
                          ),
                        ),
                        Text(
                          isRead ? 'Lue' : 'Non lue',
                          style: TextStyle(
                            color:
                                isRead ? theme.hintColor : green,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 5),
            PopupMenuButton<String>(
              tooltip: 'Options',
              onSelected: (value) {
                if (value == 'read') {
                  _marquerCommeLue(item);
                } else if (value == 'delete') {
                  _supprimerNotification(item);
                }
              },
              itemBuilder: (context) => [
                if (!isRead)
                  const PopupMenuItem(
                    value: 'read',
                    child: Row(
                      children: [
                        Icon(Icons.done_rounded, size: 19),
                        SizedBox(width: 9),
                        Text('Marquer comme lue'),
                      ],
                    ),
                  ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red,
                        size: 19,
                      ),
                      SizedBox(width: 9),
                      Text('Supprimer'),
                    ],
                  ),
                ),
              ],
              child: Icon(
                Icons.more_vert_rounded,
                color: theme.hintColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(top: 85),
      child: Column(
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 65,
            color: theme.hintColor,
          ),
          const SizedBox(height: 15),
          const Text(
            'Aucune notification',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Les nouvelles activités apparaîtront ici.',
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
              size: 48,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 14),
            const Text(
              'Impossible de charger les notifications',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () => _chargerNotifications(),
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    final channel = _notificationsChannel;
    if (channel != null) {
      _supabase.removeChannel(channel);
    }
    super.dispose();
  }
}
