
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'user_details_screen.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final TextEditingController _searchController =
      TextEditingController();

  static const Color _vert = Color(0xFF397D70);
  static const Color _vertFonce = Color(0xFF24594F);
  static const Color _fond = Color(0xFFF4F7F6);
  static const Color _navy = Color(0xFF243B4A);

  List<Map<String, dynamic>> _users = [];

  bool _loading = true;
  String? _error;
  String _filter = 'Tous';
  String _search = '';

  @override
  void initState() {
    super.initState();
    _chargerUtilisateurs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _chargerUtilisateurs() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final response =
          await _supabase.functions.invoke('list-users');

      final data = response.data;

      if (data is! Map || data['users'] is! List) {
        throw Exception('Réponse du serveur invalide.');
      }

      final users = (data['users'] as List)
          .whereType<Map>()
          .map((user) => Map<String, dynamic>.from(user))
          .toList();

      if (!mounted) return;

      setState(() {
        _users = users;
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

  List<Map<String, dynamic>> get _filteredUsers {
    final search = _search.trim().toLowerCase();

    return _users.where((user) {
      final name =
          (user['full_name'] ?? '').toString().toLowerCase();
      final email =
          (user['email'] ?? '').toString().toLowerCase();
      final role = (user['role'] ?? 'user').toString();
      final disabled = user['disabled'] == true;

      final matchesSearch =
          search.isEmpty ||
          name.contains(search) ||
          email.contains(search);

      bool matchesFilter = true;

      switch (_filter) {
        case 'Administrateurs':
          matchesFilter = role == 'admin';
          break;
        case 'Utilisateurs':
          matchesFilter = role != 'admin';
          break;
        case 'Actifs':
          matchesFilter = !disabled;
          break;
        case 'Désactivés':
          matchesFilter = disabled;
          break;
      }

      return matchesSearch && matchesFilter;
    }).toList();
  }

  String _formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return 'Non disponible';
    }

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year}';
    } catch (_) {
      return 'Non disponible';
    }
  }

  Future<void> _ouvrirDetails(
    Map<String, dynamic> user,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserDetailsScreen(user: user),
      ),
    );

    if (mounted) {
      _chargerUtilisateurs();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = _filteredUsers;

    return Scaffold(
      backgroundColor: _fond,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: _navy,
        title: const Text(
          'Gestion des utilisateurs',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _chargerUtilisateurs,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _chargerUtilisateurs,
        color: _vert,
        child: _loading
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 220),
                  Center(child: CircularProgressIndicator()),
                ],
              )
            : _error != null
                ? _buildError()
                : ListView(
                    padding: const EdgeInsets.all(16),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 18),
                      _buildStatistics(),
                      const SizedBox(height: 22),
                      _buildSearch(),
                      const SizedBox(height: 14),
                      _buildFilters(),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Liste des comptes',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: _navy,
                              ),
                            ),
                          ),
                          Text(
                            '${filteredUsers.length} résultat(s)',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (filteredUsers.isEmpty)
                        _buildEmptyState()
                      else
                        ...filteredUsers.map(_userCard),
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
          colors: [_vert, _vertFonce],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gestion des comptes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Consultez et gérez les utilisateurs de la plateforme.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.people_alt_outlined,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    final total = _users.length;
    final admins =
        _users.where((u) => u['role'] == 'admin').length;
    final disabled =
        _users.where((u) => u['disabled'] == true).length;
    final active = total - disabled;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.75,
      children: [
        _statCard(
          'Total',
          total.toString(),
          Icons.people_outline,
          _vert,
        ),
        _statCard(
          'Administrateurs',
          admins.toString(),
          Icons.admin_panel_settings_outlined,
          _navy,
        ),
        _statCard(
          'Comptes actifs',
          active.toString(),
          Icons.check_circle_outline,
          Colors.green,
        ),
        _statCard(
          'Désactivés',
          disabled.toString(),
          Icons.block_outlined,
          Colors.orange,
        ),
      ],
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _navy,
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() => _search = value);
      },
      decoration: InputDecoration(
        hintText: 'Rechercher par nom ou email...',
        prefixIcon: const Icon(Icons.search, color: _vert),
        suffixIcon: _search.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _search = '');
                },
                icon: const Icon(Icons.close),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildFilters() {
    const filters = [
      'Tous',
      'Administrateurs',
      'Utilisateurs',
      'Actifs',
      'Désactivés',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final selected = _filter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: selected,
              onSelected: (_) {
                setState(() => _filter = filter);
              },
              selectedColor: _vert.withValues(alpha: 0.15),
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: selected ? _vertFonce : Colors.grey.shade700,
                fontWeight:
                    selected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
              side: BorderSide(
                color: selected ? _vert : Colors.grey.shade200,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _userCard(Map<String, dynamic> user) {
    final name = (user['full_name'] ?? 'Sans nom').toString();
    final email =
        (user['email'] ?? 'Email indisponible').toString();
    final role = (user['role'] ?? 'user').toString();
    final disabled = user['disabled'] == true;
    final createdAt = _formatDate(user['created_at']);

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 11),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey.shade100),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _ouvrirDetails(user),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              _userAvatar(user),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      children: [
                        _statusChip(
                          role == 'admin'
                              ? 'Administrateur'
                              : 'Utilisateur',
                          role == 'admin' ? _navy : _vert,
                        ),
                        _statusChip(
                          disabled ? 'Désactivé' : 'Actif',
                          disabled ? Colors.orange : Colors.green,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Inscrit le $createdAt',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _userAvatar(Map<String, dynamic> user) {
    final avatar = user['avatar_url']?.toString();

    if (avatar != null && avatar.isNotEmpty) {
      return CircleAvatar(
        radius: 25,
        backgroundColor: _vert.withValues(alpha: 0.1),
        backgroundImage: NetworkImage(avatar),
        onBackgroundImageError: (_, _) {},
        child: const SizedBox.shrink(),
      );
    }

    return _avatarFallback(user);
  }

  Widget _avatarFallback(Map<String, dynamic> user) {
    final name = (user['full_name'] ?? '').toString();
    final initial = name.trim().isNotEmpty
        ? name.trim()[0].toUpperCase()
        : '?';

    return CircleAvatar(
      radius: 25,
      backgroundColor: _vert.withValues(alpha: 0.12),
      child: Text(
        initial,
        style: const TextStyle(
          color: _vertFonce,
          fontWeight: FontWeight.bold,
          fontSize: 19,
        ),
      ),
    );
  }

  Widget _statusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 35),
      child: const Column(
        children: [
          Icon(
            Icons.people_outline,
            size: 48,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text(
            'Aucun utilisateur trouvé',
            style: TextStyle(
              color: _navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Essayez de modifier votre recherche ou vos filtres.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(25),
      children: [
        const SizedBox(height: 100),
        const Icon(
          Icons.error_outline,
          size: 50,
          color: Colors.redAccent,
        ),
        const SizedBox(height: 15),
        const Text(
          'Impossible de charger les utilisateurs',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _navy,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _error ?? '',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: ElevatedButton.icon(
            onPressed: _chargerUtilisateurs,
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _vert,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
