import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';

import '../l10n/app_localizations.dart';
import 'traitement_providers.dart';

const Color _green = Color(0xFF397D70);

class SuiviPrisesScreen extends ConsumerStatefulWidget {
  const SuiviPrisesScreen({super.key});

  @override
  ConsumerState<SuiviPrisesScreen> createState() =>
      _SuiviPrisesScreenState();
}

class _SuiviPrisesScreenState
    extends ConsumerState<SuiviPrisesScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Color _dayColorForDate(List<dynamic> prises, DateTime day) {
    final jour = prises.where(
      (p) => _sameDay(p.dateHeure, day),
    ).toList();

    if (jour.isEmpty) return Colors.transparent;

    final prisesEffectuees =
        jour.where((p) => p.statut == 'prise').length;
    final oubliees =
        jour.where((p) => p.statut == 'oubliee').length;

    if (oubliees == 0 && prisesEffectuees > 0) {
      return const Color(0xFF5A9274);
    }
    if (prisesEffectuees == 0 && oubliees > 0) {
      return const Color(0xFFE16B68);
    }
    if (prisesEffectuees > 0 && oubliees > 0) {
      return const Color(0xFFE5A34B);
    }
    return Colors.grey;
  }

  Widget _legendItem(
    BuildContext context,
    Color color,
    String text,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 10,
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _statCard(
    BuildContext context, {
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 5,
        ),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _doseCard({
    required BuildContext context,
    required dynamic prise,
    required dynamic traitement,
    required AppLocalizations l,
  }) {
    final colors = Theme.of(context).colorScheme;

    final statut = prise.statut;
    final effectuee = statut == 'prise';
    final oubliee = statut == 'oubliee';

    final color = effectuee
        ? const Color(0xFF5A9274)
        : oubliee
            ? const Color(0xFFE16B68)
            : const Color(0xFFE5A34B);

    final statutTexte = effectuee
        ? l.taken
        : oubliee
            ? l.missed
            : l.pending;

    final heure =
        '${prise.dateHeure.hour.toString().padLeft(2, '0')}:'
        '${prise.dateHeure.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: colors.outlineVariant.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withOpacity(0.025),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              effectuee
                  ? Icons.check_circle_outline
                  : oubliee
                      ? Icons.cancel_outlined
                      : Icons.schedule_rounded,
              color: color,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  traitement?.medicamentNom ?? l.medication,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${l.dose} : ${traitement?.dose ?? '-'}',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 13,
                      color: _green,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      heure,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              statutTexte,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    final prisesAsync = ref.watch(toutesLesPrisesProvider);
    final traitementsAsync = ref.watch(traitementsProvider);

    final language = Localizations.localeOf(context).languageCode;
    final calendarLocale = language == 'fr'
        ? 'fr_FR'
        : language == 'ar'
            ? 'ar'
            : 'en_US';

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        title: Text(
          l.medicationTracking,
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
      ),
      body: prisesAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: colors.primary),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              l.error,
              style: TextStyle(color: colors.error),
            ),
          ),
        ),
        data: (prises) {
          final prisesJour = prises.where(
            (p) => _sameDay(p.dateHeure, _selectedDay),
          ).toList()
            ..sort((a, b) =>
                a.dateHeure.compareTo(b.dateHeure));

          final effectuees =
              prisesJour.where((p) => p.statut == 'prise').length;
          final oubliees =
              prisesJour.where((p) => p.statut == 'oubliee').length;
          final enAttente =
              prisesJour.where((p) => p.statut == 'planifiee').length;

          final traitements = traitementsAsync.value ?? [];

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 5, 16, 25),
            children: [
              // Bannière
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_green, Color(0xFF24594F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(21),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.medicationTracking,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            l.followDosesDescription,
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
                      Icons.calendar_month_rounded,
                      color: Colors.white,
                      size: 42,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Calendrier
              Container(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(21),
                  border: Border.all(
                    color: colors.outlineVariant.withOpacity(0.5),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _focusedDay = DateTime(
                                _focusedDay.year,
                                _focusedDay.month - 1,
                              );
                            });
                          },
                          icon: Icon(
                            Icons.chevron_left,
                            color: colors.primary,
                          ),
                        ),
                        Text(
                          '${_focusedDay.month.toString().padLeft(2, '0')} / ${_focusedDay.year}',
                          style: TextStyle(
                            color: colors.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _focusedDay = DateTime(
                                _focusedDay.year,
                                _focusedDay.month + 1,
                              );
                            });
                          },
                          icon: Icon(
                            Icons.chevron_right,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                    TableCalendar(
                      locale: calendarLocale,
                      headerVisible: false,
                      firstDay: DateTime(2020),
                      lastDay: DateTime(2035),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) =>
                          _sameDay(day, _selectedDay),
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });
                      },
                      onPageChanged: (focusedDay) {
                        _focusedDay = focusedDay;
                      },
                      daysOfWeekStyle: DaysOfWeekStyle(
                        weekdayStyle: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                        weekendStyle: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                      calendarStyle: CalendarStyle(
                        outsideDaysVisible: false,
                        todayDecoration: BoxDecoration(
                          color: colors.primary.withOpacity(0.18),
                          shape: BoxShape.circle,
                        ),
                        todayTextStyle: TextStyle(
                          color: colors.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                        selectedDecoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                        selectedTextStyle: TextStyle(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                        defaultTextStyle: TextStyle(
                          color: colors.onSurface,
                          fontSize: 12,
                        ),
                        weekendTextStyle: TextStyle(
                          color: colors.onSurface,
                          fontSize: 12,
                        ),
                      ),
                      calendarBuilders: CalendarBuilders(
                        markerBuilder: (context, day, events) {
                          final color =
                              _dayColorForDate(prises, day);

                          if (color == Colors.transparent) {
                            return const SizedBox.shrink();
                          }

                          return Positioned(
                            bottom: 4,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Légende
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceAround,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _legendItem(
                      context,
                      const Color(0xFF5A9274),
                      l.taken,
                    ),
                    _legendItem(
                      context,
                      const Color(0xFFE16B68),
                      l.missed,
                    ),
                    _legendItem(
                      context,
                      const Color(0xFFE5A34B),
                      l.pending,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Date sélectionnée
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.calendar_today_outlined,
                      color: colors.onPrimaryContainer,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${l.dosesOf} ${_selectedDay.day.toString().padLeft(2, '0')}/'
                      '${_selectedDay.month.toString().padLeft(2, '0')}/'
                      '${_selectedDay.year}',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 13),

              // Statistiques
              Row(
                children: [
                  _statCard(
                    context,
                    title: l.taken,
                    count: effectuees,
                    icon: Icons.check_circle_outline,
                    color: const Color(0xFF5A9274),
                  ),
                  const SizedBox(width: 9),
                  _statCard(
                    context,
                    title: l.missed,
                    count: oubliees,
                    icon: Icons.cancel_outlined,
                    color: const Color(0xFFE16B68),
                  ),
                  const SizedBox(width: 9),
                  _statCard(
                    context,
                    title: l.pending,
                    count: enAttente,
                    icon: Icons.schedule,
                    color: const Color(0xFFE5A34B),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Text(
                l.medicationTracking,
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 12),

              if (prisesJour.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 30,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: colors.outlineVariant.withOpacity(0.5),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.event_available_outlined,
                          color: colors.onPrimaryContainer,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l.noDoseToday,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...prisesJour.map((prise) {
                  final traitement = traitements
                      .where((t) => t.id == prise.traitementId)
                      .firstOrNull;

                  return _doseCard(
                    context: context,
                    prise: prise,
                    traitement: traitement,
                    l: l,
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}