
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/database_helper.dart';
import '../l10n/app_localizations.dart';
import '../domain/prise_planifiee.dart';
import '../domain/traitement.dart';
import 'medicament_list_screen.dart';
import 'traitement_list_screen.dart';
import 'suivi_prises_screen.dart';
import 'medicament_providers.dart';
import 'traitement_providers.dart';

final profilAccueilProvider =
    FutureProvider<Map<String, dynamic>?>((ref) {
  return DatabaseHelper.instance.getProfil();
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    final statistiques = ref.watch(statistiquesProvider);
    final medicaments = ref.watch(medicamentsProvider);
    final profil = ref.watch(profilAccueilProvider);
    final traitements = ref.watch(traitementsProvider);
    final toutesLesPrises = ref.watch(toutesLesPrisesProvider);

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: RefreshIndicator(
          color: colors.primary,
          onRefresh: () async {
            ref.invalidate(profilAccueilProvider);
            ref.invalidate(statistiquesProvider);
            ref.invalidate(medicamentsProvider);
            ref.invalidate(traitementsProvider);
            ref.invalidate(toutesLesPrisesProvider);

            await Future.wait([
              ref.read(profilAccueilProvider.future),
              ref.read(statistiquesProvider.future),
              ref.read(medicamentsProvider.future),
              ref.read(traitementsProvider.future),
              ref.read(toutesLesPrisesProvider.future),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.appTitle,
                            style: TextStyle(
                              fontSize: 14,
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          profil.when(
                            loading: () => Text(
                              l.home,
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                              ),
                            ),
                            error: (_, _) => Text(
                              l.home,
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                              ),
                            ),
                            data: (data) {
                              final prenom =
                                  data?['prenom']?.toString().trim() ?? '';
                              final nom =
                                  data?['nom']?.toString().trim() ?? '';
                              final nomComplet = '$prenom $nom'.trim();

                              return Text(
                                nomComplet.isEmpty
                                    ? l.home
                                    : l.greeting(prenom),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                  color: colors.onSurface,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    profil.when(
                      loading: () => _profileButton(
                        context,
                        ref,
                        null,
                        colors,
                      ),
                      error: (_, _) => _profileButton(
                        context,
                        ref,
                        null,
                        colors,
                      ),
                      data: (data) => _profileButton(
                        context,
                        ref,
                        data?['photo']?.toString(),
                        colors,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Bannière principale
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colors.primary,
                        colors.primary.withValues(alpha: 0.75),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.20),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.favorite_outline_rounded,
                        color: colors.onPrimary,
                        size: 30,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l.homeHeroTitle,
                        style: TextStyle(
                          color: colors.onPrimary,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.homeHeroDescription,
                        style: TextStyle(
                          color: colors.onPrimary.withValues(alpha: 0.88),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Icon(
                            Icons.health_and_safety_outlined,
                            color: colors.onPrimary,
                            size: 19,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l.appTitle,
                            style: TextStyle(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                _sectionTitle(l.dailyTracking, colors),
                const SizedBox(height: 14),

                toutesLesPrises.when(
                  loading: () => _loadingCard(colors),
                  error: (_, _) => _errorCard(l.error, colors),
                  data: (prises) => _dailySummary(prises, l, colors),
                ),

                const SizedBox(height: 24),

                _sectionTitle(l.nextDose, colors),
                const SizedBox(height: 14),

                toutesLesPrises.when(
                  loading: () => _loadingCard(colors),
                  error: (_, _) => _errorCard(l.error, colors),
                  data: (prises) => traitements.when(
                    loading: () => _loadingCard(colors),
                    error: (_, _) => _errorCard(l.error, colors),
                    data: (items) => _nextDoseCard(
                      prises,
                      items,
                      l,
                      colors,
                    ),
                  ),
                ),

                const SizedBox(height: 26),

                _sectionTitle(l.quickAccess, colors),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _quickAccess(
                        context,
                        icon: Icons.medication_outlined,
                        title: l.myMedications,
                        color: colors.primary,
                        colors: colors,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const MedicamentListScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _quickAccess(
                        context,
                        icon: Icons.medical_services_outlined,
                        title: l.myTreatments,
                        color: colors.secondary,
                        colors: colors,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const TraitementListScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _quickAccess(
                        context,
                        icon: Icons.calendar_month_outlined,
                        title: l.medicationTracking,
                        color: colors.tertiary,
                        colors: colors,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const SuiviPrisesScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                _sectionTitle(l.statistics, colors),
                const SizedBox(height: 14),

                medicaments.when(
                  loading: () => _loadingCard(colors),
                  error: (_, _) => _errorCard(l.error, colors),
                  data: (items) => _summaryCard(
                    icon: Icons.medication_outlined,
                    title: l.myMedications,
                    value: '${items.length}',
                    colors: colors,
                  ),
                ),

                const SizedBox(height: 12),

                statistiques.when(
                  loading: () => _loadingCard(colors),
                  error: (_, _) => _errorCard(l.error, colors),
                  data: (stats) => Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _smallStat(
                              icon: Icons.assignment_outlined,
                              title: l.allTreatments,
                              value: '${stats.nombreTraitements}',
                              colors: colors,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _smallStat(
                              icon: Icons.check_circle_outline,
                              title: l.takenDoses,
                              value: '${stats.prisesEffectuees}',
                              colors: colors,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _smallStat(
                        icon: Icons.event_busy_outlined,
                        title: l.missedDoses,
                        value: '${stats.prisesOubliees}',
                        fullWidth: true,
                        colors: colors,
                      ),
                      const SizedBox(height: 18),
                      _adherenceCard(
                        l.globalAdherenceRate,
                        stats.tauxObservance,
                        colors,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _profileButton(
    BuildContext context,
    WidgetRef ref,
    String? photoPath,
    ColorScheme colors,
  ) {
    final photoExiste = photoPath != null &&
        photoPath.isNotEmpty &&
        File(photoPath).existsSync();

    return GestureDetector(
      onTap: () async {
        await context.push('/profil');
        ref.invalidate(profilAccueilProvider);
      },
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colors.primary, width: 2),
        ),
        child: CircleAvatar(
          radius: 25,
          backgroundColor: colors.primaryContainer,
          backgroundImage:
              photoExiste ? FileImage(File(photoPath)) : null,
          child: !photoExiste
              ? Icon(
                  Icons.person_rounded,
                  color: colors.onPrimaryContainer,
                  size: 28,
                )
              : null,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, ColorScheme colors) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.bold,
        color: colors.onSurface,
      ),
    );
  }

  Widget _dailySummary(
    List<PrisePlanifiee> prises,
    AppLocalizations l,
    ColorScheme colors,
  ) {
    final now = DateTime.now();

    final aujourdHui = prises.where(
      (p) =>
          p.dateHeure.year == now.year &&
          p.dateHeure.month == now.month &&
          p.dateHeure.day == now.day,
    ).toList();

    final effectuees =
        aujourdHui.where((p) => p.statut == 'prise').length;

    final oubliees =
        aujourdHui.where((p) => p.statut == 'oubliee').length;

    final restantes =
        aujourdHui.where((p) => p.statut == 'planifiee').length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _dailyItem(
                  icon: Icons.check_circle_outline,
                  label: l.performed,
                  value: effectuees,
                  color: colors.primary,
                  textColor: colors.onSurface,
                ),
              ),
              Expanded(
                child: _dailyItem(
                  icon: Icons.schedule,
                  label: l.remaining,
                  value: restantes,
                  color: const Color(0xFFB28A43),
                  textColor: colors.onSurface,
                ),
              ),
              Expanded(
                child: _dailyItem(
                  icon: Icons.event_busy_outlined,
                  label: l.missed,
                  value: oubliees,
                  color: const Color(0xFFB75B5B),
                  textColor: colors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: aujourdHui.isEmpty
                  ? 0
                  : effectuees / aujourdHui.length,
              minHeight: 9,
              backgroundColor: colors.primaryContainer,
              valueColor:
                  AlwaysStoppedAnimation(colors.primary),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l.scheduledToday(aujourdHui.length),
              style: TextStyle(
                fontSize: 12,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dailyItem({
    required IconData icon,
    required String label,
    required int value,
    required Color color,
    required Color textColor,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 23),
        const SizedBox(height: 7),
        Text(
          '$value',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _nextDoseCard(
    List<PrisePlanifiee> prises,
    List<Traitement> traitements,
    AppLocalizations l,
    ColorScheme colors,
  ) {
    final now = DateTime.now();

    final prochaines = prises.where(
      (p) =>
          p.statut == 'planifiee' &&
          !p.dateHeure.isBefore(now),
    ).toList()
      ..sort((a, b) => a.dateHeure.compareTo(b.dateHeure));

    if (prochaines.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              color: colors.primary,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l.noUpcomingDose,
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final prochaine = prochaines.first;

    Traitement? traitement;
    for (final t in traitements) {
      if (t.id == prochaine.traitementId) {
        traitement = t;
        break;
      }
    }

    final nomMedicament =
        traitement?.medicamentNom ?? l.medication;

    final date = prochaine.dateHeure;

    final heure =
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';

    final dateTexte =
        date.year == now.year &&
                date.month == now.month &&
                date.day == now.day
            ? l.today
            : '${date.day}/${date.month}/${date.year}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              Icons.medication_outlined,
              color: colors.onPrimaryContainer,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nomMedicament,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$dateTexte • $heure',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    l.upcoming,
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickAccess(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required ColorScheme colors,
    required VoidCallback onTap,
  }) {
    return Material(
      color: colors.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 17,
            horizontal: 7,
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 25),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required String title,
    required String value,
    required ColorScheme colors,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _iconContainer(icon, colors.primary, colors),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: colors.primary,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallStat({
    required IconData icon,
    required String title,
    required String value,
    required ColorScheme colors,
    bool fullWidth = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _iconContainer(icon, colors.primary, colors),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: colors.primary,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _adherenceCard(
    String title,
    double taux,
    ColorScheme colors,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.favorite_rounded,
                color: colors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: colors.onSurface,
                  ),
                ),
              ),
              Text(
                '${taux.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: (taux / 100).clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: colors.primaryContainer,
              valueColor:
                  AlwaysStoppedAnimation(colors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconContainer(
    IconData icon,
    Color color,
    ColorScheme colors,
  ) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        icon,
        color: color,
        size: 23,
      ),
    );
  }

  Widget _loadingCard(ColorScheme colors) {
    return Container(
      height: 75,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          color: colors.primary,
          strokeWidth: 2,
        ),
      ),
    );
  }

  Widget _errorCard(String message, ColorScheme colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        message,
        style: TextStyle(color: colors.onSurface),
      ),
    );
  }
}
