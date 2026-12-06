import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/app_locale.dart';
import '../services/app_theme.dart';
import '../services/backup_service.dart';
import '../services/export_service.dart';
import 'notification_settings_screen.dart';

class ParametresScreen extends StatelessWidget {
  const ParametresScreen({super.key});

  static const Color vert = Color(0xFF397D70);

  String tr(String ar, String fr, String en, String lang) {
    switch (lang) {
      case 'ar':
        return ar;
      case 'en':
        return en;
      default:
        return fr;
    }
  }

  void choisirLangue(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final langue = appLocale.value.languageCode;

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr('اختاري اللغة', 'Choisir la langue',
                    'Choose language', langue),
                style: const TextStyle(
                    fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              ...[
                ('Français', 'fr'),
                ('العربية', 'ar'),
                ('English', 'en'),
              ].map((item) {
                return ListTile(
                  leading: const Icon(Icons.language, color: vert),
                  title: Text(item.$1),
                  trailing: appLocale.value.languageCode == item.$2
                      ? const Icon(Icons.check_circle, color: vert)
                      : null,
                  onTap: () async {
                    await changerLangue(item.$2);
                    if (sheetContext.mounted) {
                      Navigator.pop(sheetContext);
                    }
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void choisirTheme(BuildContext context, String lang) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return ValueListenableBuilder<ThemeMode>(
          valueListenable: appThemeMode,
          builder: (context, currentTheme, child) {
            final options = [
              ('light', Icons.light_mode_outlined,
                  tr('الوضع الفاتح', 'Mode clair', 'Light mode', lang)),
              ('dark', Icons.dark_mode_outlined,
                  tr('الوضع الداكن', 'Mode sombre', 'Dark mode', lang)),
              ('system', Icons.settings_brightness_outlined,
                  tr('حسب إعدادات الجهاز', 'Mode système', 'System mode', lang)),
            ];

            String currentValue;
            switch (currentTheme) {
              case ThemeMode.light:
                currentValue = 'light';
                break;
              case ThemeMode.dark:
                currentValue = 'dark';
                break;
              default:
                currentValue = 'system';
            }

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tr('اختاري المظهر', 'Choisir le thème',
                        'Choose appearance', lang),
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...options.map((item) {
                    return ListTile(
                      leading: Icon(item.$2, color: vert),
                      title: Text(item.$3),
                      trailing: currentValue == item.$1
                          ? const Icon(Icons.check_circle, color: vert)
                          : null,
                      onTap: () async {
                        await changerTheme(item.$1);
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      },
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void ouvrirNotifications(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationSettingsScreen(),
      ),
    );
  }

  Future<void> _choisirPeriodeEtExporter(
      BuildContext context, String lang) async {
    final maintenant = DateTime.now();

    DateTime debut =
        DateTime(maintenant.year, maintenant.month, 1);
    DateTime fin =
        DateTime(maintenant.year, maintenant.month, maintenant.day);

    final periode = await showDialog<List<DateTime>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            String formatDate(DateTime date) {
              return '${date.day.toString().padLeft(2, '0')}/'
                  '${date.month.toString().padLeft(2, '0')}/'
                  '${date.year}';
            }

            return AlertDialog(
              title: Text(tr(
                  'اختيار فترة التقرير',
                  'Choisir la période du rapport',
                  'Choose report period',
                  lang)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(tr(
                        'من تاريخ', 'Date de début', 'Start date', lang)),
                    subtitle: Text(formatDate(debut)),
                    trailing:
                        const Icon(Icons.calendar_month, color: vert),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: dialogContext,
                        initialDate: debut,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (date != null) {
                        setState(() => debut = date);
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(tr(
                        'إلى تاريخ', 'Date de fin', 'End date', lang)),
                    subtitle: Text(formatDate(fin)),
                    trailing:
                        const Icon(Icons.calendar_month, color: vert),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: dialogContext,
                        initialDate: fin,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (date != null) {
                        setState(() => fin = date);
                      }
                    },
                  ),
                  if (debut.isAfter(fin))
                    Text(
                      tr(
                        'تاريخ البداية يجب أن يكون قبل تاريخ النهاية',
                        'La date de début doit précéder la date de fin',
                        'Start date must be before end date',
                        lang,
                      ),
                      style: const TextStyle(color: Colors.red),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(tr('إلغاء', 'Annuler', 'Cancel', lang)),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: vert),
                  onPressed: debut.isAfter(fin)
                      ? null
                      : () => Navigator.pop(dialogContext, [debut, fin]),
                  child: Text(tr('تصدير', 'Exporter', 'Export', lang)),
                ),
              ],
            );
          },
        );
      },
    );

    if (periode == null || !context.mounted) return;

    await _executerAction(
      context,
      () => ExportService.exporterPDF(
        dateDebut: periode[0],
        dateFin: periode[1],
      ),
      tr('تم إنشاء تقرير PDF', 'Rapport PDF créé',
          'PDF report created', lang),
      tr('تعذر تصدير البيانات', 'Échec de l’exportation',
          'Export failed', lang),
    );
  }

  Widget option({
    required BuildContext context,
    required IconData icon,
    required String titre,
    required String description,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      color: colors.surfaceContainerLow,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17)),
      child: ListTile(
        onTap: onTap,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        leading: CircleAvatar(
          backgroundColor: vert.withValues(alpha: 0.12),
          child: Icon(icon, color: vert),
        ),
        title: Text(
          titre,
          style: TextStyle(
              fontWeight: FontWeight.w600, color: colors.onSurface),
        ),
        subtitle: Text(description,
            style: TextStyle(color: colors.onSurfaceVariant)),
        trailing: Icon(Icons.chevron_right_rounded,
            color: colors.onSurfaceVariant),
      ),
    );
  }

  Widget sectionTitre(BuildContext context, String titre) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 20),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          titre,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  Future<void> _executerAction(
    BuildContext context,
    Future<void> Function() action,
    String succes,
    String erreur,
  ) async {
    try {
      await action();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(succes), backgroundColor: vert),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(erreur),
            backgroundColor: Colors.red.shade700),
      );
    }
  }

  Future<void> _confirmerRestauration(
      BuildContext context, String lang) async {
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr('استرجاع النسخة الاحتياطية؟',
            'Restaurer la sauvegarde ?', 'Restore backup?', lang)),
        content: Text(tr(
          'سيتم استبدال البيانات الحالية ببيانات النسخة المختارة. سيتم إنشاء نسخة احتياطية من البيانات الحالية أولاً.',
          'Les données actuelles seront remplacées par celles de la sauvegarde choisie. Une sauvegarde de vos données sera créée avant.',
          'Current data will be replaced by the selected backup. A backup of current data will be created first.',
          lang,
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('إلغاء', 'Annuler', 'Cancel', lang)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: vert),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr('استرجاع', 'Restaurer', 'Restore', lang)),
          ),
        ],
      ),
    );

    if (confirmer != true || !context.mounted) return;

    await _executerAction(
      context,
      BackupService.restaurerSauvegarde,
      tr('تم استرجاع النسخة الاحتياطية',
          'Sauvegarde restaurée', 'Backup restored', lang),
      tr('تعذر الاسترجاع',
          'Échec de la restauration', 'Restore failed', lang),
    );
  }

  Future<void> _deconnexion(BuildContext context, String lang) async {
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr(
            'تسجيل الخروج؟', 'Déconnexion ?', 'Log out?', lang)),
        content: Text(tr(
          'هل تريدين الخروج من الحساب الحالي؟',
          'Voulez-vous vous déconnecter du compte actuel ?',
          'Do you want to sign out of the current account?',
          lang,
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('إلغاء', 'Annuler', 'Cancel', lang)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: vert),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr(
                'خروج', 'Déconnexion', 'Log out', lang)),
          ),
        ],
      ),
    );

    if (confirmer != true || !context.mounted) return;

    try {
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('تعذر تسجيل الخروج',
              'Échec de la déconnexion', 'Sign out failed', lang)),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: appLocale,
      builder: (context, locale, child) {
        final lang = locale.languageCode;
        final colors = Theme.of(context).colorScheme;

        return Scaffold(
          backgroundColor: colors.surface,
          appBar: AppBar(
            title: Text(
              tr('الإعدادات', 'Paramètres', 'Settings', lang),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            backgroundColor: colors.surface,
            foregroundColor: colors.onSurface,
            elevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF397D70), Color(0xFF75A995)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 27,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.settings_rounded,
                          color: Colors.white, size: 29),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('إعدادات التطبيق',
                                'Paramètres de l’application',
                                'Application settings', lang),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            tr('خصصي التطبيق حسب رغبتك',
                                'Personnalisez votre application',
                                'Customize your application', lang),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              sectionTitre(context, tr('التفضيلات العامة',
                  'Préférences générales', 'General preferences', lang)),

              option(
                context: context,
                icon: Icons.language_rounded,
                titre: tr('اللغة', 'Langue', 'Language', lang),
                description: 'Français، العربية، English',
                onTap: () => choisirLangue(context),
              ),

              option(
                context: context,
                icon: Icons.palette_outlined,
                titre: tr('المظهر', 'Apparence', 'Appearance', lang),
                description: tr(
                    'فاتح أو داكن أو حسب إعدادات الجهاز',
                    'Clair, sombre ou selon le système',
                    'Light, dark or follow system settings',
                    lang),
                onTap: () => choisirTheme(context, lang),
              ),

              sectionTitre(context,
                  tr('التذكيرات', 'Rappels', 'Reminders', lang)),

              option(
                context: context,
                icon: Icons.notifications_active_outlined,
                titre: tr('الإشعارات', 'Notifications', 'Notifications', lang),
                description: tr('إدارة تذكيرات الأدوية',
                    'Gérer les rappels des médicaments',
                    'Manage medication reminders', lang),
                onTap: () => ouvrirNotifications(context),
              ),

              sectionTitre(context, tr('إدارة البيانات',
                  'Gestion des données', 'Data management', lang)),

              option(
                context: context,
                icon: Icons.picture_as_pdf_outlined,
                titre: tr('تصدير البيانات',
                    'Exporter les données', 'Export data', lang),
                description: tr('إنشاء تقرير PDF',
                    'Créer un rapport PDF', 'Create a PDF report', lang),
                onTap: () => _choisirPeriodeEtExporter(context, lang),
              ),

              option(
                context: context,
                icon: Icons.backup_outlined,
                titre: tr('نسخ احتياطي',
                    'Sauvegarder les données', 'Back up data', lang),
                description: tr(
                    'إنشاء ومشاركة نسخة من قاعدة البيانات',
                    'Créer et partager une copie de la base de données',
                    'Create and share a database backup', lang),
                onTap: () => _executerAction(
                  context,
                  BackupService.partagerSauvegarde,
                  tr('تم إنشاء النسخة الاحتياطية',
                      'Sauvegarde créée', 'Backup created', lang),
                  tr('تعذر إنشاء النسخة',
                      'Échec de la sauvegarde', 'Backup failed', lang),
                ),
              ),

              option(
                context: context,
                icon: Icons.restore_rounded,
                titre: tr('استرجاع البيانات',
                    'Restaurer les données', 'Restore data', lang),
                description: tr('استرجاع نسخة احتياطية سابقة',
                    'Restaurer une sauvegarde précédente',
                    'Restore a previous backup', lang),
                onTap: () => _confirmerRestauration(context, lang),
              ),

              sectionTitre(context,
                  tr('الحساب', 'Compte', 'Account', lang)),

              option(
                context: context,
                icon: Icons.logout_rounded,
                titre: tr('تسجيل الخروج',
                    'Déconnexion', 'Log out', lang),
                description: tr(
                    'الخروج من الحساب الحالي',
                    'Se déconnecter du compte actuel',
                    'Sign out of the current account', lang),
                onTap: () => _deconnexion(context, lang),
              ),

              sectionTitre(context, tr('معلومات التطبيق',
                  'Informations', 'Application information', lang)),

              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.medical_services_outlined,
                        color: vert, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('متابعة العلاج', 'Suivi du traitement',
                                'Treatment Tracker', lang),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tr('الإصدار 1.0.0',
                                'Version 1.0.0', 'Version 1.0.0', lang),
                            style: TextStyle(
                                color: colors.onSurfaceVariant, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}