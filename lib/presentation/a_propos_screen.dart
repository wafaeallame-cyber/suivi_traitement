import 'package:material_ui/material_ui.dart';
import '../services/app_locale.dart';

class AProposScreen extends StatelessWidget {
  const AProposScreen({super.key});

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

  Widget fonctionnalite(
    BuildContext context, {
    required IconData icon,
    required String titre,
    required String description,
  }) {
    final couleurs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: couleurs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: vert.withValues(alpha: 0.12),
            child: Icon(icon, color: vert),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: couleurs.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: couleurs.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget titreSection(BuildContext context, String titre) {
    final couleurs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 13, top: 22),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          titre,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: couleurs.onSurface,
          ),
        ),
      ),
    );
  }

  Widget carteInformation(
    BuildContext context, {
    required IconData icon,
    required String texte,
    Color couleur = vert,
    Color? background,
    Color? textColor,
  }) {
    final couleurs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: background ?? couleurs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: couleur, size: 23),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              texte,
              style: TextStyle(
                height: 1.6,
                fontSize: 13,
                color: textColor ?? couleurs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: appLocale,
      builder: (context, locale, child) {
        final lang = locale.languageCode;
        final theme = Theme.of(context);
        final couleurs = theme.colorScheme;

        return Scaffold(
          backgroundColor: couleurs.surface,
          appBar: AppBar(
            title: Text(
              tr('حول التطبيق', 'À propos', 'About', lang),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            backgroundColor: couleurs.surface,
            foregroundColor: couleurs.onSurface,
            elevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF397D70),
                      Color(0xFF75A995),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 85,
                      height: 85,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.medical_services_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                    const SizedBox(height: 17),
                    const Text(
                      'Suivi Traitement',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tr(
                        'رفيقك لتنظيم ومتابعة العلاج',
                        'Votre compagnon pour suivre vos traitements',
                        'Your companion for managing treatments',
                        lang,
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 17),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Version 1.0.0',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Présentation
              titreSection(
                context,
                tr('عن التطبيق', 'Présentation', 'Introduction', lang),
              ),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: couleurs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  tr(
                    'Suivi Traitement هو تطبيق يساعدك على تنظيم الأدوية والعلاجات، وتذكرك بمواعيد الجرعات، ومتابعة مدى الالتزام بالعلاج.',
                    'Suivi Traitement est une application qui vous aide à organiser vos médicaments et traitements, recevoir des rappels et suivre votre observance.',
                    'Suivi Traitement helps you organize medications and treatments, receive dose reminders, and monitor treatment adherence.',
                    lang,
                  ),
                  style: TextStyle(
                    height: 1.7,
                    fontSize: 14,
                    color: couleurs.onSurface,
                  ),
                  textAlign: TextAlign.justify,
                ),
              ),

              // Fonctionnalités
              titreSection(
                context,
                tr(
                  'الميزات الرئيسية',
                  'Fonctionnalités',
                  'Main features',
                  lang,
                ),
              ),

              fonctionnalite(
                context,
                icon: Icons.medication_outlined,
                titre: tr(
                  'إدارة الأدوية',
                  'Gestion des médicaments',
                  'Medication management',
                  lang,
                ),
                description: tr(
                  'إضافة وتعديل ومتابعة الأدوية',
                  'Ajouter et gérer vos médicaments',
                  'Add and manage your medications',
                  lang,
                ),
              ),

              fonctionnalite(
                context,
                icon: Icons.medical_information_outlined,
                titre: tr(
                  'إدارة العلاجات',
                  'Gestion des traitements',
                  'Treatment management',
                  lang,
                ),
                description: tr(
                  'تنظيم الجرعات والمواعيد ومدة العلاج',
                  'Organiser les doses, horaires et durées',
                  'Organize doses, schedules and durations',
                  lang,
                ),
              ),

              fonctionnalite(
                context,
                icon: Icons.notifications_active_outlined,
                titre: tr('التذكيرات', 'Rappels', 'Reminders', lang),
                description: tr(
                  'تذكيرك بمواعيد تناول الأدوية',
                  'Recevoir des rappels pour vos prises',
                  'Get reminders for medication doses',
                  lang,
                ),
              ),

              fonctionnalite(
                context,
                icon: Icons.inventory_2_outlined,
                titre: tr(
                  'تتبع المخزون',
                  'Suivi du stock',
                  'Stock tracking',
                  lang,
                ),
                description: tr(
                  'متابعة الكمية وتواريخ انتهاء الصلاحية',
                  'Suivre les quantités et dates de péremption',
                  'Track quantities and expiration dates',
                  lang,
                ),
              ),

              fonctionnalite(
                context,
                icon: Icons.calendar_month_outlined,
                titre: tr(
                  'متابعة الجرعات',
                  'Suivi des prises',
                  'Dose tracking',
                  lang,
                ),
                description: tr(
                  'متابعة الجرعات اليومية والمنجزة والمنسية',
                  'Consulter les prises effectuées et oubliées',
                  'Review completed and missed doses',
                  lang,
                ),
              ),

              fonctionnalite(
                context,
                icon: Icons.bar_chart_rounded,
                titre: tr(
                  'الإحصائيات',
                  'Statistiques',
                  'Statistics',
                  lang,
                ),
                description: tr(
                  'عرض نسبة الالتزام بالعلاج والرسوم البيانية',
                  'Visualiser le taux d’observance et les graphiques',
                  'View adherence rates and charts',
                  lang,
                ),
              ),

              // Confidentialité
              titreSection(
                context,
                tr(
                  'الخصوصية وحماية البيانات',
                  'Confidentialité et protection des données',
                  'Privacy and data protection',
                  lang,
                ),
              ),

              carteInformation(
                context,
                icon: Icons.storage_outlined,
                texte: tr(
                  'تُحفظ بيانات الأدوية والعلاجات والجرعات داخل قاعدة بيانات التطبيق على جهازك. لا يتضمن التطبيق في نسخته الحالية نظاماً لإرسال هذه البيانات تلقائياً إلى خادم خارجي.',
                  'Les données relatives aux médicaments, traitements et prises sont conservées dans la base de données de l’application sur votre appareil. La version actuelle ne prévoit pas d’envoi automatique de ces données vers un serveur externe.',
                  'Medication, treatment and dose data are stored in the application database on your device. The current version does not include automatic transmission of this data to an external server.',
                  lang,
                ),
              ),

              const SizedBox(height: 10),

              carteInformation(
                context,
                icon: Icons.backup_outlined,
                texte: tr(
                  'يمكنك إنشاء نسخة احتياطية أو تصدير تقرير PDF. عند مشاركة هذه الملفات، تصبح مسؤولاً عن اختيار الجهة التي ترسل إليها بياناتك.',
                  'Vous pouvez créer une sauvegarde ou exporter un rapport PDF. Lorsque vous partagez ces fichiers, vous êtes responsable du choix de leur destinataire.',
                  'You can create a backup or export a PDF report. When sharing these files, you are responsible for choosing their recipients.',
                  lang,
                ),
              ),

              const SizedBox(height: 10),

              carteInformation(
                context,
                icon: Icons.security_outlined,
                texte: tr(
                  'احرص على حماية هاتفك وملفات النسخ الاحتياطية، لأنها قد تحتوي على معلومات صحية وشخصية.',
                  'Protégez votre téléphone et vos fichiers de sauvegarde, car ils peuvent contenir des informations personnelles et de santé.',
                  'Protect your phone and backup files, as they may contain personal and health information.',
                  lang,
                ),
              ),

              // Avertissement
              titreSection(
                context,
                tr(
                  'تنبيه مهم',
                  'Avertissement important',
                  'Important notice',
                  lang,
                ),
              ),

              carteInformation(
                context,
                icon: Icons.info_outline_rounded,
                couleur: couleurs.tertiary,
                background: couleurs.tertiaryContainer,
                textColor: couleurs.onTertiaryContainer,
                texte: tr(
                  'هذا التطبيق مخصص لتنظيم ومتابعة العلاج، ولا يعوض استشارة الطبيب أو الصيدلي. لا تغيري جرعات الأدوية دون استشارة مختص.',
                  'Cette application aide à organiser le suivi du traitement. Elle ne remplace pas les conseils d’un médecin ou d’un pharmacien. Ne modifiez pas vos doses sans avis médical.',
                  'This application helps organize treatment tracking. It does not replace advice from a doctor or pharmacist. Do not change medication doses without professional advice.',
                  lang,
                ),
              ),

              const SizedBox(height: 25),

              // Footer
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.favorite_rounded,
                      color: vert,
                      size: 22,
                    ),
                    const SizedBox(height: 7),
                    Text(
                      tr(
                        'شكراً لاستخدامك تطبيقنا',
                        'Merci d’utiliser notre application',
                        'Thank you for using our application',
                        lang,
                      ),
                      style: TextStyle(
                        color: couleurs.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Suivi Traitement • 1.0.0',
                      style: TextStyle(
                        color: couleurs.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}