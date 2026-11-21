import 'dart:io';

import 'package:flutter/material.dart';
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

const Color _green = Color(0xFF397D70);
const Color _darkGreen = Color(0xFF24594F);
const Color _background = Color(0xFFF5F8F6);
const Color _cream = Color(0xFFEAF2ED);

final profilAccueilProvider =
    FutureProvider<Map<String, dynamic>?>((ref) {
  return DatabaseHelper.instance.getProfil();
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;

    final statistiques = ref.watch(statistiquesProvider);
    final medicaments = ref.watch(medicamentsProvider);
    final profil = ref.watch(profilAccueilProvider);
    final traitements = ref.watch(traitementsProvider);
    final toutesLesPrises = ref.watch(toutesLesPrisesProvider);

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: RefreshIndicator(
          color: _green,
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
                            style: const TextStyle(
                              fontSize: 14,
                              color: _green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          profil.when(
                            loading: () => Text(
                              l.home,
                              style: const TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: _darkGreen,
                              ),
                            ),
                            error: (_, __) => Text(
                              l.home,
                              style: const TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: _darkGreen,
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
                                style: const TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                  color: _darkGreen,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    profil.when(
                      loading: () => _profileButton(context, ref, null),
                      error: (_, __) => _profileButton(context, ref, null),
                      data: (data) => _profileButton(
                        context,
                        ref,
                        data?['photo']?.toString(),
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
                    gradient: const LinearGradient(
                      colors: [_green, _darkGreen],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: _green.withOpacity(0.20),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.favorite_outline_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l.homeHeroTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.homeHeroDescription,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.88),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          const Icon(
                            Icons.health_and_safety_outlined,
                            color: Colors.white,
                            size: 19,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l.appTitle,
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

                const SizedBox(height: 26),

                _sectionTitle(l.dailyTracking),
                const SizedBox(height: 14),

                toutesLesPrises.when(
                  loading: () => _loadingCard(),
                  error: (_, __) => _errorCard(l.error),
                  data: (prises) => _dailySummary(prises, l),
                ),

                const SizedBox(height: 24),

                _sectionTitle(l.nextDose),
                const SizedBox(height: 14),

                toutesLesPrises.when(
                  loading: () => _loadingCard(),
                  error: (_, __) => _errorCard(l.error),
                  data: (prises) => traitements.when(
                    loading: () => _loadingCard(),
                    error: (_, __) => _errorCard(l.error),
                    data: (items) => _nextDoseCard(prises, items, l),
                  ),
                ),

                const SizedBox(height: 26),

                _sectionTitle(l.quickAccess),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _quickAccess(
                        context,
                        icon: Icons.medication_outlined,
                        title: l.myMedications,
                        color: const Color(0xFF4D8D80),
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
                        color: const Color(0xFF648B75),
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
                        color: const Color(0xFF779B8B),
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

                _sectionTitle(l.statistics),
                const SizedBox(height: 14),

                medicaments.when(
                  loading: () => _loadingCard(),
                  error: (_, __) => _errorCard(l.error),
                  data: (items) => _summaryCard(
                    icon: Icons.medication_outlined,
                    title: l.myMedications,
                    value: '${items.length}',
                  ),
                ),

                const SizedBox(height: 12),

                statistiques.when(
                  loading: () => _loadingCard(),
                  error: (_, __) => _errorCard(l.error),
                  data: (stats) => Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _smallStat(
                              icon: Icons.assignment_outlined,
                              title: l.allTreatments,
                              value: '${stats.nombreTraitements}',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _smallStat(
                              icon: Icons.check_circle_outline,
                              title: l.takenDoses,
                              value: '${stats.prisesEffectuees}',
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
                      ),
                      const SizedBox(height: 18),
                      _adherenceCard(
                        l.globalAdherenceRate,
                        stats.tauxObservance,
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
          border: Border.all(color: _green, width: 2),
        ),
        child: CircleAvatar(
          radius: 25,
          backgroundColor: _cream,
          backgroundImage:
              photoExiste ? FileImage(File(photoPath)) : null,
          child: !photoExiste
              ? const Icon(
                  Icons.person_rounded,
                  color: _green,
                  size: 28,
                )
              : null,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.bold,
        color: _darkGreen,
      ),
    );
  }

  Widget _dailySummary(
    List<PrisePlanifiee> prises,
    AppLocalizations l,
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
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
                  color: _green,
                ),
              ),
              Expanded(
                child: _dailyItem(
                  icon: Icons.schedule,
                  label: l.remaining,
                  value: restantes,
                  color: const Color(0xFFB28A43),
                ),
              ),
              Expanded(
                child: _dailyItem(
                  icon: Icons.event_busy_outlined,
                  label: l.missed,
                  value: oubliees,
                  color: const Color(0xFFB75B5B),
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
              backgroundColor: _cream,
              valueColor:
                  const AlwaysStoppedAnimation(_green),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l.scheduledToday(aujourdHui.length),
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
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
          style: const TextStyle(
            fontSize: 11,
            color: _darkGreen,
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: _green,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l.noUpcomingDose,
                style: const TextStyle(
                  color: _darkGreen,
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _green.withOpacity(0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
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
              color: _cream,
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.medication_outlined,
              color: _green,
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
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _darkGreen,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$dateTexte • $heure',
                  style: const TextStyle(
                    color: _green,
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
                    color: _cream,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    l.upcoming,
                    style: const TextStyle(
                      color: _darkGreen,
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
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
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
                  color: color.withOpacity(0.12),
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
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _darkGreen,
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
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _iconContainer(icon, _green),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: _darkGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: _green,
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
    bool fullWidth = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _iconContainer(icon, _green),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: _darkGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: _green,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _adherenceCard(String title, double taux) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.favorite_rounded,
                color: _green,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: _darkGreen,
                  ),
                ),
              ),
              Text(
                '${taux.toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _green,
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
              backgroundColor: _cream,
              valueColor:
                  const AlwaysStoppedAnimation(_green),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconContainer(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: color, size: 23),
    );
  }

  Widget _loadingCard() {
    return Container(
      height: 75,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          color: _green,
          strokeWidth: 2,
        ),
      ),
    );
  }

  Widget _errorCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(message),
    );
  }
}