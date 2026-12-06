
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/traitement.dart';
import '../services/notification_service.dart';
import '../services/sync_service.dart';
import '../l10n/app_localizations.dart';
import 'medicament_providers.dart';
import 'traitement_providers.dart';

const Color _green = Color(0xFF397D70);
const Color _darkGreen = Color(0xFF24594F);

class TraitementFormScreen extends ConsumerStatefulWidget {
  final Traitement? traitement;

  const TraitementFormScreen({
    super.key,
    this.traitement,
  });

  @override
  ConsumerState<TraitementFormScreen> createState() =>
      _TraitementFormScreenState();
}

class _TraitementFormScreenState
    extends ConsumerState<TraitementFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dose = TextEditingController();
  final _quantite = TextEditingController(text: '1');
  final _duree = TextEditingController(text: '7');

  final List<TimeOfDay> _horaires = [
    const TimeOfDay(hour: 8, minute: 0),
  ];

  late DateTime _dateDebut;
  int? _medicamentId;
  String _repas = 'indifferent';
  bool _enregistrement = false;

  bool get _modeEdition => widget.traitement != null;

  @override
  void initState() {
    super.initState();

    final traitement = widget.traitement;

    if (traitement != null) {
      _medicamentId = traitement.medicamentId;
      _dose.text = traitement.dose;
      _quantite.text = traitement.quantiteParPrise.toString();
      _duree.text = traitement.dureeJours.toString();
      _dateDebut = traitement.dateDebut;
      _repas = traitement.repas;

      _horaires.clear();

      for (final horaire in traitement.horaires) {
        final parties = horaire.split(':');

        if (parties.length == 2) {
          final heure = int.tryParse(parties[0]);
          final minute = int.tryParse(parties[1]);

          if (heure != null &&
              minute != null &&
              heure >= 0 &&
              heure <= 23 &&
              minute >= 0 &&
              minute <= 59) {
            _horaires.add(TimeOfDay(hour: heure, minute: minute));
          }
        }
      }
    } else {
      final n = DateTime.now();
      _dateDebut = DateTime(n.year, n.month, n.day);
    }
  }

  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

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

  Future<void> _ajouterHoraire() async {
    final t = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 12, minute: 0),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: true,
          ),
          child: child!,
        );
      },
    );

    if (t == null || !mounted) return;

    setState(() {
      if (!_horaires.any(
        (h) => h.hour == t.hour && h.minute == t.minute,
      )) {
        _horaires.add(t);
        _horaires.sort(
          (a, b) => (a.hour * 60 + a.minute)
              .compareTo(b.hour * 60 + b.minute),
        );
      }
    });
  }

  Future<void> _choisirDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dateDebut,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (d == null || !mounted) return;

    setState(() {
      _dateDebut = DateTime(d.year, d.month, d.day);
    });
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context)!;

    if (!_formKey.currentState!.validate()) return;

    if (_horaires.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.addScheduleRequired)),
      );
      return;
    }

    setState(() => _enregistrement = true);

    try {
      final traitementExistant = widget.traitement;

      final t = Traitement(
        id: traitementExistant?.id,
        medicamentId: _medicamentId!,
        medicamentNom: traitementExistant?.medicamentNom,
        dose: _dose.text.trim(),
        quantiteParPrise: double.parse(
          _quantite.text.trim().replaceAll(',', '.'),
        ),
        horaires: _horaires.map(_fmtTime).toList(),
        dateDebut: _dateDebut,
        dureeJours: int.parse(_duree.text.trim()),
        repas: _repas,
        actif: traitementExistant?.actif ?? true,
      );

      final repository = ref.read(traitementRepositoryProvider);

      if (_modeEdition) {
        await repository.update(t);
      } else {
        await repository.add(t);
      }

      // Synchroniser le traitement avec Supabase.
      await SyncService().synchroniserTraitements();

      if (!kIsWeb) {
        await NotificationService.refreshReminders();
      }

      if (!mounted) return;

      ref.invalidate(traitementsProvider);
      ref.invalidate(statistiquesProvider);
      ref.invalidate(toutesLesPrisesProvider);
      ref.invalidate(medicamentsProvider);

      context.pop();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${l.error}: $e'),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _enregistrement = false);
      }
    }
  }

  @override
  void dispose() {
    _dose.dispose();
    _quantite.dispose();
    _duree.dispose();
    super.dispose();
  }

  Widget _section({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: colors.outlineVariant.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withOpacity(0.025),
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
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: colors.onPrimaryContainer,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          child,
        ],
      ),
    );
  }

  InputDecoration _decoration({
    required String label,
    String? helper,
    Widget? suffix,
  }) {
    final colors = Theme.of(context).colorScheme;

    return InputDecoration(
      labelText: label,
      helperText: helper,
      suffixIcon: suffix,
      labelStyle: TextStyle(color: colors.onSurfaceVariant),
      helperStyle: TextStyle(color: colors.onSurfaceVariant),
      filled: true,
      fillColor: colors.surfaceContainerHighest.withOpacity(0.45),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: colors.primary,
          width: 1.7,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: colors.error,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final medicaments = ref.watch(medicamentsProvider);

    final titre = _modeEdition
        ? l.editTreatment
        : l.newTreatment;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        title: Text(
          titre,
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: medicaments.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: colors.primary),
        ),
        error: (e, _) => Center(
          child: Text(
            l.error,
            style: TextStyle(color: colors.error),
          ),
        ),
        data: (meds) {
          if (meds.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.medication_outlined,
                        size: 48,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l.addMedicationFirst,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final medicamentSelectionne = meds
              .where((m) => m.id == _medicamentId)
              .firstOrNull;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.only(bottom: 19),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_green, _darkGreen],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.all(
                      Radius.circular(22),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              titre,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 19,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              _modeEdition
                                  ? l.editTreatmentDescription
                                  : l.createTreatmentDescription,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.health_and_safety_outlined,
                        color: Colors.white,
                        size: 43,
                      ),
                    ],
                  ),
                ),

                _section(
                  icon: Icons.medication_outlined,
                  title: l.medicationAndDosage,
                  child: Column(
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: _medicamentId,
                        isExpanded: true,
                        decoration: _decoration(
                          label: l.medication,
                        ),
                        items: meds.map((m) {
                          return DropdownMenuItem<int>(
                            value: m.id!,
                            child: Text(
                              m.nom,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (v) {
                          setState(() => _medicamentId = v);
                        },
                        validator: (v) =>
                            v == null ? l.chooseMedication : null,
                      ),
                      const SizedBox(height: 17),
                      TextFormField(
                        controller: _dose,
                        decoration: _decoration(
                          label: l.doseExample,
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? l.doseRequired
                                : null,
                      ),
                      const SizedBox(height: 17),
                      TextFormField(
                        controller: _quantite,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _decoration(
                          label: l.quantityPerDose,
                          helper: l.quantityPerDoseHelper,
                          suffix: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Text(
                              _traduireUnite(
                                medicamentSelectionne?.unite ?? 'unité',
                                l,
                              ),
                              style: TextStyle(
                                color: colors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        validator: (v) {
                          final n = double.tryParse(
                            (v ?? '').trim().replaceAll(',', '.'),
                          );

                          if (n == null || !n.isFinite || n <= 0) {
                            return l.quantityMustBePositive;
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                _section(
                  icon: Icons.alarm_outlined,
                  title: l.doseSchedule,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.chooseDoseTimes,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Wrap(
                        spacing: 9,
                        runSpacing: 10,
                        children: [
                          for (final t in _horaires)
                            InputChip(
                              backgroundColor: colors.primaryContainer,
                              avatar: Icon(
                                Icons.access_time,
                                size: 18,
                                color: colors.onPrimaryContainer,
                              ),
                              label: Text(
                                _fmtTime(t),
                                style: TextStyle(
                                  color: colors.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onDeleted: () {
                                setState(() => _horaires.remove(t));
                              },
                            ),
                          ActionChip(
                            backgroundColor: colors.primary,
                            avatar: Icon(
                              Icons.add,
                              color: colors.onPrimary,
                              size: 18,
                            ),
                            label: Text(
                              l.add,
                              style: TextStyle(
                                color: colors.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: _ajouterHoraire,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                _section(
                  icon: Icons.restaurant_outlined,
                  title: l.meal,
                  child: SegmentedButton<String>(
                    expandedInsets: EdgeInsets.zero,
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: colors.primary,
                      selectedForegroundColor: colors.onPrimary,
                      foregroundColor: colors.onSurface,
                      side: BorderSide(color: colors.outlineVariant),
                    ),
                    segments: [
                      ButtonSegment(
                        value: 'avant',
                        label: Text(l.before),
                        icon: const Icon(Icons.restaurant),
                      ),
                      ButtonSegment(
                        value: 'apres',
                        label: Text(l.after),
                        icon: const Icon(Icons.restaurant_menu),
                      ),
                      ButtonSegment(
                        value: 'indifferent',
                        label: Text(l.anytime),
                        icon: const Icon(Icons.schedule),
                      ),
                    ],
                    selected: {_repas},
                    onSelectionChanged: (s) {
                      setState(() => _repas = s.first);
                    },
                  ),
                ),

                _section(
                  icon: Icons.calendar_month_outlined,
                  title: l.treatmentDuration,
                  child: Column(
                    children: [
                      InkWell(
                        onTap: _choisirDate,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest
                                .withOpacity(0.45),
                            border: Border.all(
                              color: colors.outlineVariant,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Icon(
                                  Icons.calendar_today,
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l.startDate,
                                      style: TextStyle(
                                        color: colors.onSurfaceVariant,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      _fmtDate(_dateDebut),
                                      style: TextStyle(
                                        color: colors.onSurface,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.edit_calendar_outlined,
                                color: colors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 17),
                      TextFormField(
                        controller: _duree,
                        keyboardType: TextInputType.number,
                        decoration: _decoration(
                          label: l.durationDays,
                          suffix: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Text(
                              l.days,
                              style: TextStyle(
                                color: colors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());

                          if (n == null || n < 1 || n > 365) {
                            return l.durationValidation;
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 4),

                SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: _enregistrement ? null : _save,
                    icon: _enregistrement
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      _enregistrement ? l.saving : l.save,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      disabledBackgroundColor:
                          colors.primary.withOpacity(0.6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}
