import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/medicament.dart';
import '../l10n/app_localizations.dart';
import 'medicament_providers.dart';

const Color _green = Color(0xFF397D70);
const Color _darkGreen = Color(0xFF24594F);
const Color _cream = Color(0xFFEAF2ED);

enum MedicamentFilter {
  tous,
  stockFaible,
  peremptionProche,
  perimes,
}

class MedicamentListScreen extends ConsumerStatefulWidget {
  const MedicamentListScreen({super.key});

  @override
  ConsumerState<MedicamentListScreen> createState() =>
      _MedicamentListScreenState();
}

class _MedicamentListScreenState
    extends ConsumerState<MedicamentListScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  MedicamentFilter _filter = MedicamentFilter.tous;

  Color get _surface =>
      Theme.of(context).colorScheme.surfaceContainerLow;

  Color get _textColor =>
      Theme.of(context).colorScheme.onSurface;

  Color get _secondaryText =>
      Theme.of(context).colorScheme.onSurfaceVariant;

  Color get _background =>
      Theme.of(context).colorScheme.surface;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _stockFaible(Medicament m) =>
      m.stockActuel <= m.seuilAlerte;

  int _joursAvantPeremption(Medicament m) {
    final date = m.datePeremption!;
    final today = DateTime.now();

    final dateNormalisee =
        DateTime(date.year, date.month, date.day);

    final aujourdHui =
        DateTime(today.year, today.month, today.day);

    return dateNormalisee.difference(aujourdHui).inDays;
  }

  bool _peremptionProche(Medicament m) {
    if (m.datePeremption == null) return false;

    final jours = _joursAvantPeremption(m);
    return jours >= 0 && jours <= 30;
  }

  bool _perime(Medicament m) {
    if (m.datePeremption == null) return false;
    return _joursAvantPeremption(m) < 0;
  }

  String _formatQuantite(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  List<Medicament> _filtrer(List<Medicament> list) {
    final recherche =
        _searchController.text.trim().toLowerCase();

    final result = list.where((m) {
      final correspondRecherche =
          m.nom.toLowerCase().contains(recherche) ||
          m.forme.toLowerCase().contains(recherche) ||
          m.dosage.toLowerCase().contains(recherche);

      bool correspondFiltre = true;

      switch (_filter) {
        case MedicamentFilter.tous:
          break;
        case MedicamentFilter.stockFaible:
          correspondFiltre = _stockFaible(m);
          break;
        case MedicamentFilter.peremptionProche:
          correspondFiltre = _peremptionProche(m);
          break;
        case MedicamentFilter.perimes:
          correspondFiltre = _perime(m);
          break;
      }

      return correspondRecherche && correspondFiltre;
    }).toList();

    if (_filter == MedicamentFilter.stockFaible) {
      result.sort(
        (a, b) => a.stockActuel.compareTo(b.stockActuel),
      );
    }

    if (_filter == MedicamentFilter.peremptionProche) {
      result.sort(
        (a, b) => _joursAvantPeremption(a)
            .compareTo(_joursAvantPeremption(b)),
      );
    }

    if (_filter == MedicamentFilter.perimes) {
      result.sort(
        (a, b) => _joursAvantPeremption(b)
            .compareTo(_joursAvantPeremption(a)),
      );
    }

    return result;
  }

  Future<void> _ouvrirEdition(Medicament m) async {
    await context.push('/edition', extra: m);

    if (!mounted) return;
    ref.invalidate(medicamentsProvider);
  }

  Future<void> _ouvrirDetails(Medicament m) async {
    await context.push('/medicament/detail', extra: m);

    if (!mounted) return;
    ref.invalidate(medicamentsProvider);
  }

  Future<void> _confirmDelete(Medicament m) async {
    final l = AppLocalizations.of(context)!;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Text(l.deleteQuestion),
        content: Text(l.deleteMedicationQuestion(m.nom)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );

    if (ok == true && mounted) {
      try {
        await ref
            .read(medicamentRepositoryProvider)
            .delete(m.id!);

        ref.invalidate(medicamentsProvider);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l.error)),
          );
        }
      }
    }
  }

  Widget _buildImage(Medicament m) {
    if (m.imagePath != null &&
        File(m.imagePath!).existsSync()) {
      return CircleAvatar(
        radius: 29,
        backgroundColor: _cream,
        backgroundImage: FileImage(File(m.imagePath!)),
      );
    }

    return const CircleAvatar(
      radius: 29,
      backgroundColor: _cream,
      child: Icon(
        Icons.medication_outlined,
        size: 29,
        color: _green,
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(
          vertical: 15,
          horizontal: 5,
        ),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: color.withValues(alpha: 0.12),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(height: 9),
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
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(
    String label,
    MedicamentFilter filter,
  ) {
    final selected = _filter == filter;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) {
          setState(() {
            _filter = filter;
          });
        },
        backgroundColor: _surface,
        selectedColor: _green,
        side: BorderSide(
          color: selected
              ? _green
              : Theme.of(context).colorScheme.outlineVariant,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        labelStyle: TextStyle(
          color: selected ? Colors.white : _textColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _infoBadge({
    required String text,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 7),
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationCard(
    Medicament m,
    AppLocalizations l,
  ) {
    final stockFaible = _stockFaible(m);
    final perime = _perime(m);
    final peremptionProche = _peremptionProche(m);

    final stockColor = m.stockActuel <= 0
        ? Colors.red.shade700
        : stockFaible
            ? Colors.orange.shade800
            : _green;

    final stockMessage = m.stockActuel <= 0
        ? l.stockEmpty
        : stockFaible
            ? l.stockLow
            : l.stockAvailable;

    final dateMessage = perime
        ? l.medicationExpired
        : peremptionProche
            ? l.expirySoon
            : null;

    final quantiteAAjouter =
        (m.seuilAlerte - m.stockActuel)
            .clamp(0.0, double.infinity)
            .toDouble();

    final joursRestants = m.datePeremption != null
        ? _joursAvantPeremption(m)
        : null;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 0.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _ouvrirDetails(m),
              child: _buildImage(m),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: InkWell(
                onTap: () => _ouvrirDetails(m),
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.nom,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: _textColor,
                      ),
                    ),
                    if (m.forme.isNotEmpty ||
                        m.dosage.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${m.forme} ${m.dosage}'.trim(),
                        style: TextStyle(
                          color: _secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 16,
                          color: stockColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${l.stockLabel} ${_formatQuantite(m.stockActuel)} ${m.unite}',
                            style: TextStyle(
                              color: stockColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stockMessage,
                      style: TextStyle(
                        color: stockColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (_filter == MedicamentFilter.stockFaible &&
                        stockFaible)
                      _infoBadge(
                        text: '${l.quantityToAdd} : '
                            '${_formatQuantite(quantiteAAjouter)} ${m.unite}',
                        color: Colors.deepOrange,
                        icon: Icons.add_circle_outline,
                      ),
                    if (m.datePeremption != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: perime
                                ? Colors.red
                                : peremptionProche
                                    ? Colors.orange
                                    : _secondaryText,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${l.expiryLabel} '
                              '${m.datePeremption!.day.toString().padLeft(2, '0')}/'
                              '${m.datePeremption!.month.toString().padLeft(2, '0')}/'
                              '${m.datePeremption!.year}',
                              style: TextStyle(
                                color: perime
                                    ? Colors.red
                                    : peremptionProche
                                        ? Colors.orange
                                        : _secondaryText,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (dateMessage != null)
                      _infoBadge(
                        text: dateMessage,
                        color: perime
                            ? Colors.red
                            : Colors.orange.shade800,
                        icon: perime
                            ? Icons.warning_amber_rounded
                            : Icons.schedule,
                      ),
                    if (_filter == MedicamentFilter.peremptionProche &&
                        joursRestants != null)
                      _infoBadge(
                        text: joursRestants == 0
                            ? l.expiresToday
                            : l.expiresInDays(joursRestants),
                        color: Colors.deepOrange,
                        icon: Icons.timer_outlined,
                      ),
                    if (_filter == MedicamentFilter.perimes &&
                        joursRestants != null)
                      _infoBadge(
                        text: l.expiredSinceDays(-joursRestants),
                        color: Colors.red,
                        icon: Icons.event_busy_outlined,
                      ),
                  ],
                ),
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                color: _secondaryText,
              ),
              color: Theme.of(context).colorScheme.surfaceContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              onSelected: (value) {
                if (value == 'edit') {
                  _ouvrirEdition(m);
                } else if (value == 'delete') {
                  _confirmDelete(m);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(Icons.edit_outlined, color: _green),
                      const SizedBox(width: 9),
                      Text(l.editMedication),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(Icons.delete_outline, color: Colors.red),
                      const SizedBox(width: 9),
                      Text(l.delete),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: _cream.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.medication_outlined,
                color: _green,
                size: 42,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _textColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final medicaments = ref.watch(medicamentsProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: colors.onSurface,
        elevation: 0,
        centerTitle: false,
        title: Text(
          l.myMedications,
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
      ),
      body: medicaments.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: _green),
        ),
        error: (e, _) => Center(
          child: Text(
            l.error,
            style: TextStyle(color: _textColor),
          ),
        ),
        data: (list) {
          final filteredList = _filtrer(list);

          final total = list.length;

          final stockDisponible = list
              .where((m) => m.stockActuel > m.seuilAlerte)
              .length;

          final stockFaible = list.where(_stockFaible).length;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 5, 16, 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(19),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_green, _darkGreen],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.stockManagementTitle,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  l.stockManagementDescription,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.medication_liquid_outlined,
                            color: Colors.white,
                            size: 42,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 17),
                    Container(
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colors.outlineVariant,
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: TextStyle(color: _textColor),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: l.searchMedication,
                          hintStyle: TextStyle(
                            color: _secondaryText,
                            fontSize: 13,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: _green,
                          ),
                          suffixIcon:
                              _searchController.text.isEmpty
                                  ? null
                                  : IconButton(
                                      icon: Icon(
                                        Icons.close,
                                        color: _secondaryText,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {});
                                      },
                                    ),
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 17),
                    Row(
                      children: [
                        _buildStatCard(
                          title: l.totalMedications,
                          value: total,
                          icon: Icons.medication_outlined,
                          color: _green,
                        ),
                        _buildStatCard(
                          title: l.availableStock,
                          value: stockDisponible,
                          icon: Icons.check_circle_outline,
                          color: const Color(0xFF5A9274),
                        ),
                        _buildStatCard(
                          title: l.lowStockCount,
                          value: stockFaible,
                          icon: Icons.warning_amber_rounded,
                          color: const Color(0xFFC17A43),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 43,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _buildFilterButton(
                      l.filterAll,
                      MedicamentFilter.tous,
                    ),
                    _buildFilterButton(
                      l.filterLowStock,
                      MedicamentFilter.stockFaible,
                    ),
                    _buildFilterButton(
                      l.filterExpiringSoon,
                      MedicamentFilter.peremptionProche,
                    ),
                    _buildFilterButton(
                      l.filterExpired,
                      MedicamentFilter.perimes,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filteredList.isEmpty
                    ? _emptyState(
                        list.isEmpty
                            ? l.noMedication
                            : l.noMedicationFound,
                      )
                    : RefreshIndicator(
                        color: _green,
                        onRefresh: () async {
                          ref.invalidate(medicamentsProvider);
                          await ref.read(
                            medicamentsProvider.future,
                          );
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.only(
                            top: 5,
                            bottom: 100,
                          ),
                          itemCount: filteredList.length,
                          itemBuilder: (context, i) {
                            return _buildMedicationCard(
                              filteredList[i],
                              l,
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'medicament_fab',
        backgroundColor: _green,
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: () async {
          await context.push('/ajout');

          if (!mounted) return;
          ref.invalidate(medicamentsProvider);
        },
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}