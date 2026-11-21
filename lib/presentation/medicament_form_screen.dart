import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../domain/medicament.dart';
import '../l10n/app_localizations.dart';
import 'medicament_providers.dart';

const Color _green = Color(0xFF397D70);
const Color _darkGreen = Color(0xFF24594F);
const Color _background = Color(0xFFF5F8F6);
const Color _cream = Color(0xFFEAF2ED);

class MedicamentFormScreen extends ConsumerStatefulWidget {
  final Medicament? medicament;

  const MedicamentFormScreen({
    super.key,
    this.medicament,
  });

  @override
  ConsumerState<MedicamentFormScreen> createState() =>
      _MedicamentFormScreenState();
}

class _MedicamentFormScreenState
    extends ConsumerState<MedicamentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nomController;
  late final TextEditingController _formeController;
  late final TextEditingController _dosageController;
  late final TextEditingController _stockController;
  late final TextEditingController _seuilController;
  late final TextEditingController _notesController;

  late String _unite;
  DateTime? _datePeremption;
  String? _imagePath;

  bool _enregistrement = false;

  bool get _modification => widget.medicament != null;

  final List<String> _unites = [
    'comprimé',
    'gélule',
    'ml',
    'goutte',
    'sachet',
    'dose',
    'unité',
  ];

  @override
  void initState() {
    super.initState();

    final m = widget.medicament;

    _nomController = TextEditingController(text: m?.nom ?? '');
    _formeController = TextEditingController(text: m?.forme ?? '');
    _dosageController = TextEditingController(text: m?.dosage ?? '');

    _stockController = TextEditingController(
      text: (m?.stockActuel ?? 0).toString(),
    );

    _seuilController = TextEditingController(
      text: (m?.seuilAlerte ?? 5).toString(),
    );

    _notesController = TextEditingController(text: m?.notes ?? '');

    _unite = m?.unite ?? 'comprimé';
    _datePeremption = m?.datePeremption;
    _imagePath = m?.imagePath;
  }

  @override
  void dispose() {
    _nomController.dispose();
    _formeController.dispose();
    _dosageController.dispose();
    _stockController.dispose();
    _seuilController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _traduireUnite(String unite, AppLocalizations l) {
    switch (unite) {
      case 'comprimé':
        return l.unitTablet;
      case 'gélule':
        return l.unitCapsule;
      case 'ml':
        return l.unitMl;
      case 'goutte':
        return l.unitDrop;
      case 'sachet':
        return l.unitSachet;
      case 'dose':
        return l.unitDose;
      case 'unité':
        return l.unitUnit;
      default:
        return unite;
    }
  }

  Future<void> _choisirImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1000,
      );

      if (image != null && mounted) {
        setState(() {
          _imagePath = image.path;
        });
      }
    } catch (e) {
      if (mounted) {
        final l = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.imageError)),
        );
      }
    }
  }

  Future<void> _choisirDate() async {
    final l = AppLocalizations.of(context)!;
    final maintenant = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: _datePeremption ?? maintenant,
      firstDate: DateTime(maintenant.year - 1),
      lastDate: DateTime(maintenant.year + 20),
      helpText: l.expiryDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _green,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: _darkGreen,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null && mounted) {
      setState(() {
        _datePeremption = date;
      });
    }
  }

  String? _validerNombre(
    String? value,
    String champ,
    AppLocalizations l,
  ) {
    if (value == null || value.trim().isEmpty) {
      return l.enterField(champ);
    }

    final nombre = double.tryParse(value.replaceAll(',', '.'));

    if (nombre == null || !nombre.isFinite || nombre < 0) {
      return l.enterValidNumber;
    }

    return null;
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enregistrement = true;
    });

    try {
      final medicament = Medicament(
        id: widget.medicament?.id,
        nom: _nomController.text.trim(),
        forme: _formeController.text.trim(),
        dosage: _dosageController.text.trim(),
        stockActuel: double.parse(
          _stockController.text.replaceAll(',', '.'),
        ),
        seuilAlerte: double.parse(
          _seuilController.text.replaceAll(',', '.'),
        ),
        unite: _unite,
        datePeremption: _datePeremption,
        imagePath: _imagePath,
        notes: _notesController.text.trim(),
      );

      final repository = ref.read(medicamentRepositoryProvider);

      if (_modification) {
        await repository.update(medicament);
      } else {
        await repository.add(medicament);
      }

      ref.invalidate(medicamentsProvider);

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        final l = AppLocalizations.of(context)!;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.error)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _enregistrement = false;
        });
      }
    }
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: _cream,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: _green, size: 19),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: _darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE5ECE7),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _decoration({
    required String label,
    String? hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? suffixText,
    bool alignLabelWithHint = false,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      suffixText: suffixText,
      alignLabelWithHint: alignLabelWithHint,
      filled: true,
      fillColor: _background,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE1EAE4),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE1EAE4),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: _green,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
    );
  }

  Widget _champNombre({
    required TextEditingController controller,
    required String label,
    required AppLocalizations l,
    IconData? icon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
      ),
      decoration: _decoration(
        label: label,
        prefixIcon: icon == null ? null : Icon(icon, color: _green),
      ),
      validator: (value) => _validerNombre(value, label, l),
    );
  }

  bool get _imageExiste =>
      _imagePath != null && File(_imagePath!).existsSync();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _darkGreen,
        elevation: 0,
        title: Text(
          _modification ? l.editMedication : l.newMedication,
          style: const TextStyle(
            color: _darkGreen,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          children: [
            _sectionCard(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _choisirImage,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 116,
                          height: 116,
                          decoration: BoxDecoration(
                            color: _cream,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _green.withOpacity(0.25),
                              width: 2,
                            ),
                            image: _imageExiste
                                ? DecorationImage(
                                    image: FileImage(File(_imagePath!)),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: !_imageExiste
                              ? const Icon(
                                  Icons.medication_outlined,
                                  color: _green,
                                  size: 48,
                                )
                              : null,
                        ),
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: const BoxDecoration(
                            color: _green,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.addMedicationPhoto,
                    style: const TextStyle(
                      color: _darkGreen,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    l.tapToChoosePhoto,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    l.medicationInformation,
                    Icons.medication_outlined,
                  ),
                  TextFormField(
                    controller: _nomController,
                    decoration: _decoration(
                      label: l.name,
                      prefixIcon: const Icon(
                        Icons.edit_outlined,
                        color: _green,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l.nameRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _formeController,
                    decoration: _decoration(
                      label: l.form,
                      prefixIcon: const Icon(
                        Icons.category_outlined,
                        color: _green,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l.enterForm;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _dosageController,
                    decoration: _decoration(
                      label: l.dosage,
                      prefixIcon: const Icon(
                        Icons.scale_outlined,
                        color: _green,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l.enterDosage;
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    l.stockManagement,
                    Icons.inventory_2_outlined,
                  ),
                  _champNombre(
                    controller: _stockController,
                    label: l.currentStock,
                    l: l,
                    icon: Icons.inventory_outlined,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _unite,
                    isExpanded: true,
                    decoration: _decoration(
                      label: l.stockUnit,
                      prefixIcon: const Icon(
                        Icons.straighten,
                        color: _green,
                      ),
                    ),
                    items: _unites.map((unite) {
                      return DropdownMenuItem(
                        value: unite,
                        child: Text(_traduireUnite(unite, l)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _unite = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  _champNombre(
                    controller: _seuilController,
                    label: l.alertThreshold,
                    l: l,
                    icon: Icons.notifications_active_outlined,
                  ),
                  const SizedBox(height: 9),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 15,
                        color: _green,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          l.stockAlertHelper,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    l.expiryDate,
                    Icons.event_outlined,
                  ),
                  InkWell(
                    onTap: _choisirDate,
                    borderRadius: BorderRadius.circular(13),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: _background,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: const Color(0xFFE1EAE4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_outlined,
                            color: _green,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _datePeremption == null
                                  ? l.chooseDate
                                  : DateFormat('dd/MM/yyyy')
                                      .format(_datePeremption!),
                              style: TextStyle(
                                color: _datePeremption == null
                                    ? Colors.grey.shade600
                                    : _darkGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: _green,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_datePeremption != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _datePeremption = null;
                          });
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 17,
                        ),
                        label: Text(l.deleteDate),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red.shade600,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    l.notes,
                    Icons.notes_outlined,
                  ),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 4,
                    decoration: _decoration(
                      label: l.notes,
                      hint: l.additionalInformation,
                      prefixIcon: const Icon(
                        Icons.edit_note,
                        color: _green,
                      ),
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _enregistrement ? null : _enregistrer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      _green.withOpacity(0.5),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: _enregistrement
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _enregistrement ? l.saving : l.save,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}