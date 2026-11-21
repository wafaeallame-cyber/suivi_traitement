import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database_helper.dart';

class ExportService {
  static String _tr(
    String lang,
    String ar,
    String fr,
    String en,
  ) {
    if (lang == 'ar') return ar;
    if (lang == 'en') return en;
    return fr;
  }

  static Future<void> exporterPDF({
    DateTime? dateDebut,
    DateTime? dateFin,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('language') ?? 'fr';

    final db = await DatabaseHelper.instance.database;

    final medicaments = await db.query(
      'medicament',
      orderBy: 'nom ASC',
    );

    final traitements = await db.rawQuery('''
      SELECT
        t.*,
        m.nom AS medicament_nom
      FROM traitement t
      LEFT JOIN medicament m
        ON m.id = t.medicament_id
      ORDER BY t.date_debut DESC
    ''');

    final toutesLesPrises = await db.rawQuery('''
      SELECT
        p.*,
        t.id AS traitement_reference,
        m.nom AS medicament_nom
      FROM prise_planifiee p
      LEFT JOIN traitement t
        ON t.id = p.traitement_id
      LEFT JOIN medicament m
        ON m.id = t.medicament_id
      ORDER BY p.date_heure DESC
    ''');

    final mouvements = await db.rawQuery('''
      SELECT
        s.*,
        m.nom AS medicament_nom
      FROM stock_mouvement s
      LEFT JOIN medicament m
        ON m.id = s.medicament_id
      ORDER BY s.date_heure DESC
    ''');

    final profil = await db.query(
      'profil',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    // Charger les polices.
    final regularFontData = await rootBundle.load(
      'assets/fonts/Roboto-Regular.ttf',
    );

    final boldFontData = await rootBundle.load(
      'assets/fonts/Roboto-Bold.ttf',
    );

    final arabicFontData = await rootBundle.load(
      'assets/fonts/NotoNaskhArabic.ttf',
    );

    final regularFont = pw.Font.ttf(regularFontData);
    final boldFont = pw.Font.ttf(boldFontData);
    final arabicFont = pw.Font.ttf(arabicFontData);

    final baseFont = lang == 'ar' ? arabicFont : regularFont;
    final titleFont = lang == 'ar' ? arabicFont : boldFont;

    // Filtrer les prises selon la période.
    final debut = dateDebut == null
        ? null
        : DateTime(dateDebut.year, dateDebut.month, dateDebut.day);

    final fin = dateFin == null
        ? null
        : DateTime(dateFin.year, dateFin.month, dateFin.day);

    final prises = toutesLesPrises.where((p) {
      if (debut == null && fin == null) return true;

      final datePrise = DateTime.tryParse('${p['date_heure'] ?? ''}');
      if (datePrise == null) return false;

      final jour = DateTime(
        datePrise.year,
        datePrise.month,
        datePrise.day,
      );

      if (debut != null && jour.isBefore(debut)) return false;
      if (fin != null && jour.isAfter(fin)) return false;

      return true;
    }).toList();

    final pdf = pw.Document();

    final effectuees =
        prises.where((p) => p['statut'] == 'prise').length;

    final oubliees =
        prises.where((p) => p['statut'] == 'oubliee').length;

    final enAttente =
        prises.where((p) => p['statut'] == 'planifiee').length;

    final totalPrises = effectuees + oubliees;

    final tauxObservance = totalPrises == 0
        ? 0.0
        : (effectuees / totalPrises) * 100;

    final totalStock = medicaments.fold<double>(
      0,
      (total, m) =>
          total + ((m['stock_actuel'] as num?)?.toDouble() ?? 0),
    );

    final periodeTexte = debut != null && fin != null
        ? '${_dateTexte(debut)} - ${_dateTexte(fin)}'
        : _tr(
            lang,
            'جميع التواريخ',
            'Toutes les dates',
            'All dates',
          );

    // Graphiques : toutes les prises, indépendamment de la période.
    final maintenant = DateTime.now();

    final graphiqueJournalier = _donneesGraphique(
      toutesLesPrises,
      'Jour',
      maintenant,
      lang,
    );

    final graphiqueHebdomadaire = _donneesGraphique(
      toutesLesPrises,
      'Semaine',
      maintenant,
      lang,
    );

    final graphiqueMensuel = _donneesGraphique(
      toutesLesPrises,
      'Mois',
      maintenant,
      lang,
    );

    final direction = lang == 'ar'
        ? pw.TextDirection.rtl
        : pw.TextDirection.ltr;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(
          base: baseFont,
          bold: titleFont,
        ),
        build: (context) => [
          pw.Directionality(
            textDirection: direction,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                // En-tête
                pw.Center(
                  child: pw.Text(
                    _tr(
                      lang,
                      'متابعة العلاج',
                      'SUIVI TRAITEMENT',
                      'TREATMENT TRACKER',
                    ),
                    style: pw.TextStyle(
                      fontSize: 23,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#397D70'),
                    ),
                  ),
                ),
                pw.SizedBox(height: 5),

                pw.Center(
                  child: pw.Text(
                    _tr(
                      lang,
                      'تقرير شامل للبيانات',
                      'Rapport complet des données',
                      'Complete Data Report',
                    ),
                    style: const pw.TextStyle(fontSize: 14),
                  ),
                ),

                pw.SizedBox(height: 8),

                pw.Center(
                  child: pw.Text(
                    '${_tr(lang, 'تاريخ الإنشاء', 'Date de génération', 'Generation date')} : '
                    '${DateTime.now().toString().substring(0, 16)}',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),

                pw.Center(
                  child: pw.Text(
                    '${_tr(lang, 'فترة الإحصائيات والجرعات', 'Période des statistiques et des prises', 'Statistics and doses period')} : $periodeTexte',
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),

                pw.Divider(),
                pw.SizedBox(height: 12),

                // 1. Profil
                pw.Text(
                  _tr(lang, '1. الملف الشخصي', '1. PROFIL', '1. PROFILE'),
                  style: _titreStyle(),
                ),

                if (profil.isNotEmpty) ...[
                  pw.Text(
                    '${_tr(lang, 'الاسم', 'Nom', 'Name')} : '
                    '${profil.first['prenom'] ?? ''} ${profil.first['nom'] ?? ''}',
                  ),
                  pw.Text(
                    '${_tr(lang, 'البريد الإلكتروني', 'Email', 'Email')} : ${profil.first['email'] ?? ''}',
                  ),
                  pw.Text(
                    '${_tr(lang, 'الهاتف', 'Téléphone', 'Phone')} : ${profil.first['telephone'] ?? ''}',
                  ),
                  pw.Text(
                    '${_tr(lang, 'الجنس', 'Sexe', 'Gender')} : ${profil.first['sexe'] ?? ''}',
                  ),
                  pw.Text(
                    '${_tr(lang, 'تاريخ الميلاد', 'Date de naissance', 'Date of birth')} : ${profil.first['date_naissance'] ?? ''}',
                  ),
                ] else
                  pw.Text(
                    _tr(
                      lang,
                      'لا يوجد ملف شخصي مسجل',
                      'Aucun profil enregistré',
                      'No profile registered',
                    ),
                  ),

                pw.SizedBox(height: 18),

                // 2. Statistiques
                pw.Text(
                  _tr(lang, '2. الإحصائيات', '2. STATISTIQUES', '2. STATISTICS'),
                  style: _titreStyle(),
                ),

                _statistique(
                  _tr(lang, 'إجمالي الأدوية', 'Total médicaments', 'Total medications'),
                  medicaments.length,
                ),
                _statistique(
                  _tr(lang, 'إجمالي العلاجات', 'Total traitements', 'Total treatments'),
                  traitements.length,
                ),
                _statistique(
                  _tr(lang, 'الجرعات المنجزة', 'Prises effectuées', 'Doses completed'),
                  effectuees,
                ),
                _statistique(
                  _tr(lang, 'الجرعات المنسية', 'Prises oubliées', 'Missed doses'),
                  oubliees,
                ),
                _statistique(
                  _tr(lang, 'الجرعات المعلقة', 'Prises en attente', 'Pending doses'),
                  enAttente,
                ),
                _statistique(
                  _tr(lang, 'إجمالي كمية المخزون', 'Quantité totale en stock', 'Total stock quantity'),
                  totalStock,
                ),
                _statistique(
                  _tr(lang, 'معدل الالتزام', 'Taux d’observance', 'Adherence rate'),
                  '${tauxObservance.toStringAsFixed(1)} %',
                ),

                pw.SizedBox(height: 18),

                // 3. Graphiques
                pw.Text(
                  _tr(
                    lang,
                    '3. رسوم بيانية للالتزام',
                    '3. GRAPHIQUES D’OBSERVANCE',
                    '3. ADHERENCE CHARTS',
                  ),
                  style: _titreStyle(),
                ),

                pw.SizedBox(height: 10),

                _graphiqueEvolution(
                  _tr(
                    lang,
                    'الالتزام اليومي - آخر 7 أيام',
                    'Observance journalière - 7 derniers jours',
                    'Daily adherence - Last 7 days',
                  ),
                  graphiqueJournalier,
                  lang,
                ),

                pw.SizedBox(height: 12),

                _graphiqueEvolution(
                  _tr(
                    lang,
                    'الالتزام الأسبوعي - آخر 4 أسابيع',
                    'Observance hebdomadaire - 4 dernières semaines',
                    'Weekly adherence - Last 4 weeks',
                  ),
                  graphiqueHebdomadaire,
                  lang,
                ),

                pw.SizedBox(height: 12),

                _graphiqueEvolution(
                  _tr(
                    lang,
                    'الالتزام الشهري - آخر 6 أشهر',
                    'Observance mensuelle - 6 derniers mois',
                    'Monthly adherence - Last 6 months',
                  ),
                  graphiqueMensuel,
                  lang,
                ),

                pw.SizedBox(height: 16),

                _graphiquePrises(
                  effectuees: effectuees,
                  oubliees: oubliees,
                  enAttente: enAttente,
                  lang: lang,
                ),

                pw.SizedBox(height: 12),

                _graphiqueTaux(tauxObservance, lang),

                pw.SizedBox(height: 18),

                // 4. Médicaments
                pw.Text(
                  _tr(lang, '4. الأدوية', '4. MÉDICAMENTS', '4. MEDICATIONS'),
                  style: _titreStyle(),
                ),

                if (medicaments.isEmpty)
                  pw.Text(
                    _tr(lang, 'لا توجد أدوية', 'Aucun médicament', 'No medications'),
                  )
                else
                  _tableau(
                    headers: [
                      _tr(lang, 'الاسم', 'Nom', 'Name'),
                      _tr(lang, 'الشكل', 'Forme', 'Form'),
                      _tr(lang, 'الجرعة', 'Dosage', 'Dosage'),
                      _tr(lang, 'المخزون', 'Stock', 'Stock'),
                      _tr(lang, 'الوحدة', 'Unité', 'Unit'),
                      _tr(lang, 'تاريخ الصلاحية', 'Péremption', 'Expiry date'),
                    ],
                    data: medicaments.map((m) {
                      return [
                        '${m['nom'] ?? ''}',
                        '${m['forme'] ?? ''}',
                        '${m['dosage'] ?? ''}',
                        '${m['stock_actuel'] ?? 0}',
                        '${m['unite'] ?? ''}',
                        '${m['date_peremption'] ?? ''}',
                      ];
                    }).toList(),
                  ),

                pw.SizedBox(height: 18),

                // 5. Traitements
                pw.Text(
                  _tr(lang, '5. العلاجات', '5. TRAITEMENTS', '5. TREATMENTS'),
                  style: _titreStyle(),
                ),

                if (traitements.isEmpty)
                  pw.Text(
                    _tr(lang, 'لا توجد علاجات', 'Aucun traitement', 'No treatments'),
                  )
                else
                  _tableau(
                    headers: [
                      _tr(lang, 'الدواء', 'Médicament', 'Medication'),
                      _tr(lang, 'الجرعة', 'Dose', 'Dose'),
                      _tr(lang, 'الكمية', 'Quantité', 'Quantity'),
                      _tr(lang, 'المواعيد', 'Horaires', 'Schedule'),
                      _tr(lang, 'البداية', 'Début', 'Start'),
                      _tr(lang, 'المدة', 'Durée', 'Duration'),
                      _tr(lang, 'نشط', 'Actif', 'Active'),
                    ],
                    data: traitements.map((t) {
                      return [
                        '${t['medicament_nom'] ?? 'Inconnu'}',
                        '${t['dose'] ?? ''}',
                        '${t['quantite_par_prise'] ?? 1}',
                        '${t['horaires'] ?? ''}',
                        '${t['date_debut'] ?? ''}',
                        '${t['duree_jours'] ?? ''} ${_tr(lang, 'يوم', 'j', 'days')}',
                        t['actif'] == 1
                            ? _tr(lang, 'نعم', 'Oui', 'Yes')
                            : _tr(lang, 'لا', 'Non', 'No'),
                      ];
                    }).toList(),
                  ),

                pw.SizedBox(height: 18),

                // 6. Historique des prises
                pw.Text(
                  _tr(
                    lang,
                    '6. سجل الجرعات',
                    '6. HISTORIQUE DES PRISES',
                    '6. DOSE HISTORY',
                  ),
                  style: _titreStyle(),
                ),

                if (prises.isEmpty)
                  pw.Text(
                    _tr(
                      lang,
                      'لا توجد جرعات خلال هذه الفترة',
                      'Aucune prise pour cette période',
                      'No doses during this period',
                    ),
                  )
                else
                  _tableau(
                    headers: [
                      _tr(lang, 'الدواء', 'Médicament', 'Medication'),
                      _tr(lang, 'معرف العلاج', 'Traitement ID', 'Treatment ID'),
                      _tr(lang, 'التاريخ والوقت', 'Date et heure', 'Date and time'),
                      _tr(lang, 'الحالة', 'Statut', 'Status'),
                    ],
                    data: prises.map((p) {
                      return [
                        '${p['medicament_nom'] ?? 'Inconnu'}',
                        '${p['traitement_id'] ?? ''}',
                        '${p['date_heure'] ?? ''}',
                        _statutTraduit('${p['statut'] ?? ''}', lang),
                      ];
                    }).toList(),
                  ),

                pw.SizedBox(height: 18),

                // 7. Mouvements du stock
                pw.Text(
                  _tr(
                    lang,
                    '7. حركات المخزون',
                    '7. MOUVEMENTS DU STOCK',
                    '7. STOCK MOVEMENTS',
                  ),
                  style: _titreStyle(),
                ),

                if (mouvements.isEmpty)
                  pw.Text(
                    _tr(
                      lang,
                      'لا توجد حركات مسجلة',
                      'Aucun mouvement enregistré',
                      'No movements recorded',
                    ),
                  )
                else
                  _tableau(
                    headers: [
                      _tr(lang, 'الدواء', 'Médicament', 'Medication'),
                      _tr(lang, 'النوع', 'Type', 'Type'),
                      _tr(lang, 'الكمية', 'Quantité', 'Quantity'),
                      _tr(lang, 'التاريخ', 'Date', 'Date'),
                      _tr(lang, 'الوصف', 'Description', 'Description'),
                    ],
                    data: mouvements.map((m) {
                      return [
                        '${m['medicament_nom'] ?? 'Inconnu'}',
                        '${m['type'] ?? ''}',
                        '${m['quantite'] ?? ''}',
                        '${m['date_heure'] ?? ''}',
                        '${m['description'] ?? ''}',
                      ];
                    }).toList(),
                  ),

                pw.SizedBox(height: 25),
                pw.Divider(),

                pw.Center(
                  child: pw.Text(
                    _tr(
                      lang,
                      'وثيقة تم إنشاؤها بواسطة تطبيق متابعة العلاج',
                      'Document généré par Suivi Traitement',
                      'Document generated by Treatment Tracker',
                    ),
                    style: const pw.TextStyle(
                      fontSize: 9,
                      color: PdfColors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final directory = await getApplicationDocumentsDirectory();

    final file = File(
      '${directory.path}/suivi_traitement_rapport.pdf',
    );

    await file.writeAsBytes(
      await pdf.save(),
      flush: true,
    );

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: _tr(
          lang,
          'تقرير متابعة العلاج',
          'Rapport Suivi Traitement',
          'Treatment Tracker Report',
        ),
      ),
    );
  }

  static String _statutTraduit(String statut, String lang) {
    switch (statut) {
      case 'prise':
        return _tr(lang, 'منجزة', 'Effectuée', 'Completed');
      case 'oubliee':
        return _tr(lang, 'منسية', 'Oubliée', 'Missed');
      case 'planifiee':
        return _tr(lang, 'قيد الانتظار', 'En attente', 'Pending');
      case 'reportee':
        return _tr(lang, 'مؤجلة', 'Reportée', 'Postponed');
      default:
        return statut;
    }
  }

  // Calcul des données des graphiques.
  static List<Map<String, dynamic>> _donneesGraphique(
    List<Map<String, Object?>> prises,
    String periode,
    DateTime maintenant,
    String lang,
  ) {
    final jourActuel = DateTime(
      maintenant.year,
      maintenant.month,
      maintenant.day,
    );

    final nombre = periode == 'Jour'
        ? 7
        : periode == 'Semaine'
            ? 4
            : 6;

    final donnees = List.generate(nombre, (index) {
      String label;

      if (periode == 'Jour') {
        final date = jourActuel.subtract(
          Duration(days: 6 - index),
        );
        label = _dateTexte(date);
      } else if (periode == 'Semaine') {
        final semaineActuelle = _debutSemaine(jourActuel);
        final debut = semaineActuelle.subtract(
          Duration(days: (3 - index) * 7),
        );
        label = '${_tr(lang, 'أسبوع', 'Sem.', 'Week')} ${_dateTexte(debut)}';
      } else {
        final difference = 5 - index;
        final moisDate = DateTime(
          maintenant.year,
          maintenant.month - difference,
          1,
        );
        label = '${_nomMois(moisDate.month, lang)} ${moisDate.year}';
      }

      return <String, dynamic>{
        'label': label,
        'effectuees': 0,
        'oubliees': 0,
      };
    });

    final semaineActuelle = _debutSemaine(jourActuel);

    for (final prise in prises) {
      final statut = prise['statut'];

      if (statut != 'prise' && statut != 'oubliee') {
        continue;
      }

      final date = DateTime.tryParse(
        '${prise['date_heure'] ?? ''}',
      );

      if (date == null) continue;

      final jourPrise = DateTime(
        date.year,
        date.month,
        date.day,
      );

      int index = -1;

      if (periode == 'Jour') {
        final difference =
            jourActuel.difference(jourPrise).inDays;

        if (difference >= 0 && difference < 7) {
          index = 6 - difference;
        }
      } else if (periode == 'Semaine') {
        final semainePrise = _debutSemaine(jourPrise);

        final difference =
            semaineActuelle.difference(semainePrise).inDays ~/ 7;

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

      if (index < 0 || index >= nombre) continue;

      final cle = statut == 'prise'
          ? 'effectuees'
          : 'oubliees';

      donnees[index][cle] =
          (donnees[index][cle] as int) + 1;
    }

    return donnees;
  }

  static DateTime _debutSemaine(DateTime date) {
    final jour = DateTime(date.year, date.month, date.day);

    return jour.subtract(
      Duration(days: jour.weekday - 1),
    );
  }

  static String _nomMois(int mois, String lang) {
    const nomsFr = [
      'Janvier',
      'Février',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Décembre',
    ];

    const nomsEn = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    const nomsAr = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليوز',
      'غشت',
      'شتنبر',
      'أكتوبر',
      'نونبر',
      'دجنبر',
    ];

    if (lang == 'ar') return nomsAr[mois - 1];
    if (lang == 'en') return nomsEn[mois - 1];
    return nomsFr[mois - 1];
  }

  static String _dateTexte(DateTime date) {
    final jour = date.day.toString().padLeft(2, '0');
    final mois = date.month.toString().padLeft(2, '0');
    return '$jour/$mois/${date.year}';
  }

  // Graphique comparatif d'observance.
  static pw.Widget _graphiqueEvolution(
    String titre,
    List<Map<String, dynamic>> donnees,
    String lang,
  ) {
    final maximum = donnees.fold<int>(
      1,
      (max, element) {
        final effectuees = element['effectuees'] as int;
        final oubliees = element['oubliees'] as int;

        final valeur = effectuees > oubliees
            ? effectuees
            : oubliees;

        return valeur > max ? valeur : max;
      },
    );

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            titre,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
          ),
          pw.SizedBox(height: 10),

          pw.Row(
            children: [
              pw.Container(
                width: 9,
                height: 9,
                color: PdfColor.fromHex('#397D70'),
              ),
              pw.SizedBox(width: 4),
              pw.Text(
                _tr(lang, 'منجزة', 'Effectuées', 'Completed'),
                style: const pw.TextStyle(fontSize: 8),
              ),
              pw.SizedBox(width: 15),
              pw.Container(
                width: 9,
                height: 9,
                color: PdfColor.fromHex('#D65A5A'),
              ),
              pw.SizedBox(width: 4),
              pw.Text(
                _tr(lang, 'منسية', 'Oubliées', 'Missed'),
                style: const pw.TextStyle(fontSize: 8),
              ),
            ],
          ),

          pw.SizedBox(height: 10),

          ...donnees.map((element) {
            return _ligneGraphiqueEvolution(
              '${element['label']}',
              element['effectuees'] as int,
              element['oubliees'] as int,
              maximum,
              lang,
            );
          }),
        ],
      ),
    );
  }

  static pw.Widget _ligneGraphiqueEvolution(
    String label,
    int effectuees,
    int oubliees,
    int maximum,
    String lang,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 7),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.SizedBox(
            width: 85,
            child: pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 7),
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _barreEvolution(
                _tr(lang, 'منجزة', 'Effectuées', 'Completed'),
                effectuees,
                maximum,
                PdfColor.fromHex('#397D70'),
              ),
              pw.SizedBox(height: 3),
              _barreEvolution(
                _tr(lang, 'منسية', 'Oubliées', 'Missed'),
                oubliees,
                maximum,
                PdfColor.fromHex('#D65A5A'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _barreEvolution(
    String label,
    int valeur,
    int maximum,
    PdfColor couleur,
  ) {
    const largeurBarre = 160.0;
    const hauteurBarre = 7.0;

    final largeurRemplie = valeur == 0
        ? 0.0
        : (largeurBarre * valeur / maximum)
            .clamp(1.0, largeurBarre)
            .toDouble();

    return pw.Row(
      children: [
        pw.SizedBox(
          width: 48,
          child: pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 7),
          ),
        ),
        pw.Container(
          width: largeurBarre,
          height: hauteurBarre,
          decoration: pw.BoxDecoration(
            color: PdfColors.grey200,
            borderRadius: pw.BorderRadius.circular(3),
          ),
          child: pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: pw.Container(
              width: largeurRemplie,
              height: hauteurBarre,
              decoration: pw.BoxDecoration(
                color: couleur,
                borderRadius: pw.BorderRadius.circular(3),
              ),
            ),
          ),
        ),
        pw.SizedBox(width: 5),
        pw.Text(
          '$valeur',
          style: const pw.TextStyle(fontSize: 7),
        ),
      ],
    );
  }

  // Graphique de répartition des prises.
  static pw.Widget _graphiquePrises({
    required int effectuees,
    required int oubliees,
    required int enAttente,
    required String lang,
  }) {
    final maximum = [
      effectuees,
      oubliees,
      enAttente,
      1,
    ].reduce((a, b) => a > b ? a : b);

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            _tr(lang, 'توزيع الجرعات', 'Répartition des prises', 'Dose distribution'),
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 11,
            ),
          ),
          pw.SizedBox(height: 12),
          _barreGraphique(
            _tr(lang, 'منجزة', 'Effectuées', 'Completed'),
            effectuees,
            maximum,
            PdfColor.fromHex('#397D70'),
          ),
          pw.SizedBox(height: 8),
          _barreGraphique(
            _tr(lang, 'منسية', 'Oubliées', 'Missed'),
            oubliees,
            maximum,
            PdfColor.fromHex('#D65A5A'),
          ),
          pw.SizedBox(height: 8),
          _barreGraphique(
            _tr(lang, 'قيد الانتظار', 'En attente', 'Pending'),
            enAttente,
            maximum,
            PdfColor.fromHex('#E5A640'),
          ),
        ],
      ),
    );
  }

  static pw.Widget _barreGraphique(
    String titre,
    int valeur,
    int maximum,
    PdfColor couleur,
  ) {
    const largeurBarre = 350.0;
    const hauteurBarre = 12.0;

    final largeurRemplie = valeur <= 0
        ? 0.0
        : (largeurBarre * valeur / maximum)
            .clamp(1.0, largeurBarre)
            .toDouble();

    return pw.Row(
      children: [
        pw.SizedBox(
          width: 75,
          child: pw.Text(
            titre,
            style: const pw.TextStyle(fontSize: 8),
          ),
        ),
        pw.Container(
          width: largeurBarre,
          height: hauteurBarre,
          decoration: pw.BoxDecoration(
            color: PdfColors.grey200,
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: pw.Container(
              width: largeurRemplie,
              height: hauteurBarre,
              decoration: pw.BoxDecoration(
                color: couleur,
                borderRadius: pw.BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        pw.SizedBox(width: 8),
        pw.Text(
          '$valeur',
          style: pw.TextStyle(
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Graphique du taux global.
  static pw.Widget _graphiqueTaux(double taux, String lang) {
    const largeurBarre = 350.0;
    const hauteurBarre = 16.0;

    final valeur = taux.clamp(0.0, 100.0).toDouble();

    final largeurRemplie = valeur <= 0
        ? 0.0
        : (largeurBarre * valeur / 100)
            .clamp(1.0, largeurBarre)
            .toDouble();

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            _tr(
              lang,
              'معدل الالتزام الإجمالي',
              'Taux global d’observance',
              'Overall adherence rate',
            ),
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 11,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            children: [
              pw.Container(
                width: largeurBarre,
                height: hauteurBarre,
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey200,
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Align(
                  alignment: pw.Alignment.centerLeft,
                  child: pw.Container(
                    width: largeurRemplie,
                    height: hauteurBarre,
                    decoration: pw.BoxDecoration(
                      color: PdfColor.fromHex('#397D70'),
                      borderRadius: pw.BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Text(
                '${valeur.toStringAsFixed(1)} %',
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#397D70'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _statistique(
    String titre,
    Object valeur,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Text('$titre : $valeur'),
    );
  }

  static pw.Widget _tableau({
    required List<String> headers,
    required List<List<String>> data,
  }) {
    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        fontSize: 8,
        color: PdfColors.white,
      ),
      headerDecoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#397D70'),
      ),
      cellStyle: const pw.TextStyle(fontSize: 7),
      cellAlignment: pw.Alignment.centerLeft,
      cellPadding: const pw.EdgeInsets.all(4),
    );
  }

  static pw.TextStyle _titreStyle() {
    return pw.TextStyle(
      fontSize: 13,
      fontWeight: pw.FontWeight.bold,
      color: PdfColor.fromHex('#397D70'),
    );
  }
}