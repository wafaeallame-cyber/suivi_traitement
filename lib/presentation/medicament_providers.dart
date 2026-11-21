import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/medicament_repository.dart';
import '../domain/medicament.dart';

final medicamentRepositoryProvider =
    Provider((ref) => MedicamentRepository());

final medicamentsProvider = FutureProvider<List<Medicament>>((ref) {
  return ref.watch(medicamentRepositoryProvider).getAll();
});