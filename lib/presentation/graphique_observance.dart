import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../l10n/app_localizations.dart';
import 'traitement_providers.dart';
import '../domain/prise_planifiee.dart';

class GraphiqueObservance extends ConsumerStatefulWidget {
  const GraphiqueObservance({super.key});

  @override
  ConsumerState<GraphiqueObservance> createState() =>
      _GraphiqueObservanceState();
}

class _GraphiqueObservanceState
    extends ConsumerState<GraphiqueObservance> {
  String periode = 'Jour';

  List<String> _labels(AppLocalizations l) {
    if (periode == 'Jour') {
      return [
        l.day6,
        l.day5,
        l.day4,
        l.day3,
        l.day2,
        l.yesterday,
        l.todayShort,
      ];
    }

    if (periode == 'Semaine') {
      return [
        l.week3,
        l.week2,
        l.week1,
        l.thisWeek,
      ];
    }

    return [
      l.month5,
      l.month4,
      l.month3,
      l.month2,
      l.month1,
      l.thisMonth,
    ];
  }

  List<int> getNombrePrises(
    List<PrisePlanifiee> prises,
    String statut,
    int nombreLabels,
  ) {
    final maintenant = DateTime.now();
    final result = List<int>.filled(nombreLabels, 0);

    for (final prise in prises) {
      if (prise.statut != statut) continue;

      final date = prise.dateHeure;
      int index = -1;

      if (periode == 'Jour') {
        final difference = DateTime(
          maintenant.year,
          maintenant.month,
          maintenant.day,
        ).difference(
          DateTime(date.year, date.month, date.day),
        ).inDays;

        if (difference >= 0 && difference < 7) {
          index = 6 - difference;
        }
      } else if (periode == 'Semaine') {
        final debutSemaine = DateTime(
          maintenant.year,
          maintenant.month,
          maintenant.day,
        ).subtract(
          Duration(days: maintenant.weekday - 1),
        );

        final debutPrise = DateTime(
          date.year,
          date.month,
          date.day,
        ).subtract(
          Duration(days: date.weekday - 1),
        );

        final difference =
            debutSemaine.difference(debutPrise).inDays ~/ 7;

        if (difference >= 0 && difference < 4) {
          index = 3 - difference;
        }
      } else {
        final difference =
            (maintenant.year - date.year) * 12 +
            maintenant.month - date.month;

        if (difference >= 0 && difference < 6) {
          index = 5 - difference;
        }
      }

      if (index >= 0) {
        result[index]++;
      }
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final labels = _labels(l);
    final prisesAsync = ref.watch(toutesLesPrisesProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.adherenceCharts,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            DropdownButton<String>(
              value: periode,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                  value: 'Jour',
                  child: Text(l.dailySevenDays),
                ),
                DropdownMenuItem(
                  value: 'Semaine',
                  child: Text(l.weeklyFourWeeks),
                ),
                DropdownMenuItem(
                  value: 'Mois',
                  child: Text(l.monthlySixMonths),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    periode = value;
                  });
                }
              },
            ),

            const SizedBox(height: 20),

            prisesAsync.when(
              loading: () => const SizedBox(
                height: 220,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => Text(l.error),
              data: (prises) {
                final effectuees =
                    getNombrePrises(prises, 'prise', labels.length);

                final oubliees =
                    getNombrePrises(prises, 'oubliee', labels.length);

                final maximum = [
                  ...effectuees,
                  ...oubliees,
                ].fold<int>(
                  0,
                  (a, b) => a > b ? a : b,
                );

                final maxY = (maximum + 1).toDouble();

                return Column(
                  children: [
                    SizedBox(
                      height: 220,
                      child: BarChart(
                        BarChartData(
                          // Désactiver le toucher sur le graphique
                          barTouchData: BarTouchData(
                            enabled: false,
                          ),

                          maxY: maxY,

                          barGroups: List.generate(
                            labels.length,
                            (index) {
                              return BarChartGroupData(
                                x: index,
                                barsSpace: 5,
                                barRods: [
                                  BarChartRodData(
                                    toY: effectuees[index].toDouble(),
                                    color: Colors.green,
                                    width: 12,
                                    borderRadius:
                                        BorderRadius.circular(4),
                                  ),
                                  BarChartRodData(
                                    toY: oubliees[index].toDouble(),
                                    color: Colors.red,
                                    width: 12,
                                    borderRadius:
                                        BorderRadius.circular(4),
                                  ),
                                ],
                              );
                            },
                          ),

                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: false,
                              ),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: false,
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();

                                  if (index < 0 ||
                                      index >= labels.length) {
                                    return const SizedBox();
                                  }

                                  return SideTitleWidget(
                                    meta: meta,
                                    child: Text(
                                      labels[index],
                                      style: const TextStyle(
                                        fontSize: 10,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                          borderData: FlBorderData(
                            show: false,
                          ),

                          gridData: const FlGridData(
                            show: true,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 20,
                      children: [
                        _Legende(
                          couleur: Colors.green,
                          texte: l.performed,
                        ),
                        _Legende(
                          couleur: Colors.red,
                          texte: l.forgotten,
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Legende extends StatelessWidget {
  final Color couleur;
  final String texte;

  const _Legende({
    required this.couleur,
    required this.texte,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          color: couleur,
        ),
        const SizedBox(width: 6),
        Text(texte),
      ],
    );
  }
}