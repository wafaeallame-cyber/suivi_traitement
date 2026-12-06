import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/traitement.dart';
import '../domain/prise_planifiee.dart';
import '../l10n/app_localizations.dart';
import 'traitement_providers.dart';
import 'medicament_providers.dart';

class TraitementDetailScreen extends ConsumerWidget {
  final Traitement traitement;

  const TraitementDetailScreen({
    super.key,
    required this.traitement,
  });

  String _tr(BuildContext context, String ar, String fr, String en) {
    switch (Localizations.localeOf(context).languageCode) {
      case 'ar':
        return ar;
      case 'en':
        return en;
      default:
        return fr;
    }
  }

  String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  String formatHeure(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final prises = ref.watch(prisesProvider(traitement.id!));
    final taux = ref.watch(tauxObservanceProvider(traitement.id!));

    final couleurs = theme.colorScheme;

    final traitementLabel = _tr(
      context,
      'العلاج',
      'Traitement',
      'Treatment',
    );

    final joursLabel = _tr(
      context,
      'أيام',
      'jours',
      'days',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l.treatmentDetails),
        centerTitle: true,
      ),
      body: prises.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (e, _) => Center(
          child: Text(l.error),
        ),
        data: (list) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    couleurs.primary,
                    couleurs.primary.withValues(alpha: 0.75),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.medication_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          traitementLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    traitement.medicamentNom ?? l.medication,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    traitement.dose,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        color: Colors.white70,
                        size: 18,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        '${traitement.dureeJours} $joursLabel',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            _sectionTitle(
              context,
              _tr(
                context,
                'معلومات العلاج',
                'Informations du traitement',
                'Treatment information',
              ),
              Icons.info_outline_rounded,
            ),

            const SizedBox(height: 12),

            Card(
              elevation: 0,
              color: couleurs.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _infoRow(
                      context,
                      Icons.medication_outlined,
                      _tr(context, 'الجرعة', 'Dose', 'Dose'),
                      traitement.dose,
                    ),
                    const Divider(height: 24),
                    _infoRow(
                      context,
                      Icons.numbers_rounded,
                      _tr(
                        context,
                        'الكمية لكل جرعة',
                        'Quantité par prise',
                        'Quantity per dose',
                      ),
                      '${traitement.quantiteParPrise}',
                    ),
                    const Divider(height: 24),
                    _infoRow(
                      context,
                      Icons.restaurant_outlined,
                      l.meal,
                      traitement.repasLabel,
                    ),
                    const Divider(height: 24),
                    _infoRow(
                      context,
                      Icons.calendar_today_outlined,
                      _tr(
                        context,
                        'تاريخ البداية',
                        'Date de début',
                        'Start date',
                      ),
                      formatDate(traitement.dateDebut),
                    ),
                    const Divider(height: 24),
                    _infoRow(
                      context,
                      Icons.timelapse_rounded,
                      _tr(context, 'المدة', 'Durée', 'Duration'),
                      '${traitement.dureeJours} $joursLabel',
                    ),
                    const Divider(height: 24),
                    _infoRow(
                      context,
                      Icons.event_available_rounded,
                      _tr(
                        context,
                        'تاريخ النهاية',
                        'Date de fin',
                        'End date',
                      ),
                      formatDate(
                        traitement.dateDebut.add(
                          Duration(days: traitement.dureeJours - 1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),

            _sectionTitle(
              context,
              _tr(
                context,
                'أوقات تناول الدواء',
                'Horaires de prise',
                'Medication times',
              ),
              Icons.access_time_rounded,
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: traitement.horaires.map((heure) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: couleurs.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        color: couleurs.primary,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        heure,
                        style: TextStyle(
                          color: couleurs.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            _sectionTitle(
              context,
              l.adherenceRate,
              Icons.trending_up_rounded,
            ),

            const SizedBox(height: 12),

            taux.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (e, _) => Text(l.error),
              data: (value) {
                final progress = (value / 100).clamp(0.0, 1.0);

                return Card(
                  elevation: 0,
                  color: couleurs.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${value.toStringAsFixed(1)}%',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: couleurs.primary,
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.insights_rounded,
                              color: couleurs.primary,
                              size: 28,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 12,
                            backgroundColor:
                                couleurs.surfaceContainerHighest,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _tr(
                            context,
                            'نسبة الجرعات التي تم تناولها',
                            'Taux de prises effectuées',
                            'Rate of doses taken',
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: couleurs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            _sectionTitle(
              context,
              l.adherenceHistory,
              Icons.history_rounded,
            ),

            const SizedBox(height: 12),

            if (list.isEmpty)
              Card(
                elevation: 0,
                color: couleurs.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 38,
                        color: couleurs.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _tr(
                          context,
                          'لم يتم تسجيل أي جرعة',
                          'Aucune prise enregistrée',
                          'No doses recorded',
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...list.map(
                (p) => _priseCard(context, ref, p, l),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 22,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    String title,
    String value,
  ) {
    final couleurs = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(
          icon,
          color: couleurs.primary,
          size: 21,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: couleurs.onSurfaceVariant,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _priseCard(
    BuildContext context,
    WidgetRef ref,
    PrisePlanifiee p,
    AppLocalizations l,
  ) {
    final couleurs = Theme.of(context).colorScheme;

    final statut = {
      'planifiee': l.pending,
      'prise': l.doseTaken,
      'oubliee': l.missed,
      'reportee': l.postponed,
    }[p.statut] ?? p.statut;

    final couleurStatut = {
      'planifiee': Colors.orange,
      'prise': Colors.green,
      'oubliee': Colors.red,
      'reportee': Colors.blue,
    }[p.statut] ?? couleurs.primary;

    final peutPrendre = p.statut == 'oubliee' ||
        (p.statut == 'planifiee' &&
            !p.dateHeure.isAfter(DateTime.now()));

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: couleurs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: couleurStatut.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.medication_liquid_rounded,
                    color: couleurStatut,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatDate(p.dateHeure),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${l.scheduledTime} : ${formatHeure(p.dateHeure)}',
                        style: TextStyle(
                          color: couleurs.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: couleurStatut.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statut,
                    style: TextStyle(
                      color: couleurStatut,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),

            if (p.priseReelle != null) ...[
              const Divider(height: 24),
              Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: Colors.green,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${l.actualDoseTime} : ${formatHeure(p.priseReelle!)}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],

            if (peutPrendre) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    try {
                      await ref
                          .read(traitementRepositoryProvider)
                          .changerStatut(p.id!, 'prise');

                      ref.invalidate(
                        prisesProvider(traitement.id!),
                      );

                      ref.invalidate(
                        tauxObservanceProvider(traitement.id!),
                      );

                      ref.invalidate(medicamentsProvider);
                    } catch (e) {
                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l.error),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l.doseTaken),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}