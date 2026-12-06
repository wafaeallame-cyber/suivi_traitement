
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/traitement.dart';
import '../l10n/app_localizations.dart';
import 'traitement_providers.dart';

const Color _green = Color(0xFF397D70);
const Color _darkGreen = Color(0xFF24594F);

class TraitementListScreen extends ConsumerWidget {
  const TraitementListScreen({super.key});

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  String _statut(Traitement t, AppLocalizations l) {
    if (!t.actif) return l.stopped;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(t.dateFin.year, t.dateFin.month, t.dateFin.day);

    if (today.isAfter(end)) return l.completed;
    return l.inProgress;
  }

  Color _statusColor(Traitement t) {
    if (!t.actif) return Colors.grey;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(t.dateFin.year, t.dateFin.month, t.dateFin.day);

    if (today.isAfter(end)) return const Color(0xFF6486B0);
    return _green;
  }

  Widget _statCard(
    BuildContext context, {
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 5),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: color.withOpacity(0.18)),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 9),
            Text(
              '$value',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 23,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    BuildContext context, {
    required IconData icon,
    required String text,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 7),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _renouveler(
    BuildContext context,
    WidgetRef ref,
    Traitement t,
  ) async {
    final l = AppLocalizations.of(context)!;
    final today = DateUtils.dateOnly(DateTime.now());

    final date = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(2100),
    );

    if (date == null || !context.mounted) return;

    final controller = TextEditingController(
      text: '${t.dureeJours}',
    );

    final duree = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.renewTreatment),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l.newDurationDays,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text.trim());

              if (value == null || value < 1 || value > 365) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l.durationRangeError)),
                );
                return;
              }

              Navigator.pop(dialogContext, value);
            },
            child: Text(l.confirm),
          ),
        ],
      ),
    );

    controller.dispose();

    if (duree == null || !context.mounted) return;

    try {
      final repository = ref.read(traitementRepositoryProvider);

      if (!t.actif) {
        await repository.reprendre(t, date, duree);
      } else {
        await repository.renouveler(t, date, duree);
      }

      ref.invalidate(traitementsProvider);
      ref.invalidate(statistiquesProvider);
      ref.invalidate(toutesLesPrisesProvider);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t.actif ? l.treatmentCreated : l.inProgress,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l.error}: $e')),
      );
    }
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    Traitement t,
    String action,
  ) async {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    if (action == 'modifier') {
      await context.push('/traitement/edition', extra: t);

      if (!context.mounted) return;

      ref.invalidate(traitementsProvider);
      ref.invalidate(statistiquesProvider);
      ref.invalidate(toutesLesPrisesProvider);
      return;
    }

    if (action == 'renouveler') {
      await _renouveler(context, ref, t);
      return;
    }

    if (action == 'arreter') {
      final confirmer = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(l.stop),
          content: Text(l.confirmStopTreatment),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _green,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l.stop),
            ),
          ],
        ),
      );

      if (confirmer != true || !context.mounted) return;

      try {
        await ref.read(traitementRepositoryProvider).arreter(t.id!);

        ref.invalidate(traitementsProvider);
        ref.invalidate(statistiquesProvider);
        ref.invalidate(toutesLesPrisesProvider);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l.error}: $e')),
          );
        }
      }

      return;
    }

    if (action == 'supprimer') {
      final confirmer = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(l.deleteQuestion),
          content: Text(l.confirmDeleteTreatment),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l.delete),
            ),
          ],
        ),
      );

      if (confirmer != true || !context.mounted) return;

      try {
        await ref.read(traitementRepositoryProvider).delete(t.id!);

        ref.invalidate(traitementsProvider);
        ref.invalidate(statistiquesProvider);
        ref.invalidate(toutesLesPrisesProvider);

        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.delete)),
        );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l.error}: $e')),
          );
        }
      }
    }
  }

  Widget _treatmentCard(
    BuildContext context,
    WidgetRef ref,
    Traitement t,
    AppLocalizations l,
  ) {
    final colors = Theme.of(context).colorScheme;
    final status = _statut(t, l);
    final statusColor = _statusColor(t);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.outlineVariant.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            context.push('/traitement/detail', extra: t);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 49,
                      height: 49,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.medication_outlined,
                        color: colors.onPrimaryContainer,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.medicamentNom ?? l.medication,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            t.dose,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert,
                        color: colors.onSurfaceVariant,
                      ),
                      color: colors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      onSelected: (action) {
                        _handleAction(context, ref, t, action);
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'modifier',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.edit_outlined,
                                color: _green,
                                size: 20,
                              ),
                              const SizedBox(width: 9),
                              Text(l.edit),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'renouveler',
                          child: Row(
                            children: [
                              Icon(
                                t.actif
                                    ? Icons.refresh
                                    : Icons.play_circle_outline,
                                color: _green,
                                size: 20,
                              ),
                              const SizedBox(width: 9),
                              Text(
                                t.actif ? l.renew : 'Reprendre',
                              ),
                            ],
                          ),
                        ),
                        if (t.actif)
                          PopupMenuItem(
                            value: 'arreter',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.stop_circle_outlined,
                                  color: Colors.orange,
                                  size: 20,
                                ),
                                const SizedBox(width: 9),
                                Text(l.stop),
                              ],
                            ),
                          ),
                        PopupMenuItem(
                          value: 'supprimer',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                                size: 20,
                              ),
                              const SizedBox(width: 9),
                              Text(l.delete),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _statusBadge(status, statusColor),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      _infoRow(
                        context,
                        icon: Icons.access_time_rounded,
                        text: t.horaires.join('  •  '),
                      ),
                      const SizedBox(height: 11),
                      _infoRow(
                        context,
                        icon: Icons.restaurant_outlined,
                        text: t.repasLabel,
                      ),
                      const SizedBox(height: 11),
                      _infoRow(
                        context,
                        icon: Icons.calendar_month_outlined,
                        text: '${_fmt(t.dateDebut)}  →  ${_fmt(t.dateFin)}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Divider(height: 1, color: colors.outlineVariant),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      l.seeDetails,
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: colors.primary,
                      size: 13,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState(
    BuildContext context,
    String message,
    AppLocalizations l,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(23),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.medical_services_outlined,
                size: 45,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 17),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.firstTreatmentHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final traitements = ref.watch(traitementsProvider);

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        title: Text(
          l.myTreatments,
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
      ),
      body: traitements.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: colors.primary),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              l.error,
              style: TextStyle(color: colors.error),
            ),
          ),
        ),
        data: (list) {
          final actifs = list.where((t) => t.actif).length;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 5, 16, 17),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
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
                                  l.treatmentTrackingTitle,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  l.treatmentTrackingDescription,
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
                            Icons.health_and_safety_outlined,
                            color: Colors.white,
                            size: 43,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 17),
                    Row(
                      children: [
                        _statCard(
                          context,
                          title: l.all,
                          value: list.length,
                          icon: Icons.medical_services_outlined,
                          color: _green,
                        ),
                        const SizedBox(width: 10),
                        _statCard(
                          context,
                          title: l.activeTreatments,
                          value: actifs,
                          icon: Icons.check_circle_outline,
                          color: const Color(0xFF5A9274),
                        ),
                        const SizedBox(width: 10),
                        _statCard(
                          context,
                          title: l.stoppedTreatments,
                          value: list.length - actifs,
                          icon: Icons.pause_circle_outline,
                          color: const Color(0xFF8A9290),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? _emptyState(context, l.noTreatment, l)
                    : RefreshIndicator(
                        color: colors.primary,
                        onRefresh: () async {
                          ref.invalidate(traitementsProvider);
                          await ref.read(traitementsProvider.future);
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            100,
                          ),
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            return _treatmentCard(
                              context,
                              ref,
                              list[index],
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
        heroTag: 'traitement_fab',
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 4,
        onPressed: () async {
          await context.push('/traitement/ajout');

          if (!context.mounted) return;

          ref.invalidate(traitementsProvider);
          ref.invalidate(statistiquesProvider);
          ref.invalidate(toutesLesPrisesProvider);
        },
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
