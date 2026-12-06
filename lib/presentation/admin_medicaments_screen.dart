
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'user_details_screen.dart';

class AdminMedicamentsScreen extends StatefulWidget {
  const AdminMedicamentsScreen({super.key});

  @override
  State<AdminMedicamentsScreen> createState() =>
      _AdminMedicamentsScreenState();
}

class _AdminMedicamentsScreenState
    extends State<AdminMedicamentsScreen> {
  final supabase = Supabase.instance.client;
  final TextEditingController _searchController =
      TextEditingController();

  static const Color vert = Color(0xFF397D70);
  static const Color vertFonce = Color(0xFF24594F);
  static const Color fond = Color(0xFFF5F8F6);
  static const Color texte = Color(0xFF243B4A);

  List<Map<String, dynamic>> _medicaments = [];
  Map<String, Map<String, dynamic>> _utilisateurs = {};

  bool _loading = true;
  String? _erreurChargement;

  String _search = '';
  String _filtre = 'Tous';

  @override
  void initState() {
    super.initState();
    _chargerMedicaments();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==========================================
  // CHARGEMENT DES DONNÉES
  // ==========================================

  Future<void> _chargerMedicaments() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _erreurChargement = null;
      });
    }

    try {
      final medicamentsData = await supabase
          .from('medicaments')
          .select()
          .order('created_at', ascending: false);

      final nouveauxMedicaments =
          List<Map<String, dynamic>>.from(medicamentsData);

      Map<String, Map<String, dynamic>> nouveauxUtilisateurs = {};

      try {
        final response =
            await supabase.functions.invoke('list-users');

        final data = response.data;

        final List<dynamic> usersList =
            data is Map && data['users'] is List
                ? data['users'] as List
                : [];

        for (final user in usersList) {
          final userMap = Map<String, dynamic>.from(user);
          final id = userMap['id']?.toString();

          if (id != null) {
            nouveauxUtilisateurs[id] = userMap;
          }
        }
      } catch (_) {
        // Les médicaments restent affichés
        // même si les informations utilisateurs échouent.
      }

      if (!mounted) return;

      setState(() {
        _medicaments = nouveauxMedicaments;
        _utilisateurs = nouveauxUtilisateurs;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _erreurChargement = e.toString();
      });
    }
  }

  // ==========================================
  // OUTILS
  // ==========================================

  double _nombre(dynamic valeur) {
    return double.tryParse(valeur?.toString() ?? '') ?? 0;
  }

  String _formatNombre(dynamic valeur) {
    final nombre = _nombre(valeur);

    if (nombre == nombre.toInt()) {
      return nombre.toInt().toString();
    }

    return nombre.toString();
  }

  DateTime? _date(dynamic valeur) {
    if (valeur == null) return null;

    return DateTime.tryParse(valeur.toString())?.toLocal();
  }

  String _formaterDate(dynamic valeur) {
    final date = _date(valeur);

    if (date == null) return 'Non définie';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  bool _estStockFaible(Map<String, dynamic> medicament) {
    return _nombre(medicament['stock_actuel']) <=
        _nombre(medicament['seuil_alerte']);
  }

  bool _estPerime(Map<String, dynamic> medicament) {
    final date = _date(medicament['date_peremption']);

    if (date == null) return false;

    final aujourdHui = DateUtils.dateOnly(DateTime.now());

    return DateUtils.dateOnly(date).isBefore(aujourdHui);
  }

  bool _estBientotPerime(Map<String, dynamic> medicament) {
    final date = _date(medicament['date_peremption']);

    if (date == null || _estPerime(medicament)) {
      return false;
    }

    final aujourdHui = DateUtils.dateOnly(DateTime.now());
    final expiration = DateUtils.dateOnly(date);

    final difference =
        expiration.difference(aujourdHui).inDays;

    return difference >= 0 && difference <= 30;
  }

  int get _totalStockFaible =>
      _medicaments.where(_estStockFaible).length;

  int get _totalPerimes =>
      _medicaments.where(_estPerime).length;

  int get _totalDisponibles => _medicaments.where((medicament) {
        return _nombre(medicament['stock_actuel']) > 0 &&
            !_estPerime(medicament);
      }).length;

  // ==========================================
  // RECHERCHE ET FILTRES
  // ==========================================

  List<Map<String, dynamic>> get _medicamentsFiltres {
    final recherche = _search.trim().toLowerCase();

    return _medicaments.where((medicament) {
      final nom =
          (medicament['nom'] ?? '').toString().toLowerCase();

      final forme =
          (medicament['forme'] ?? '').toString().toLowerCase();

      final dosage =
          (medicament['dosage'] ?? '').toString().toLowerCase();

      final user = _utilisateurs[
          medicament['user_id']?.toString() ?? ''];

      final nomUser =
          (user?['full_name'] ?? '').toString().toLowerCase();

      final email =
          (user?['email'] ?? '').toString().toLowerCase();

      final correspondRecherche = recherche.isEmpty ||
          nom.contains(recherche) ||
          forme.contains(recherche) ||
          dosage.contains(recherche) ||
          nomUser.contains(recherche) ||
          email.contains(recherche);

      bool correspondFiltre = true;

      switch (_filtre) {
        case 'Stock faible':
          correspondFiltre = _estStockFaible(medicament);
          break;

        case 'Périmés':
          correspondFiltre = _estPerime(medicament);
          break;

        case 'Expiration proche':
          correspondFiltre = _estBientotPerime(medicament);
          break;

        case 'Disponibles':
          correspondFiltre =
              _nombre(medicament['stock_actuel']) > 0 &&
                  !_estPerime(medicament);
          break;
      }

      return correspondRecherche && correspondFiltre;
    }).toList();
  }

  // ==========================================
  // STATUTS
  // ==========================================

  Color _couleurStock(Map<String, dynamic> medicament) {
    final stock = _nombre(medicament['stock_actuel']);

    if (stock <= 0) return Colors.red.shade700;

    if (_estStockFaible(medicament)) {
      return Colors.orange.shade800;
    }

    return vert;
  }

  String _statutStock(Map<String, dynamic> medicament) {
    final stock = _nombre(medicament['stock_actuel']);

    if (stock <= 0) return 'Épuisé';

    if (_estStockFaible(medicament)) return 'Stock faible';

    return 'Disponible';
  }

  Color _couleurExpiration(Map<String, dynamic> medicament) {
    if (_estPerime(medicament)) {
      return Colors.red.shade700;
    }

    if (_estBientotPerime(medicament)) {
      return Colors.orange.shade800;
    }

    return vert;
  }

  String _statutExpiration(Map<String, dynamic> medicament) {
    if (_estPerime(medicament)) return 'Périmé';

    if (_estBientotPerime(medicament)) {
      return 'Expiration proche';
    }

    if (medicament['date_peremption'] == null) {
      return 'Non définie';
    }

    return 'Valide';
  }

  // ==========================================
  // PROFIL UTILISATEUR
  // ==========================================

  void _ouvrirUtilisateur(Map<String, dynamic> medicament) {
    final userId = medicament['user_id']?.toString();
    final user = _utilisateurs[userId];

    if (user == null) {
      _message('Informations utilisateur indisponibles');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserDetailsScreen(user: user),
      ),
    );
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // CARTE STATISTIQUE
  // ==========================================

  Widget _statistique({
    required String titre,
    required int valeur,
    required IconData icone,
    required Color couleur,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: couleur.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: couleur.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icone,
                  color: couleur,
                  size: 21,
                ),
              ),
              const Spacer(),
              Text(
                valeur.toString(),
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: couleur,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            titre,
            style: const TextStyle(
              color: texte,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construireStatistiques() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final largeur = constraints.maxWidth;
        final colonnes = largeur >= 550 ? 4 : 2;

        return GridView.count(
          crossAxisCount: colonnes,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: largeur >= 550 ? 1.8 : 1.45,
          children: [
            _statistique(
              titre: 'Total médicaments',
              valeur: _medicaments.length,
              icone: Icons.medication_outlined,
              couleur: vert,
            ),
            _statistique(
              titre: 'Stock disponible',
              valeur: _totalDisponibles,
              icone: Icons.inventory_2_outlined,
              couleur: Colors.green.shade700,
            ),
            _statistique(
              titre: 'Stock faible',
              valeur: _totalStockFaible,
              icone: Icons.warning_amber_rounded,
              couleur: Colors.orange.shade800,
            ),
            _statistique(
              titre: 'Médicaments périmés',
              valeur: _totalPerimes,
              icone: Icons.event_busy_outlined,
              couleur: Colors.red.shade700,
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // FILTRES
  // ==========================================

  Widget _construireFiltres() {
    const filtres = [
      'Tous',
      'Disponibles',
      'Stock faible',
      'Périmés',
      'Expiration proche',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filtres.map((filtre) {
          final selectionne = _filtre == filtre;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filtre),
              selected: selectionne,
              selectedColor: vert,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: selectionne ? Colors.white : texte,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              side: BorderSide(
                color: selectionne
                    ? vert
                    : Colors.grey.shade300,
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

  // ==========================================
  // UTILISATEUR
  // ==========================================

  Widget _construireUtilisateur(
      Map<String, dynamic> medicament) {
    final user = _utilisateurs[
        medicament['user_id']?.toString() ?? ''];

    final nom = user?['full_name']?.toString().trim() ?? '';
    final email = user?['email']?.toString() ?? '';
    final avatar = user?['avatar_url']?.toString() ?? '';

    final nomAffiche = nom.isEmpty ? email : nom;

    return InkWell(
      onTap: user == null
          ? null
          : () => _ouvrirUtilisateur(medicament),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: vert.withValues(alpha: 0.12),
            backgroundImage:
                avatar.isNotEmpty ? NetworkImage(avatar) : null,
            child: avatar.isEmpty
                ? const Icon(Icons.person, color: vert, size: 20)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nomAffiche.isEmpty
                      ? 'Utilisateur inconnu'
                      : nomAffiche,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: texte,
                    fontSize: 13,
                  ),
                ),
                if (email.isNotEmpty && nomAffiche != email)
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
          ),
          if (user != null)
            const Icon(
              Icons.arrow_forward_ios,
              size: 13,
              color: vert,
            ),
        ],
      ),
    );
  }

  // ==========================================
  // BADGE
  // ==========================================

  Widget _badge(String label, Color couleur) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: couleur,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ==========================================
  // DÉTAILS DU MÉDICAMENT
  // ==========================================

  void _ouvrirDetails(Map<String, dynamic> medicament) {
    final nom = medicament['nom']?.toString() ?? 'Médicament';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: const BoxDecoration(
            color: fond,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: vert.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.medication_outlined,
                        color: vert,
                        size: 29,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nom,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: texte,
                            ),
                          ),
                          Text(
                            '${medicament['forme'] ?? 'Forme non définie'}'
                            ' • ${medicament['dosage'] ?? 'Dosage non défini'}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _badge(
                      _statutStock(medicament),
                      _couleurStock(medicament),
                    ),
                    const SizedBox(width: 8),
                    _badge(
                      _statutExpiration(medicament),
                      _couleurExpiration(medicament),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'Informations du médicament',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: texte,
                  ),
                ),
                const SizedBox(height: 12),
                _detailLigne(
                  'Nom',
                  nom,
                  Icons.medication_outlined,
                ),
                _detailLigne(
                  'Forme',
                  medicament['forme']?.toString() ?? 'Non définie',
                  Icons.category_outlined,
                ),
                _detailLigne(
                  'Dosage',
                  medicament['dosage']?.toString() ?? 'Non défini',
                  Icons.science_outlined,
                ),
                _detailLigne(
                  'Stock actuel',
                  '${_formatNombre(medicament['stock_actuel'])} '
                      '${medicament['unite'] ?? ''}',
                  Icons.inventory_2_outlined,
                ),
                _detailLigne(
                  'Seuil d’alerte',
                  '${_formatNombre(medicament['seuil_alerte'])} '
                      '${medicament['unite'] ?? ''}',
                  Icons.warning_amber_outlined,
                ),
                _detailLigne(
                  'Date d’expiration',
                  _formaterDate(medicament['date_peremption']),
                  Icons.calendar_today_outlined,
                ),
                _detailLigne(
                  'Date d’ajout',
                  _formaterDate(medicament['created_at']),
                  Icons.event_available_outlined,
                ),
                if ((medicament['notes'] ?? '')
                    .toString()
                    .trim()
                    .isNotEmpty)
                  _detailLigne(
                    'Notes',
                    medicament['notes'].toString(),
                    Icons.notes_outlined,
                  ),
                const SizedBox(height: 20),
                const Text(
                  'Propriétaire du médicament',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: texte,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _construireUtilisateur(medicament),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: vert,
                      side: const BorderSide(color: vert),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Fermer'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailLigne(
    String titre,
    String valeur,
    IconData icone,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Icon(icone, color: vert, size: 19),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              titre,
              style: TextStyle(
                color: Colors.grey.shade700,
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

  // ==========================================
  // CARTE MÉDICAMENT
  // ==========================================

  Widget _construireCarte(
      Map<String, dynamic> medicament) {
    final nom = medicament['nom']?.toString() ?? 'Sans nom';
    final forme = medicament['forme']?.toString() ?? '';
    final dosage = medicament['dosage']?.toString() ?? '';
    final unite = medicament['unite']?.toString() ?? '';

    final stock = _formatNombre(medicament['stock_actuel']);

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: () => _ouvrirDetails(medicament),
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 49,
                    height: 49,
                    decoration: BoxDecoration(
                      color: vert.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.medication_outlined,
                      color: vert,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nom,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: texte,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$forme • $dosage',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 15,
                    color: Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _badge(
                    _statutStock(medicament),
                    _couleurStock(medicament),
                  ),
                  _badge(
                    _statutExpiration(medicament),
                    _couleurExpiration(medicament),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: _informationCarte(
                      'Stock actuel',
                      '$stock $unite',
                      Icons.inventory_2_outlined,
                      _couleurStock(medicament),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _informationCarte(
                      'Expiration',
                      _formaterDate(medicament['date_peremption']),
                      Icons.calendar_today_outlined,
                      _couleurExpiration(medicament),
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1),
              ),
              const Text(
                'Propriétaire',
                style: TextStyle(
                  color: texte,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              _construireUtilisateur(medicament),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _ouvrirDetails(medicament),
                  icon: const Icon(Icons.visibility_outlined, size: 17),
                  label: const Text('Voir les détails'),
                  style: TextButton.styleFrom(
                    foregroundColor: vertFonce,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _informationCarte(
    String titre,
    String valeur,
    IconData icone,
    Color couleur,
  ) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icone, color: couleur, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  titre,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            valeur,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: couleur,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ÉTAT VIDE
  // ==========================================

  Widget _etatVide(
    String titre,
    String description,
    IconData icone,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            icone,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            titre,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: texte,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // INTERFACE PRINCIPALE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fond,
      appBar: AppBar(
        title: const Text(
          'Gestion des médicaments',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: texte,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: texte,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loading ? null : _chargerMedicaments,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: vert),
            )
          : _erreurChargement != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Impossible de charger les médicaments',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: texte,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _erreurChargement!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton.icon(
                          onPressed: _chargerMedicaments,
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
                )
              : RefreshIndicator(
                  onRefresh: _chargerMedicaments,
                  color: vert,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(19),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [vert, vertFonce],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(19),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Gestion du stock médical',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    'Consultez les médicaments '
                                    'enregistrés par les utilisateurs.',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    '${_medicaments.length} médicaments enregistrés',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(
                                  alpha: 0.15,
                                ),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.medical_services_outlined,
                                color: Colors.white,
                                size: 35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 23),
                      const Text(
                        'Vue d’ensemble',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: texte,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Indicateurs généraux des médicaments',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _construireStatistiques(),
                      const SizedBox(height: 25),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Liste des médicaments',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: texte,
                              ),
                            ),
                          ),
                          Text(
                            '${_medicamentsFiltres.length} résultat(s)',
                            style: const TextStyle(
                              color: vert,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 13),
                      TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() => _search = value);
                        },
                        decoration: InputDecoration(
                          hintText:
                              'Rechercher un médicament ou utilisateur...',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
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
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 15),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: Colors.grey.shade200,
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
                      ),
                      const SizedBox(height: 14),
                      _construireFiltres(),
                      const SizedBox(height: 16),
                      if (_medicamentsFiltres.isEmpty)
                        _etatVide(
                          'Aucun médicament trouvé',
                          'Essayez de modifier votre recherche ou vos filtres.',
                          Icons.medication_outlined,
                        )
                      else
                        ..._medicamentsFiltres.map(_construireCarte),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }
}
