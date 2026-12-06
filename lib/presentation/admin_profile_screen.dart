import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  static const Color green = Color(0xFF397D70);
  static const Color background = Color(0xFFF4F7F6);

  Map<String, dynamic>? profile;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) {
        throw Exception('Utilisateur non connecté');
      }

      final result = await Supabase.instance.client
          .from('profiles')
          .select('id, role, full_name, avatar_url, created_at')
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;

      setState(() {
        profile = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final email =
        Supabase.instance.client.auth.currentUser?.email ?? 'Non disponible';

    final name = profile?['full_name']?.toString().trim();
    final displayName =
        (name == null || name.isEmpty) ? 'Administrateur' : name;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Mon profil administrateur'),
        backgroundColor: green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: green))
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 45, color: Colors.red),
                        const SizedBox(height: 12),
                        Text(error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              loading = true;
                              error = null;
                            });
                            _loadProfile();
                          },
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const SizedBox(height: 20),
                    Center(
                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor: green.withValues(alpha: 0.12),
                        backgroundImage: profile?['avatar_url'] != null
                            ? NetworkImage(profile!['avatar_url'].toString())
                            : null,
                        child: profile?['avatar_url'] == null
                            ? const Icon(Icons.admin_panel_settings,
                                size: 48, color: green)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF243B4A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Center(
                      child: Text(
                        'Administrateur',
                        style: TextStyle(color: green, fontSize: 14),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Card(
                      elevation: 1,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            _infoRow(Icons.email_outlined, 'Email', email),
                            const Divider(height: 28),
                            _infoRow(
                              Icons.badge_outlined,
                              'Rôle',
                              profile?['role']?.toString() ?? 'admin',
                            ),
                            const Divider(height: 28),
                            _infoRow(
                              Icons.person_outline,
                              'Nom complet',
                              displayName,
                            ),
                            const Divider(height: 28),
                            _infoRow(
                              Icons.calendar_today_outlined,
                              'Date de création',
                              _formatDate(profile?['created_at']),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Les informations affichées proviennent de votre compte administrateur Supabase.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: green, size: 23),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(dynamic value) {
    if (value == null) return 'Non disponible';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return 'Non disponible';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
