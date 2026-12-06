import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import 'traitement_providers.dart';
import 'graphique_observance.dart';

class StatistiquesScreen extends ConsumerWidget {
  const StatistiquesScreen({super.key});

  String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  String formatHeure(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';

  Future<void> afficherTraitements(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l = AppLocalizations.of(context)!;
    final traitements = await ref.read(traitementsProvider.future);

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Row(
          children: [
            Icon(
              Icons.medication_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(l.allTreatments)),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: traitements.isEmpty
              ? Text(l.noTreatment)
              : ListView(
                  shrinkWrap: true,
                  children: traitements.map((t) {
                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 8),
                      color: Theme.of(context)
                          .colorScheme.surfaceContainerLow,
                      child: ListTile(
                        leading: const Icon(
                          Icons.medication_rounded,
                        ),
                        title: Text(
                          t.medicamentNom ?? l.medication,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${l.dose} : ${t.dose}\n'
                          '${l.duration} : ${t.dureeJours} ${l.days}\n'
                          '${l.start} : ${formatDate(t.dateDebut)}\n'
                          '${l.status} : '
                          '${t.actif ? l.active : l.stopped}',
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l.close),
          ),
        ],
      ),
    );
  }

  Future<void> afficherPrises(
    BuildContext context,
    WidgetRef ref,
    String statut,
  ) async {
    final l = AppLocalizations.of(context)!;
    final traitements = await ref.read(traitementsProvider.future);
    final repository = ref.read(traitementRepositoryProvider);

    final List<Widget> elements = [];

    for (final traitement in traitements) {
      final prises = await repository.getPrises(traitement.id!);
      final prisesFiltrees = prises.where((p) => p.statut == statut);

      for (final p in prisesFiltrees) {
        elements.add(
          Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 8),
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            child: ListTile(
              leading: Icon(
                statut == 'prise'
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                color: statut == 'prise'
                    ? Colors.green
                    : Colors.red,
              ),
              title: Text(
                traitement.medicamentNom ?? l.medication,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${l.dose} : ${traitement.dose}\n'
                '${l.date} : ${formatDate(p.dateHeure)}\n'
                '${l.scheduledTime} : ${formatHeure(p.dateHeure)}',
              ),
            ),
          ),
        );
      }
    }

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Text(
          statut == 'prise' ? l.takenDoses : l.missedDoses,
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: elements.isEmpty
              ? Text(l.noRecordedDose)
              : ListView(
                  shrinkWrap: true,
                  children: elements,
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final statistiques = ref.watch(statistiquesProvider);
    final theme = Theme.of(context);
    final couleurs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.statistics),
        centerTitle: true,
      ),
      body: statistiques.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (e, _) => Center(
          child: Text(l.error),
        ),
        data: (stats) {
          final taux = stats.tauxObservance.clamp(0.0, 100.0);
          final totalPrises =
              stats.prisesEffectuees + stats.prisesOubliees;

          final tauxEffectuees = totalPrises == 0
              ? 0.0
              : stats.prisesEffectuees / totalPrises;

          final tauxOubliees = totalPrises == 0
              ? 0.0
              : stats.prisesOubliees / totalPrises;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              // En-tête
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
                    const Icon(
                      Icons.analytics_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l.statistics,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.statisticsDescription,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Résumé
              _sectionTitle(
                context,
                l.generalSummary,
                Icons.dashboard_rounded,
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      context,
                      l.allTreatments,
                      '${stats.nombreTraitements}',
                      Icons.medication_rounded,
                      couleurs.primary,
                      () => afficherTraitements(context, ref),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      context,
                      l.takenDoses,
                      '${stats.prisesEffectuees}',
                      Icons.check_circle_rounded,
                      Colors.green,
                      () => afficherPrises(context, ref, 'prise'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              _statCard(
                context,
                l.missedDoses,
                '${stats.prisesOubliees}',
                Icons.cancel_rounded,
                Colors.red,
                () => afficherPrises(context, ref, 'oubliee'),
                horizontal: true,
              ),

              const SizedBox(height: 24),

              // Taux global
              _sectionTitle(
                context,
                l.globalAdherenceRate,
                Icons.trending_up_rounded,
              ),

              const SizedBox(height: 12),

              Card(
                elevation: 0,
                color: couleurs.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              '${taux.toStringAsFixed(1)} %',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: couleurs.primary,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.insights_rounded,
                            color: couleurs.primary,
                            size: 30,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: taux / 100,
                          minHeight: 12,
                          backgroundColor:
                              couleurs.surfaceContainerHighest,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l.performedDoseRate,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: couleurs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Graphique
              _sectionTitle(
                context,
                l.adherenceEvolution,
                Icons.show_chart_rounded,
              ),

              const SizedBox(height: 12),

              Card(
                elevation: 0,
                color: couleurs.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: GraphiqueObservance(),
                ),
              ),

              const SizedBox(height: 24),

              // Répartition des prises
              _sectionTitle(
                context,
                l.doseDistribution,
                Icons.pie_chart_outline_rounded,
              ),

              const SizedBox(height: 12),

              Card(
                elevation: 0,
                color: couleurs.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _repartitionRow(
                        context,
                        l.takenDoses,
                        stats.prisesEffectuees,
                        tauxEffectuees,
                        Colors.green,
                      ),
                      const SizedBox(height: 22),
                      _repartitionRow(
                        context,
                        l.missedDoses,
                        stats.prisesOubliees,
                        tauxOubliees,
                        Colors.red,
                      ),
                      const SizedBox(height: 18),
                      Divider(color: couleurs.outlineVariant),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.format_list_numbered_rounded,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l.totalRecordedDoses,
                            ),
                          ),
                          Text(
                            '$totalPrises',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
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

  Widget _statCard(
    BuildContext context,
    String titre,
    String valeur,
    IconData icone,
    Color couleur,
    VoidCallback onTap, {
    bool horizontal = false,
  }) {
    final couleurs = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: couleurs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: horizontal
              ? Row(
                  children: [
                    _iconContainer(icone, couleur),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        titre,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      valeur,
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: couleur,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.chevron_right),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _iconContainer(icone, couleur),
                    const SizedBox(height: 16),
                    Text(
                      valeur,
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: couleur,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      titre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Icon(Icons.arrow_forward_rounded, size: 18),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _iconContainer(IconData icon, Color couleur) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(
        icon,
        color: couleur,
        size: 23,
      ),
    );
  }

  Widget _repartitionRow(
    BuildContext context,
    String titre,
    int nombre,
    double proportion,
    Color couleur,
  ) {
    final couleurs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: couleur,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                titre,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$nombre',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${(proportion * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                color: couleurs.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: proportion,
            minHeight: 9,
            color: couleur,
            backgroundColor: couleurs.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}