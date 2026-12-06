
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'user_details_screen.dart';

class AdminTraitementsScreen extends StatefulWidget {
  const AdminTraitementsScreen({super.key});

  @override
  State<AdminTraitementsScreen> createState() =>
      _AdminTraitementsScreenState();
}

class _AdminTraitementsScreenState
    extends State<AdminTraitementsScreen> {
  final _supabase = Supabase.instance.client;
  final _searchController = TextEditingController();

  List<Map<String, dynamic>> _traitements = [];
  Map<String, Map<String, dynamic>> _utilisateurs = {};
  Map<String, Map<String, dynamic>> _medicaments = {};

  bool _loading = true;
  String? _erreur;
  String _search = '';
  String _filtre = 'Tous';

  static const Color vert = Color(0xFF397D70);
  static const Color fond = Color(0xFFF5F8F6);
  static const Color texte = Color(0xFF243B4A);

  @override
  void initState() {
    super.initState();
    _chargerTraitements();
  }

  // CHARGEMENT DES DONNÉES

  Future<void> _chargerTraitements() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _erreur = null;
      });
    }

    try {
      final traitementsData = await _supabase
          .from('traitements')
          .select()
          .order('created_at', ascending: false);

      final medicamentsData = await _supabase
          .from('medicaments')
          .select('id, user_id, nom, forme, dosage, unite');

      final usersResponse =
          await _supabase.functions.invoke('list-users');

      final usersData = usersResponse.data;

      final List<dynamic> usersList =
          usersData is Map && usersData['users'] is List
              ? usersData['users'] as List
              : [];

      final usersMap = <String, Map<String, dynamic>>{};

      for (final user in usersList) {
        final userMap = Map<String, dynamic>.from(user);
        final id = userMap['id']?.toString();

        if (id != null) {
          usersMap[id] = userMap;
        }
      }

      final medicamentsMap =
          <String, Map<String, dynamic>>{};

      for (final medicament in medicamentsData) {
        final med = Map<String, dynamic>.from(medicament);
        final key = '${med['user_id']}_${med['id']}';
        medicamentsMap[key] = med;
      }

      if (!mounted) return;

      setState(() {
        _traitements =
            List<Map<String, dynamic>>.from(traitementsData);
        _utilisateurs = usersMap;
        _medicaments = medicamentsMap;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _erreur = e.toString();
      });
    }
  }

  // STATISTIQUES

  int get _total => _traitements.length;

  int get _actifs =>
      _traitements.where((t) => t['actif'] == true).length;

  int get _inactifs => _total - _actifs;

  // INFORMATIONS DES MÉDICAMENTS

  String _cleMedicament(Map<String, dynamic> t) {
    return '${t['user_id']}_${t['medicament_id']}';
  }

  Map<String, dynamic>? _medicament(Map<String, dynamic> t) {
    return _medicaments[_cleMedicament(t)];
  }

  String _nomMedicament(Map<String, dynamic> t) {
    return (_medicament(t)?['nom'] ??
            'Médicament indisponible')
        .toString();
  }

  // FORMATTAGE

  String _horaires(dynamic value) {
    if (value == null) return 'Non définis';

    if (value is List) {
      if (value.isEmpty) return 'Non définis';
      return value.join(' • ');
    }

    return value.toString();
  }

  String _date(dynamic value) {
    if (value == null) return 'Non définie';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return 'Non définie';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  // RECHERCHE ET FILTRES

  List<Map<String, dynamic>> get _traitementsFiltres {
    return _traitements.where((t) {
      final actif = t['actif'] == true;

      if (_filtre == 'Actifs' && !actif) return false;
      if (_filtre == 'Inactifs' && actif) return false;

      if (_search.trim().isEmpty) return true;

      final recherche = _search.toLowerCase().trim();

      final user = _utilisateurs[t['user_id']?.toString()];
      final med = _medicament(t);

      final valeurs = [
        _nomMedicament(t),
        med?['forme'],
        med?['dosage'],
        med?['unite'],
        t['dose'],
        t['repas'],
        t['duree_jours'],
        _horaires(t['horaires']),
        user?['full_name'],
        user?['email'],
      ];

      return valeurs.any(
        (v) => (v ?? '')
            .toString()
            .toLowerCase()
            .contains(recherche),
      );
    }).toList();
  }

  // OUVRIR LE PROFIL UTILISATEUR

  void _ouvrirUtilisateur(Map<String, dynamic> traitement) {
    final userId = traitement['user_id']?.toString();
    final user = _utilisateurs[userId];

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Informations utilisateur indisponibles',
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserDetailsScreen(user: user),
      ),
    );
  }

  // CARTES STATISTIQUES

  Widget _statistique(
    String titre,
    int nombre,
    IconData icone,
    Color couleur,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: couleur.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: couleur.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icone,
                color: couleur,
                size: 21,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$nombre',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: couleur,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              titre,
              style: const TextStyle(
                fontSize: 11,
                color: texte,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construireStatistiques() {
    return Row(
      children: [
        _statistique(
          'Total',
          _total,
          Icons.medical_services_outlined,
          vert,
        ),
        const SizedBox(width: 9),
        _statistique(
          'Actifs',
          _actifs,
          Icons.check_circle_outline,
          Colors.green,
        ),
        const SizedBox(width: 9),
        _statistique(
          'Inactifs',
          _inactifs,
          Icons.pause_circle_outline,
          Colors.orange,
        ),
      ],
    );
  }

  // INFORMATIONS UTILISATEUR

  Widget _construireUtilisateur(Map<String, dynamic> t) {
    final user = _utilisateurs[t['user_id']?.toString()];

    final nom = user?['full_name']?.toString().trim() ?? '';
    final email = user?['email']?.toString() ?? '';
    final avatar = user?['avatar_url']?.toString() ?? '';

    final nomAffiche = nom.isNotEmpty
        ? nom
        : email.isNotEmpty
            ? email
            : 'Utilisateur inconnu';

    return InkWell(
      onTap: user == null ? null : () => _ouvrirUtilisateur(t),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: vert.withValues(alpha: 0.12),
            backgroundImage:
                avatar.isNotEmpty ? NetworkImage(avatar) : null,
            child: avatar.isEmpty
                ? const Icon(Icons.person, color: vert)
                : null,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nomAffiche,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: texte,
                  ),
                ),
                if (email.isNotEmpty && nomAffiche != email)
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                const SizedBox(height: 3),
                const Text(
                  'Voir le profil',
                  style: TextStyle(
                    fontSize: 12,
                    color: vert,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            size: 14,
            color: vert,
          ),
        ],
      ),
    );
  }

  // LIGNE D'INFORMATION

  Widget _ligneInfo(
    String label,
    String valeur,
    IconData icone,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 18, color: vert),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              valeur,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: texte,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // CARTE TRAITEMENT

  Widget _construireCarte(Map<String, dynamic> t) {
    final actif = t['actif'] == true;
    final med = _medicament(t);

    final statutCouleur = actif ? Colors.green : Colors.grey;

    final dose = t['dose']?.toString() ?? '-';
    final quantite =
        t['quantite_par_prise']?.toString() ?? '-';
    final unite = med?['unite']?.toString() ?? '';

    final detailsMedicament = [
      med?['forme'],
      med?['dosage'],
    ].where(
      (v) => v != null && v.toString().isNotEmpty,
    ).join(' • ');

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(
          color: Colors.grey.withValues(alpha: 0.10),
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
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: vert.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.medication_outlined,
                    color: vert,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _nomMedicament(t),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: texte,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        detailsMedicament.isEmpty
                            ? 'Détails indisponibles'
                            : detailsMedicament,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statutCouleur.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    actif ? 'Actif' : 'Inactif',
                    style: TextStyle(
                      color: statutCouleur,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            _ligneInfo(
              'Dose',
              dose,
              Icons.medication,
            ),
            _ligneInfo(
              'Quantité par prise',
              '$quantite ${unite.isEmpty ? '' : unite}',
              Icons.scale_outlined,
            ),
            _ligneInfo(
              'Horaires',
              _horaires(t['horaires']),
              Icons.access_time,
            ),
            _ligneInfo(
              'Date de début',
              _date(t['date_debut']),
              Icons.calendar_today_outlined,
            ),
            _ligneInfo(
              'Durée',
              '${t['duree_jours'] ?? '-'} jours',
              Icons.timelapse,
            ),
            _ligneInfo(
              'Repas',
              t['repas']?.toString() ?? '-',
              Icons.restaurant_outlined,
            ),
            const Divider(height: 26),
            const Text(
              'Propriétaire du traitement',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: texte,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 13),
            _construireUtilisateur(t),
          ],
        ),
      ),
    );
  }

  // FILTRES

  Widget _construireFiltres() {
    const filtres = ['Tous', 'Actifs', 'Inactifs'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filtres.map((filtre) {
          final selectionne = _filtre == filtre;

          return Padding(
            padding: const EdgeInsets.only(right: 9),
            child: ChoiceChip(
              label: Text(filtre),
              selected: selectionne,
              selectedColor: vert,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: selectionne
                    ? vert
                    : Colors.grey.shade300,
              ),
              labelStyle: TextStyle(
                color: selectionne ? Colors.white : texte,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) {
                setState(() => _filtre = filtre);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  // BARRE DE RECHERCHE

  Widget _construireRecherche() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() => _search = value);
      },
      decoration: InputDecoration(
        hintText: 'Rechercher un traitement...',
        hintStyle: TextStyle(
          color: Colors.grey.shade500,
          fontSize: 13,
        ),
        prefixIcon: const Icon(
          Icons.search,
          color: vert,
        ),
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
          horizontal: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.grey.withValues(alpha: 0.12),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: vert,
            width: 1.3,
          ),
        ),
      ),
    );
  }

  // ÉTAT VIDE

  Widget _construireEtatVide() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 55),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: vert.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.medication_outlined,
              size: 42,
              color: vert,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucun traitement trouvé',
            style: TextStyle(
              color: texte,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Essayez de modifier votre recherche ou votre filtre.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ÉTAT ERREUR

  Widget _construireErreur() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.redAccent,
              size: 45,
            ),
            const SizedBox(height: 15),
            const Text(
              'Impossible de charger les traitements',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: texte,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _erreur ?? '',
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _chargerTraitements,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: vert,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // INTERFACE PRINCIPALE

  @override
  Widget build(BuildContext context) {
    final traitements = _traitementsFiltres;

    return Scaffold(
      backgroundColor: fond,
      appBar: AppBar(
        title: const Text(
          'Gestion des traitements',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: texte,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _chargerTraitements,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: vert,
              ),
            )
          : _erreur != null
              ? _construireErreur()
              : RefreshIndicator(
                  color: vert,
                  onRefresh: _chargerTraitements,
                  child: ListView(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'Vue d’ensemble',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: texte,
                        ),
                      ),
                      const SizedBox(height: 13),
                      _construireStatistiques(),
                      const SizedBox(height: 26),
                      const Text(
                        'Liste des traitements',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: texte,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _construireRecherche(),
                      const SizedBox(height: 13),
                      _construireFiltres(),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(
                            Icons.list_alt,
                            color: vert,
                            size: 19,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            '${traitements.length} résultat(s)',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 13),
                      if (traitements.isEmpty)
                        _construireEtatVide()
                      else
                        ...traitements.map(_construireCarte),
                    ],
                  ),
                ),
    );
  }
}
