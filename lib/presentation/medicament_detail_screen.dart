import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/medicament.dart';
import '../domain/traitement.dart';
import '../domain/prise_planifiee.dart';
import '../data/database_helper.dart';
import '../services/stock_notification_service.dart';
import '../l10n/app_localizations.dart';
import 'traitement_providers.dart';
import 'medicament_providers.dart';

class MedicamentDetailScreen extends ConsumerStatefulWidget {
  final Medicament medicament;

  const MedicamentDetailScreen({
    super.key,
    required this.medicament,
  });

  @override
  ConsumerState<MedicamentDetailScreen> createState() =>
      _MedicamentDetailScreenState();
}

class _MedicamentDetailScreenState
    extends ConsumerState<MedicamentDetailScreen> {
  late Medicament _medicament;

  late Future<List<_HistoriqueMedicament>> _historiqueFuture;
  late Future<List<Map<String, dynamic>>> _mouvementsFuture;

  @override
  void initState() {
    super.initState();
    _medicament = widget.medicament;
    _historiqueFuture = _chargerHistorique();
    _mouvementsFuture = _chargerMouvementsStock();
  }

  Future<List<_HistoriqueMedicament>> _chargerHistorique() async {
    final traitements = await ref.read(traitementsProvider.future);
    final repository = ref.read(traitementRepositoryProvider);

    final traitementsMedicament = traitements
        .where((t) => t.medicamentId == _medicament.id)
        .toList();

    final historique = <_HistoriqueMedicament>[];

    for (final traitement in traitementsMedicament) {
      final prises = await repository.getPrises(traitement.id!);

      for (final prise in prises) {
        historique.add(
          _HistoriqueMedicament(
            traitement: traitement,
            prise: prise,
          ),
        );
      }
    }

    historique.sort(
      (a, b) => b.prise.dateHeure.compareTo(a.prise.dateHeure),
    );

    return historique;
  }

  Future<List<Map<String, dynamic>>> _chargerMouvementsStock() async {
    final db = await DatabaseHelper.instance.database;

    return db.query(
      'stock_mouvement',
      where: 'medicament_id = ?',
      whereArgs: [_medicament.id],
      orderBy: 'date_heure DESC',
    );
  }

  Future<void> _actualiserMedicament() async {
    final medicamentActualise = await ref
        .read(medicamentRepositoryProvider)
        .getById(_medicament.id!);

    if (!mounted || medicamentActualise == null) return;

    setState(() {
      _medicament = medicamentActualise;
    });
  }

  Future<void> _actualiserMouvements() async {
    if (!mounted) return;

    setState(() {
      _mouvementsFuture = _chargerMouvementsStock();
    });
  }

  Future<void> _ajouterStock() async {
    final l = AppLocalizations.of(context)!;

    final valeur = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return _AjouterStockDialog(
          unite: _medicament.unite,
        );
      },
    );

    if (!mounted || valeur == null) return;

    final quantite = double.tryParse(
      valeur.replaceAll(',', '.'),
    );

    if (quantite == null || !quantite.isFinite || quantite <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.invalidQuantity),
        ),
      );
      return;
    }

    try {
      await ref.read(medicamentRepositoryProvider).ajouterStock(
            _medicament.id!,
            quantite,
          );

      if (!mounted) return;

      ref.invalidate(medicamentsProvider);

      await _actualiserMedicament();
      await _actualiserMouvements();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.stockAddedSuccessfully),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.error),
        ),
      );
    }
  }

  Future<void> _testerAlerteStock() async {
    final l = AppLocalizations.of(context)!;

    try {
      final resultat =
          await StockNotificationService.showTestNotification(
        _medicament.nom,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultat
                ? l.testNotificationSent
                : l.notificationsDisabled,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.error),
        ),
      );
    }
  }

  Future<void> _modifier() async {
    await context.push('/edition', extra: _medicament);

    if (!mounted) return;

    await _actualiserMedicament();

    if (!mounted) return;

    setState(() {
      _historiqueFuture = _chargerHistorique();
      _mouvementsFuture = _chargerMouvementsStock();
    });
  }

  String _statutLabel(String statut, AppLocalizations l) {
    switch (statut) {
      case 'prise':
        return l.performed;
      case 'oubliee':
        return l.missed;
      case 'planifiee':
        return l.pending;
      default:
        return statut;
    }
  }

  Color _statutColor(String statut) {
    switch (statut) {
      case 'prise':
        return Colors.green;
      case 'oubliee':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _date(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _heure(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  String _mouvementLabel(String type, AppLocalizations l) {
    switch (type) {
      case 'ajout':
        return l.stockAddition;
      case 'retrait':
        return l.stockRemoval;
      default:
        return type;
    }
  }

  IconData _mouvementIcon(String type) {
    return type == 'ajout'
        ? Icons.add_circle
        : Icons.remove_circle;
  }

  Color _mouvementColor(String type) {
    return type == 'ajout' ? Colors.green : Colors.red;
  }

  String _dateMouvement(String valeur, AppLocalizations l) {
    final date = DateTime.tryParse(valeur);

    if (date == null) return valeur;

    return '${_date(date)} ${l.atTime} ${_heure(date)}';
  }

  String _traduireUnite(String unite, AppLocalizations l) {
    switch (unite) {
      case 'comprimé':
        return l.unitTablet;
      case 'gélule':
        return l.unitCapsule;
      case 'ml':
        return l.unitMl;
      case 'goutte':
        return l.unitDrop;
      case 'sachet':
        return l.unitSachet;
      case 'dose':
        return l.unitDose;
      case 'unité':
        return l.unitUnit;
      default:
        return unite;
    }
  }

  bool get _stockFaible =>
      _medicament.stockActuel <= _medicament.seuilAlerte;

  bool get _perime {
    final date = _medicament.datePeremption;
    if (date == null) return false;

    final now = DateTime.now();

    return date.isBefore(
      DateTime(now.year, now.month, now.day),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = _medicament;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final unite = _traduireUnite(m.unite, l);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.medicationDetails),
        actions: [
          IconButton(
            tooltip: l.edit,
            icon: const Icon(Icons.edit),
            onPressed: _modifier,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 55,
              backgroundColor: colors.surfaceContainerHighest,
              backgroundImage: m.imagePath != null &&
                      File(m.imagePath!).existsSync()
                  ? FileImage(File(m.imagePath!))
                  : null,
              child: m.imagePath == null ||
                      !File(m.imagePath!).existsSync()
                  ? Icon(
                      Icons.medication,
                      size: 45,
                      color: colors.primary,
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              m.nom,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          if (m.forme.isNotEmpty || m.dosage.isNotEmpty)
            Center(
              child: Text(
                '${m.forme} ${m.dosage}'.trim(),
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
          const SizedBox(height: 24),

          _sectionTitre(context, l.medicationInformation),
          _ligne(context, l.name, m.nom),
          _ligne(context, l.form, m.forme),
          _ligne(context, l.dosage, m.dosage),

          const Divider(height: 28),

          _sectionTitre(context, l.stockManagement),
          _ligne(context, l.currentStock, '${m.stockActuel} $unite'),
          _ligne(context, l.alertThreshold, '${m.seuilAlerte} $unite'),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              m.stockActuel <= 0
                  ? Icons.error
                  : _stockFaible
                      ? Icons.warning
                      : Icons.check_circle,
              color: m.stockActuel <= 0
                  ? Colors.red
                  : _stockFaible
                      ? Colors.orange
                      : Colors.green,
            ),
            title: Text(
              m.stockActuel <= 0
                  ? l.stockEmpty
                  : _stockFaible
                      ? l.stockLow
                      : l.stockAvailable,
              style: TextStyle(color: colors.onSurface),
            ),
          ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _ajouterStock,
              icon: const Icon(Icons.add),
              label: Text(l.addStock),
            ),
          ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _testerAlerteStock,
              icon: const Icon(Icons.notifications_active),
              label: Text(l.testStockAlert),
            ),
          ),

          const Divider(height: 28),

          _sectionTitre(context, l.stockMovementHistory),

          FutureBuilder<List<Map<String, dynamic>>>(
            future: _mouvementsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Text(
                  l.error,
                  style: TextStyle(color: colors.error),
                );
              }

              final mouvements = snapshot.data ?? [];

              if (mouvements.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    l.noStockMovement,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                );
              }

              return Column(
                children: mouvements.map((mouvement) {
                  final type = mouvement['type'] as String;
                  final quantite =
                      (mouvement['quantite'] as num).toDouble();
                  final description =
                      mouvement['description'] as String?;

                  return Card(
                    color: colors.surfaceContainerLow,
                    child: ListTile(
                      leading: Icon(
                        _mouvementIcon(type),
                        color: _mouvementColor(type),
                        size: 30,
                      ),
                      title: Text(
                        _mouvementLabel(type, l),
                        style: TextStyle(color: colors.onSurface),
                      ),
                      subtitle: Text(
                        '${_dateMouvement(mouvement['date_heure'] as String, l)}'
                        '${description == null || description.isEmpty ? '' : '\n$description'}',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      trailing: Text(
                        '${type == 'ajout' ? '+' : '-'}'
                        '$quantite $unite',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _mouvementColor(type),
                        ),
                      ),
                      isThreeLine:
                          description != null && description.isNotEmpty,
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const Divider(height: 28),

          _sectionTitre(context, l.expiryDate),
          _ligne(
            context,
            l.date,
            m.datePeremption == null
                ? l.notSpecified
                : _date(m.datePeremption!),
          ),

          if (_perime)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.error, color: Colors.red),
              title: Text(
                l.medicationExpired,
                style: TextStyle(color: colors.error),
              ),
            ),

          if (m.notes.isNotEmpty) ...[
            const Divider(height: 28),
            _sectionTitre(context, l.notes),
            Text(
              m.notes,
              style: TextStyle(color: colors.onSurface),
            ),
          ],

          const Divider(height: 28),

          _sectionTitre(context, l.usageHistory),

          FutureBuilder<List<_HistoriqueMedicament>>(
            future: _historiqueFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Text(
                  l.error,
                  style: TextStyle(color: colors.error),
                );
              }

              final historique = snapshot.data ?? [];

              if (historique.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    l.noUsageHistory,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                );
              }

              return Column(
                children: historique.map((item) {
                  final prise = item.prise;
                  final traitement = item.traitement;

                  return Card(
                    color: colors.surfaceContainerLow,
                    child: ListTile(
                      leading: Icon(
                        Icons.medication,
                        color: _statutColor(prise.statut),
                      ),
                      title: Text(
                        '${_date(prise.dateHeure)} '
                        '${l.atTime} ${_heure(prise.dateHeure)}',
                        style: TextStyle(color: colors.onSurface),
                      ),
                      subtitle: Text(
                        '${l.doseLabel} : ${traitement.dose}\n'
                        '${l.statusLabel} : ${_statutLabel(prise.statut, l)}',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      isThreeLine: true,
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionTitre(BuildContext context, String titre) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        titre,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.primary,
            ),
      ),
    );
  }

  Widget _ligne(BuildContext context, String titre, String valeur) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              titre,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valeur,
              textAlign: TextAlign.end,
              style: TextStyle(color: colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _AjouterStockDialog extends StatefulWidget {
  final String unite;

  const _AjouterStockDialog({
    required this.unite,
  });

  @override
  State<_AjouterStockDialog> createState() =>
      _AjouterStockDialogState();
}

class _AjouterStockDialogState extends State<_AjouterStockDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _traduireUnite(String unite, AppLocalizations l) {
    switch (unite) {
      case 'comprimé':
        return l.unitTablet;
      case 'gélule':
        return l.unitCapsule;
      case 'ml':
        return l.unitMl;
      case 'goutte':
        return l.unitDrop;
      case 'sachet':
        return l.unitSachet;
      case 'dose':
        return l.unitDose;
      case 'unité':
        return l.unitUnit;
      default:
        return unite;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: colors.surface,
      title: Text(l.addStock),
      content: TextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
        ),
        decoration: InputDecoration(
          labelText: l.quantityToAdd,
          suffixText: _traduireUnite(widget.unite, l),
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(l.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop(_controller.text.trim());
          },
          child: Text(l.add),
        ),
      ],
    );
  }
}

class _HistoriqueMedicament {
  final Traitement traitement;
  final PrisePlanifiee prise;

  const _HistoriqueMedicament({
    required this.traitement,
    required this.prise,
  });
}