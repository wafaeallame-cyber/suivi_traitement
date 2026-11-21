import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/traitement_repository.dart';
import '../domain/traitement.dart';
import '../domain/prise_planifiee.dart';

final traitementRepositoryProvider =
    Provider((ref) => TraitementRepository());

final traitementsProvider = FutureProvider<List<Traitement>>((ref) {
  return ref.watch(traitementRepositoryProvider).getAll();
});

final prisesProvider =
    FutureProvider.family<List<PrisePlanifiee>, int>((ref, id) {
  return ref.watch(traitementRepositoryProvider).getPrises(id);
});

// Calcul du taux d'observance d'un traitement
final tauxObservanceProvider =
    FutureProvider.family<double, int>((ref, id) async {
  final prises = await ref.watch(prisesProvider(id).future);

  final prisesTerminees = prises.where(
    (p) => p.statut == 'prise' || p.statut == 'oubliee',
  ).toList();

  if (prisesTerminees.isEmpty) return 0;

  final prisesEffectuees =
      prisesTerminees.where((p) => p.statut == 'prise').length;

  return (prisesEffectuees / prisesTerminees.length) * 100;
});

// Modèle des statistiques globales
class StatistiquesTraitement {
  final int nombreTraitements;
  final int prisesEffectuees;
  final int prisesOubliees;
  final double tauxObservance;

  StatistiquesTraitement({
    required this.nombreTraitements,
    required this.prisesEffectuees,
    required this.prisesOubliees,
    required this.tauxObservance,
  });
}

// Statistiques de tous les traitements
final statistiquesProvider =
    FutureProvider<StatistiquesTraitement>((ref) async {
  final repository = ref.watch(traitementRepositoryProvider);
  final traitements = await ref.watch(traitementsProvider.future);

  int prisesEffectuees = 0;
  int prisesOubliees = 0;

  for (final traitement in traitements) {
    final prises = await repository.getPrises(traitement.id!);

    prisesEffectuees +=
        prises.where((p) => p.statut == 'prise').length;

    prisesOubliees +=
        prises.where((p) => p.statut == 'oubliee').length;
  }

  final total = prisesEffectuees + prisesOubliees;

  final taux = total == 0
      ? 0.0
      : (prisesEffectuees / total) * 100;

  return StatistiquesTraitement(
    nombreTraitements: traitements.length,
    prisesEffectuees: prisesEffectuees,
    prisesOubliees: prisesOubliees,
    tauxObservance: taux,
  );
});

// جميع الجرعات الخاصة بجميع العلاجات
final toutesLesPrisesProvider =
    FutureProvider<List<PrisePlanifiee>>((ref) async {
  final repository = ref.watch(traitementRepositoryProvider);
  final traitements = await ref.watch(traitementsProvider.future);

  final List<PrisePlanifiee> toutesLesPrises = [];

  for (final traitement in traitements) {
    final prises = await repository.getPrises(traitement.id!);
    toutesLesPrises.addAll(prises);
  }

  return toutesLesPrises;
});