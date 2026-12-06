
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const UserDetailsScreen({
    super.key,
    required this.user,
  });

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  static const Color green = Color(0xFF397D70);
  static const Color darkGreen = Color(0xFF24594F);
  static const Color navy = Color(0xFF243B4A);
  static const Color background = Color(0xFFF4F7F6);

  late String role;
  late bool isDisabled;

  Map<String, dynamic> userDetails = {};
  Map<String, dynamic> statistics = {};

  bool isLoading = true;
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();

    userDetails = Map<String, dynamic>.from(widget.user);
    role = widget.user['role']?.toString() ?? 'user';
    isDisabled = widget.user['disabled'] == true;

    _loadDetails();
  }

  Future<void> _loadDetails() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final response =
          await Supabase.instance.client.functions.invoke(
        'get-user-details',
        body: {'user_id': widget.user['id']},
      );

      if (response.status != 200 || response.data is! Map) {
        throw Exception('Impossible de charger les informations.');
      }

      final data = Map<String, dynamic>.from(response.data);

      if (data['success'] != true) {
        throw Exception('Erreur lors du chargement.');
      }

      if (!mounted) return;

      setState(() {
        if (data['user'] is Map) {
          userDetails = {
            ...userDetails,
            ...Map<String, dynamic>.from(data['user']),
          };
        }

        if (data['statistics'] is Map) {
          statistics =
              Map<String, dynamic>.from(data['statistics']);
        }

        role = userDetails['role']?.toString() ?? role;
        isDisabled = userDetails['disabled'] == true;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);
      _showMessage('Erreur de chargement : $e', Colors.red);
    }
  }

  String _formatDate(dynamic value, {bool withTime = false}) {
    if (value == null || value.toString().isEmpty) {
      return 'Non disponible';
    }

    final date = DateTime.tryParse(value.toString());
    if (date == null) return 'Non disponible';

    final local = date.toLocal();

    final formatted =
        '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year}';

    if (!withTime) return formatted;

    return '$formatted à '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  int _stat(String key) {
    final value = statistics[key];
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  void _showMessage(String message, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<bool> _confirmAction({
    required String title,
    required String message,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor:
                  destructive ? Colors.red : green,
              foregroundColor: Colors.white,
            ),
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    return result == true;
  }

  Future<void> _changeRole() async {
    final newRole = role == 'admin' ? 'user' : 'admin';

    final confirmed = await _confirmAction(
      title: 'Modifier le rôle',
      message: newRole == 'admin'
          ? 'Voulez-vous donner le rôle Administrateur à cet utilisateur ?'
          : 'Voulez-vous retirer le rôle Administrateur à cet utilisateur ?',
    );

    if (!confirmed || !mounted) return;

    setState(() => isUpdating = true);

    try {
      final response =
          await Supabase.instance.client.functions.invoke(
        'update-user-role',
        body: {
          'user_id': widget.user['id'],
          'role': newRole,
        },
      );

      if (response.status != 200 ||
          response.data is! Map ||
          response.data['success'] != true) {
        throw Exception('La modification a échoué.');
      }

      if (!mounted) return;

      setState(() {
        role = newRole;
        userDetails['role'] = newRole;
        isUpdating = false;
      });

      _showMessage('Rôle modifié avec succès', Colors.green);
    } catch (e) {
      if (!mounted) return;
      setState(() => isUpdating = false);
      _showMessage('Erreur : $e', Colors.red);
    }
  }

  Future<void> _changeStatus() async {
    final newDisabled = !isDisabled;

    final confirmed = await _confirmAction(
      title: newDisabled
          ? 'Désactiver le compte'
          : 'Activer le compte',
      message: newDisabled
          ? 'Voulez-vous vraiment désactiver ce compte ?'
          : 'Voulez-vous réactiver ce compte ?',
    );

    if (!confirmed || !mounted) return;

    setState(() => isUpdating = true);

    try {
      final response =
          await Supabase.instance.client.functions.invoke(
        'toggle-user-status',
        body: {
          'user_id': widget.user['id'],
          'disabled': newDisabled,
        },
      );

      if (response.status != 200 ||
          response.data is! Map ||
          response.data['success'] != true ||
          response.data['disabled'] != newDisabled) {
        throw Exception('La modification du compte a échoué.');
      }

      if (!mounted) return;

      setState(() {
        isDisabled = newDisabled;
        userDetails['disabled'] = newDisabled;
        isUpdating = false;
      });

      _showMessage(
        newDisabled
            ? 'Compte désactivé avec succès'
            : 'Compte activé avec succès',
        Colors.green,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => isUpdating = false);
      _showMessage('Erreur : $e', Colors.red);
    }
  }

  Future<void> _deleteUser() async {
    final confirmed = await _confirmAction(
      title: 'Supprimer le compte',
      message:
          'Voulez-vous vraiment supprimer définitivement '
          'ce compte utilisateur ? Cette action est irréversible.',
      destructive: true,
    );

    if (!confirmed || !mounted) return;

    setState(() => isUpdating = true);

    try {
      final response =
          await Supabase.instance.client.functions.invoke(
        'delete-user',
        body: {'user_id': widget.user['id']},
      );

      if (response.status != 200 ||
          response.data is! Map ||
          response.data['success'] != true) {
        final message = response.data is Map
            ? response.data['message']?.toString()
            : null;

        throw Exception(message ?? 'La suppression a échoué.');
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Utilisateur supprimé avec succès'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => isUpdating = false);
      _showMessage('Erreur : $e', Colors.red);
    }
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13, top: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: green.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: green, size: 19),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: navy,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip({
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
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
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE7EEEB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(height: 13),
          Text(
            '$value',
            style: const TextStyle(
              color: navy,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF657681),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
    Color color = green,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFE7EEEB),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                SelectableText(
                  value,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileCard({
    required String displayName,
    required String email,
    required String avatarUrl,
    required bool isAdmin,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [darkGreen, green],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: green.withValues(alpha: 0.16),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 43,
            backgroundColor: Colors.white.withValues(alpha: 0.18),
            backgroundImage: avatarUrl.isNotEmpty
                ? NetworkImage(avatarUrl)
                : null,
            onBackgroundImageError: avatarUrl.isNotEmpty
                ? (exception, stackTrace) {}
                : null,
            child: avatarUrl.isEmpty
                ? Text(
                    displayName.isNotEmpty
                        ? displayName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 14),
          Text(
            displayName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _statusChip(
                label: isAdmin ? 'Administrateur' : 'Utilisateur',
                color: Colors.white,
                icon: isAdmin
                    ? Icons.shield_rounded
                    : Icons.person_rounded,
              ),
              _statusChip(
                label: isDisabled ? 'Compte désactivé' : 'Compte actif',
                color: isDisabled
                    ? const Color(0xFFFFB4B4)
                    : const Color(0xFFB8F0CE),
                icon: isDisabled
                    ? Icons.block_rounded
                    : Icons.check_circle_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    if (isLoading && statistics.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(25),
        child: Center(
          child: CircularProgressIndicator(color: green),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 4 : 2;
        const spacing = 10.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) /
                columns;

        final cards = [
          _statCard(
            title: 'Médicaments',
            value: _stat('medicaments'),
            icon: Icons.medication_outlined,
            color: green,
          ),
          _statCard(
            title: 'Traitements',
            value: _stat('traitements'),
            icon: Icons.medical_services_outlined,
            color: Colors.blue,
          ),
          _statCard(
            title: 'Prises enregistrées',
            value: _stat('prises'),
            icon: Icons.assignment_turned_in_outlined,
            color: Colors.deepPurple,
          ),
          _statCard(
            title: 'Prises effectuées',
            value: _stat('prises_effectuees'),
            icon: Icons.check_circle_outline,
            color: Colors.green,
          ),
        ];

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map((card) => SizedBox(width: width, child: card))
              .toList(),
        );
      },
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
    Color color = green,
    bool filled = true,
  }) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    if (filled) {
      return SizedBox(
        height: 51,
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: shape,
          ),
        ),
      );
    }

    return SizedBox(
      height: 51,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
          shape: shape,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email =
        userDetails['email']?.toString() ?? 'Sans e-mail';
    final id = userDetails['id']?.toString() ?? 'Inconnu';
    final name =
        userDetails['full_name']?.toString().trim() ?? '';
    final avatarUrl =
        userDetails['avatar_url']?.toString() ?? '';

    final displayName =
        name.isNotEmpty ? name : 'Utilisateur';
    final isAdmin = role == 'admin';

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Détails utilisateur',
          style: TextStyle(
            color: navy,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: isLoading ? null : _loadDetails,
            icon: const Icon(
              Icons.refresh_rounded,
              color: navy,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _loadDetails,
            color: green,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 35),
              children: [
                _profileCard(
                  displayName: displayName,
                  email: email,
                  avatarUrl: avatarUrl,
                  isAdmin: isAdmin,
                ),

                const SizedBox(height: 25),

                _sectionTitle(
                  'Statistiques utilisateur',
                  Icons.analytics_outlined,
                ),

                _buildStatistics(),

                const SizedBox(height: 10),

                _infoCard(
                  icon: Icons.event_busy_outlined,
                  title: 'Prises oubliées',
                  value: _stat('prises_oubliees').toString(),
                  color: Colors.red,
                ),

                const SizedBox(height: 17),

                _sectionTitle(
                  'Informations du compte',
                  Icons.manage_accounts_outlined,
                ),

                _infoCard(
                  icon: Icons.person_outline,
                  title: 'Nom complet',
                  value: name.isNotEmpty ? name : 'Non renseigné',
                ),
                _infoCard(
                  icon: Icons.email_outlined,
                  title: 'Adresse e-mail',
                  value: email,
                ),
                _infoCard(
                  icon: Icons.badge_outlined,
                  title: 'Rôle',
                  value: isAdmin ? 'Administrateur' : 'Utilisateur',
                  color: isAdmin ? Colors.orange : green,
                ),
                _infoCard(
                  icon: Icons.calendar_today_outlined,
                  title: 'Date de création',
                  value: _formatDate(userDetails['created_at']),
                ),
                _infoCard(
                  icon: Icons.login_rounded,
                  title: 'Dernière connexion',
                  value: _formatDate(
                    userDetails['last_sign_in_at'],
                    withTime: true,
                  ),
                ),
                _infoCard(
                  icon: Icons.fingerprint_rounded,
                  title: 'Identifiant utilisateur',
                  value: id,
                ),

                const SizedBox(height: 18),

                _sectionTitle(
                  'Gestion du compte',
                  Icons.settings_outlined,
                ),

                _actionButton(
                  label: 'Modifier le rôle',
                  icon: Icons.admin_panel_settings_outlined,
                  onPressed: isUpdating ? null : _changeRole,
                ),

                const SizedBox(height: 11),

                _actionButton(
                  label: isDisabled
                      ? 'Activer le compte'
                      : 'Désactiver le compte',
                  icon: isDisabled
                      ? Icons.check_circle_outline
                      : Icons.block_rounded,
                  color: isDisabled ? Colors.green : Colors.red,
                  filled: false,
                  onPressed: isUpdating ? null : _changeStatus,
                ),

                if (!isAdmin) ...[
                  const SizedBox(height: 11),
                  _actionButton(
                    label: 'Supprimer le compte',
                    icon: Icons.delete_outline_rounded,
                    color: Colors.red,
                    filled: false,
                    onPressed: isUpdating ? null : _deleteUser,
                  ),
                ],
              ],
            ),
          ),

          if (isUpdating)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.10),
                child: const Center(
                  child: CircularProgressIndicator(color: green),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
