
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fl_chart/fl_chart.dart';

class AdminStatisticsScreen extends StatefulWidget {
  const AdminStatisticsScreen({super.key});

  @override
  State<AdminStatisticsScreen> createState() =>
      _AdminStatisticsScreenState();
}

class _AdminStatisticsScreenState extends State<AdminStatisticsScreen> {
  static const Color green = Color(0xFF397D70);
  static const Color background = Color(0xFFF4F7F6);

  bool loading = true;
  bool showGlobal = true;

  String? error;
  String? selectedUserId;

  List<Map<String, dynamic>> profiles = [];
  List<Map<String, dynamic>> meds = [];
  List<Map<String, dynamic>> treatmentRows = [];
  List<Map<String, dynamic>> priseRows = [];

  int get users => profiles.length;

  int get admins =>
      profiles.where((p) => p['role'] == 'admin').length;

  List<Map<String, dynamic>> get normalUsers =>
      profiles.where((p) => p['role'] != 'admin').toList();

  int get medicaments => meds.length;
  int get treatments => treatmentRows.length;

  int get activeTreatments =>
      treatmentRows.where((t) => t['actif'] == true).length;

  int get taken =>
      priseRows.where((p) => p['statut'] == 'prise').length;

  int get missed =>
      priseRows.where((p) => p['statut'] == 'oubliee').length;

  int get totalPrises => taken + missed;

  double get adherence =>
      totalPrises == 0 ? 0 : taken / totalPrises * 100;

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  double _stock(Map<String, dynamic> med) =>
      (med['stock_actuel'] as num?)?.toDouble() ?? 0;

  double? _threshold(Map<String, dynamic> med) =>
      (med['seuil_alerte'] as num?)?.toDouble();

  bool _isLowStock(Map<String, dynamic> med) {
    final threshold = _threshold(med);
    if (threshold == null) return false;
    return _stock(med) <= threshold;
  }

  bool _isExpired(Map<String, dynamic> med) {
    final expiry = DateTime.tryParse(
      med['date_peremption']?.toString() ?? '',
    );

    if (expiry == null) return false;

    return DateTime(expiry.year, expiry.month, expiry.day)
        .isBefore(today);
  }

  int get lowStock => meds.where(_isLowStock).length;
  int get expired => meds.where(_isExpired).length;

  List<Map<String, dynamic>> get selectedMeds =>
      meds.where((m) => m['user_id']?.toString() == selectedUserId).toList();

  List<Map<String, dynamic>> get selectedTreatments =>
      treatmentRows
          .where((t) => t['user_id']?.toString() == selectedUserId)
          .toList();

  List<Map<String, dynamic>> get selectedPrises =>
      priseRows
          .where((p) => p['user_id']?.toString() == selectedUserId)
          .toList();

  int get selectedLowStock =>
      selectedMeds.where(_isLowStock).length;

  int get selectedExpired =>
      selectedMeds.where(_isExpired).length;

  int get selectedActiveTreatments =>
      selectedTreatments.where((t) => t['actif'] == true).length;

  int get selectedTaken =>
      selectedPrises.where((p) => p['statut'] == 'prise').length;

  int get selectedMissed =>
      selectedPrises.where((p) => p['statut'] == 'oubliee').length;

  int get selectedTotalPrises => selectedTaken + selectedMissed;

  double get selectedAdherence => selectedTotalPrises == 0
      ? 0
      : selectedTaken / selectedTotalPrises * 100;

  Color _colorFor(double value, int total) {
    if (total == 0) return Colors.grey;
    if (value >= 80) return Colors.green;
    if (value >= 60) return Colors.orange;
    return Colors.red;
  }

  String _statusFor(double value, int total) {
    if (total == 0) return 'Aucune donnée';
    if (value >= 80) return 'Bonne observance';
    if (value >= 60) return 'À améliorer';
    return 'Faible observance';
  }

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  // Chargement des statistiques via Edge Function sécurisée.
  Future<void> _loadStatistics() async {
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    try {
      final client = Supabase.instance.client;

      final response = await client.functions.invoke(
        'get-admin-statistics',
        body: {},
      );

      if (response.status != 200 || response.data is! Map) {
        throw Exception(
          'Impossible de charger les statistiques.',
        );
      }

      final data = Map<String, dynamic>.from(response.data);

      if (data['success'] != true) {
        throw Exception(
          data['error']?.toString() ??
              'Erreur lors du chargement des statistiques.',
        );
      }

      final newProfiles =
          List<Map<String, dynamic>>.from(data['profiles'] ?? []);

      final newMeds =
          List<Map<String, dynamic>>.from(data['medicaments'] ?? []);

      final newTreatments =
          List<Map<String, dynamic>>.from(data['traitements'] ?? []);

      final newPrises =
          List<Map<String, dynamic>>.from(data['prises'] ?? []);

      if (!mounted) return;

      setState(() {
        profiles = newProfiles;
        meds = newMeds;
        treatmentRows = newTreatments;
        priseRows = newPrises;

        if (selectedUserId != null &&
            !newProfiles.any(
              (p) => p['id']?.toString() == selectedUserId,
            )) {
          selectedUserId = null;
        }

        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  String _userLabel(Map<String, dynamic> user) {
    final name = user['full_name']?.toString().trim();

    if (name != null && name.isNotEmpty) {
      return name;
    }

    return 'Utilisateur sans nom';
  }

  // Données du graphique des 7 derniers jours.
  List<Map<String, dynamic>> _weeklyData(
    List<Map<String, dynamic>> rows,
  ) {
    final result = <Map<String, dynamic>>[];

    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));

      int takenCount = 0;
      int missedCount = 0;

      for (final row in rows) {
        final dateValue = DateTime.tryParse(
          row['date_heure']?.toString() ?? '',
        );

        if (dateValue == null) continue;

        final sameDay = dateValue.year == date.year &&
            dateValue.month == date.month &&
            dateValue.day == date.day;

        if (!sameDay) continue;

        if (row['statut'] == 'prise') {
          takenCount++;
        } else if (row['statut'] == 'oubliee') {
          missedCount++;
        }
      }

      result.add({
        'date': date,
        'taken': takenCount,
        'missed': missedCount,
      });
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Statistiques'),
        backgroundColor: green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: loading ? null : _loadStatistics,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: green),
            )
          : error != null
              ? _errorView()
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<String>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment<String>(
                              value: 'global',
                              label: Text('Globale'),
                              icon: Icon(Icons.public),
                            ),
                            ButtonSegment<String>(
                              value: 'user',
                              label: Text('Vue par utilisateur'),
                              icon: Icon(Icons.person),
                            ),
                          ],
                          selected: {
                            showGlobal ? 'global' : 'user',
                          },
                          onSelectionChanged: (selection) {
                            setState(() {
                              showGlobal = selection.first == 'global';
                            });
                          },
                        ),
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _loadStatistics,
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: showGlobal
                              ? _globalContent()
                              : _userContent(),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  List<Widget> _globalContent() {
    return [
      _pageHeading(
        'Vue globale',
        'Statistiques de toute la plateforme',
      ),
      const SizedBox(height: 20),

      _sectionTitle('Utilisateurs'),
      _statsGrid([
        _StatData('Total comptes', users, Icons.people, Colors.blue),
        _StatData(
          'Administrateurs',
          admins,
          Icons.admin_panel_settings,
          Colors.deepPurple,
        ),
        _StatData(
          'Utilisateurs',
          normalUsers.length,
          Icons.person,
          green,
        ),
      ]),

      const SizedBox(height: 22),
      _sectionTitle('Médicaments'),
      _statsGrid([
        _StatData('Total médicaments', medicaments, Icons.medication, green),
        _StatData(
          'Stock faible',
          lowStock,
          Icons.warning_amber,
          Colors.orange,
        ),
        _StatData(
          'Médicaments périmés',
          expired,
          Icons.dangerous,
          Colors.red,
        ),
      ]),

      const SizedBox(height: 22),
      _sectionTitle('Traitements'),
      _statsGrid([
        _StatData(
          'Total traitements',
          treatments,
          Icons.medical_services,
          Colors.blue,
        ),
        _StatData(
          'Traitements actifs',
          activeTreatments,
          Icons.check_circle,
          green,
        ),
      ]),

      const SizedBox(height: 22),
      _sectionTitle('Observance globale'),
      _adherenceCard(
        value: adherence,
        total: totalPrises,
        takenCount: taken,
        missedCount: missed,
      ),

      const SizedBox(height: 22),
      _sectionTitle('Évolution des prises'),
      _weeklyChart(priseRows),

      const SizedBox(height: 20),
      _footer(),
    ];
  }

  List<Widget> _userContent() {
    return [
      _pageHeading(
        'Vue par utilisateur',
        'Consulter les statistiques individuellement',
      ),
      const SizedBox(height: 16),
      _userSelector(),

      if (selectedUserId == null) ...[
        const SizedBox(height: 35),
        const Center(
          child: Column(
            children: [
              Icon(Icons.person_search, size: 55, color: Colors.grey),
              SizedBox(height: 12),
              Text(
                'Veuillez choisir un utilisateur',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ] else ...[
        const SizedBox(height: 20),
        _sectionTitle('Médicaments'),
        _statsGrid([
          _StatData(
            'Total médicaments',
            selectedMeds.length,
            Icons.medication,
            green,
          ),
          _StatData(
            'Stock faible',
            selectedLowStock,
            Icons.warning_amber,
            Colors.orange,
          ),
          _StatData(
            'Médicaments périmés',
            selectedExpired,
            Icons.dangerous,
            Colors.red,
          ),
        ]),

        const SizedBox(height: 20),
        _sectionTitle('Traitements'),
        _statsGrid([
          _StatData(
            'Total traitements',
            selectedTreatments.length,
            Icons.medical_services,
            Colors.blue,
          ),
          _StatData(
            'Traitements actifs',
            selectedActiveTreatments,
            Icons.check_circle,
            green,
          ),
        ]),

        const SizedBox(height: 20),
        _sectionTitle('Observance de cet utilisateur'),
        _adherenceCard(
          value: selectedAdherence,
          total: selectedTotalPrises,
          takenCount: selectedTaken,
          missedCount: selectedMissed,
        ),

        const SizedBox(height: 22),
        _sectionTitle('Évolution des prises'),
        _weeklyChart(selectedPrises),
      ],

      const SizedBox(height: 20),
      _footer(),
    ];
  }

  Widget _weeklyChart(List<Map<String, dynamic>> rows) {
    final data = _weeklyData(rows);

    final maxValue = data.fold<int>(
      0,
      (max, item) {
        final total = (item['taken'] as int) +
            (item['missed'] as int);
        return total > max ? total : max;
      },
    );

    final maxY = maxValue == 0 ? 5.0 : (maxValue + 2).toDouble();

    return Card(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 18, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Prises effectuées et oubliées',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF243B4A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Évolution pendant les 7 derniers jours',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  minY: 0,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxY <= 5 ? 1 : (maxY / 5),
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.grey.shade200,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();

                          if (index < 0 || index >= data.length) {
                            return const SizedBox.shrink();
                          }

                          final date = data[index]['date'] as DateTime;

                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              '${date.day}/${date.month}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(data.length, (index) {
                    final item = data[index];

                    return BarChartGroupData(
                      x: index,
                      barsSpace: 4,
                      barRods: [
                        BarChartRodData(
                          toY: (item['taken'] as int).toDouble(),
                          color: Colors.green,
                          width: 9,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        BarChartRodData(
                          toY: (item['missed'] as int).toDouble(),
                          color: Colors.redAccent,
                          width: 9,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 20,
              children: [
                _legendItem('Prises effectuées', Colors.green),
                _legendItem('Prises oubliées', Colors.redAccent),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _userSelector() {
    return Card(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choisir un utilisateur',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: selectedUserId,
              isExpanded: true,
              decoration: InputDecoration(
                hintText: 'Sélectionner un utilisateur',
                prefixIcon: const Icon(Icons.person_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
              items: normalUsers.map((user) {
                final id = user['id'].toString();

                return DropdownMenuItem<String>(
                  value: id,
                  child: Text(
                    _userLabel(user),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedUserId = value;
                });
              },
            ),
            if (normalUsers.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'Aucun utilisateur trouvé.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _errorView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 42),
            const SizedBox(height: 12),
            const Text(
              'Impossible de charger les statistiques',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadStatistics,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF243B4A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF243B4A),
        ),
      ),
    );
  }

  Widget _statsGrid(List<_StatData> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 125,
      ),
      itemBuilder: (context, index) {
        final item = items[index];

        return Card(
          color: Colors.white,
          elevation: 1,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, color: item.color, size: 24),
                const SizedBox(height: 7),
                Text(
                  item.value.toString(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF243B4A),
                  ),
                ),
                const SizedBox(height: 3),
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _adherenceCard({
    required double value,
    required int total,
    required int takenCount,
    required int missedCount,
  }) {
    final color = _colorFor(value, total);
    final status = _statusFor(value, total);

    return Card(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(
              width: 155,
              height: 155,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 145,
                    height: 145,
                    child: CircularProgressIndicator(
                      value: value / 100,
                      strokeWidth: 13,
                      strokeCap: StrokeCap.round,
                      backgroundColor: Colors.grey.shade200,
                      color: color,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${value.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      const Text(
                        'Observance',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              status,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _smallCount(
                    'Prises effectuées',
                    takenCount,
                    Colors.green,
                  ),
                ),
                Container(
                  width: 1,
                  height: 45,
                  color: Colors.grey.shade200,
                ),
                Expanded(
                  child: _smallCount(
                    'Prises oubliées',
                    missedCount,
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _comparisonBar(takenCount, missedCount),
          ],
        ),
      ),
    );
  }

  Widget _comparisonBar(int takenCount, int missedCount) {
    final total = takenCount + missedCount;

    if (total == 0) {
      return const Text(
        'Aucune prise enregistrée.',
        style: TextStyle(color: Colors.grey, fontSize: 12),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Comparaison des prises',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 12,
            child: Row(
              children: [
                Expanded(
                  flex: takenCount,
                  child: Container(color: Colors.green),
                ),
                if (missedCount > 0)
                  Expanded(
                    flex: missedCount,
                    child: Container(color: Colors.red),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _smallCount(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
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
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _footer() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Text(
        'Les statistiques sont calculées à partir des données enregistrées dans Supabase.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.grey, fontSize: 12),
      ),
    );
  }
}

class _StatData {
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  const _StatData(
    this.label,
    this.value,
    this.icon,
    this.color,
  );
}
