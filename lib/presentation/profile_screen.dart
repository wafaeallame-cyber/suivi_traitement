import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/database_helper.dart';
import '../l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _prenomController = TextEditingController();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();

  DateTime? _dateNaissance;
  String? _sexe;
  String? _photo;

  bool _chargement = true;
  bool _enregistrement = false;

  static const Color vert = Color(0xFF397D70);

  AppLocalizations get l => AppLocalizations.of(context)!;

  Color get _surface => Theme.of(context).colorScheme.surfaceContainerLow;
  Color get _textColor => Theme.of(context).colorScheme.onSurface;
  Color get _secondaryText =>
      Theme.of(context).colorScheme.onSurfaceVariant;

  @override
  void initState() {
    super.initState();
    _chargerProfil();
  }

  Future<void> _chargerProfil() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) {
        throw Exception('Aucun utilisateur connecté.');
      }

      final profil = await DatabaseHelper.instance.getProfil();

      _emailController.text = user.email ?? '';

      if (profil != null) {
        _prenomController.text = profil['prenom'] ?? '';
        _nomController.text = profil['nom'] ?? '';
        _telephoneController.text = profil['telephone'] ?? '';

        final sexe = profil['sexe'];
        if (sexe == 'Femme' || sexe == 'Homme' || sexe == 'Autre') {
          _sexe = sexe;
        }

        _photo = profil['photo'];

        final date = profil['date_naissance'];
        if (date != null && date.toString().isNotEmpty) {
          _dateNaissance = DateTime.tryParse(date.toString());
        }
      }
    } catch (e) {
      debugPrint('Erreur profil : $e');
    }

    if (mounted) {
      setState(() => _chargement = false);
    }
  }

  Future<void> _choisirPhoto() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
      );

      if (image != null && mounted) {
        setState(() => _photo = image.path);
      }
    } catch (e) {
      if (mounted) {
        _message(l.profileSaveError);
      }
    }
  }

  Future<void> _enregistrerProfil() async {
    if (_enregistrement) return;

    setState(() => _enregistrement = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) {
        throw Exception('Aucun utilisateur connecté.');
      }

      await DatabaseHelper.instance.enregistrerProfil({
        'prenom': _prenomController.text.trim(),
        'nom': _nomController.text.trim(),
        'email': user.email ?? '',
        'telephone': _telephoneController.text.trim(),
        'date_naissance': _dateNaissance?.toIso8601String(),
        'sexe': _sexe,
        'photo': _photo,
      });

      if (mounted) {
        _message(l.profileSaved);
      }
    } catch (e) {
      debugPrint('Erreur enregistrement profil : $e');

      if (mounted) {
        _message(l.profileSaveError);
      }
    } finally {
      if (mounted) {
        setState(() => _enregistrement = false);
      }
    }
  }

  Future<void> _choisirDate() async {
    final colors = Theme.of(context).colorScheme;

    final date = await showDatePicker(
      context: context,
      initialDate: _dateNaissance ?? DateTime(2000),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: colors.copyWith(primary: vert),
          ),
          child: child!,
        );
      },
    );

    if (date != null && mounted) {
      setState(() => _dateNaissance = date);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _champ({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      readOnly: readOnly,
      style: TextStyle(color: _textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _secondaryText),
        prefixIcon: Icon(icon, color: vert),
        filled: true,
        fillColor: _surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: vert, width: 1.5),
        ),
      ),
    );
  }

  Widget _sectionTitre(String titre) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Text(
          titre,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: _textColor,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _prenomController.dispose();
    _nomController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final colors = Theme.of(context).colorScheme;
    final photoExiste = _photo != null && File(_photo!).existsSync();

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(
          l.myProfile,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 25),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _choisirPhoto,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 52,
                          backgroundColor: vert.withValues(alpha: 0.12),
                          backgroundImage: photoExiste
                              ? FileImage(File(_photo!))
                              : null,
                          child: !photoExiste
                              ? const Icon(
                                  Icons.person,
                                  size: 55,
                                  color: vert,
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 17,
                            backgroundColor: vert,
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 17,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.personalInfo,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: _textColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    l.manageProfile,
                    style: TextStyle(color: _secondaryText),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            _sectionTitre(l.personalInfo),
            _champ(
              label: l.firstName,
              icon: Icons.person_outline,
              controller: _prenomController,
            ),
            const SizedBox(height: 14),
            _champ(
              label: l.lastName,
              icon: Icons.badge_outlined,
              controller: _nomController,
            ),
            const SizedBox(height: 14),
            _champ(
              label: l.email,
              icon: Icons.email_outlined,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              readOnly: true,
            ),
            const SizedBox(height: 14),
            _champ(
              label: l.phone,
              icon: Icons.phone_outlined,
              controller: _telephoneController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _choisirDate,
              borderRadius: BorderRadius.circular(15),
              child: Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month, color: vert),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _dateNaissance == null
                            ? l.birthDate
                            : '${_dateNaissance!.day}/'
                                '${_dateNaissance!.month}/'
                                '${_dateNaissance!.year}',
                        style: TextStyle(color: _textColor),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: _secondaryText,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _sexe,
              dropdownColor: colors.surfaceContainer,
              style: TextStyle(color: colors.onSurface),
              decoration: InputDecoration(
                labelText: l.gender,
                labelStyle: TextStyle(color: _secondaryText),
                prefixIcon: const Icon(
                  Icons.person_search_outlined,
                  color: vert,
                ),
                filled: true,
                fillColor: _surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              items: [
                DropdownMenuItem(
                  value: 'Femme',
                  child: Text(l.female),
                ),
                DropdownMenuItem(
                  value: 'Homme',
                  child: Text(l.male),
                ),
                DropdownMenuItem(
                  value: 'Autre',
                  child: Text(l.other),
                ),
              ],
              onChanged: (value) {
                setState(() => _sexe = value);
              },
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: _enregistrement ? null : _enregistrerProfil,
                style: FilledButton.styleFrom(
                  backgroundColor: vert,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                icon: const Icon(Icons.save_outlined),
                label: Text(
                  _enregistrement ? l.saving : l.saveProfile,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}