// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'متابعة العلاج';

  @override
  String get home => 'الرئيسية';

  @override
  String get medicaments => 'الأدوية';

  @override
  String get traitements => 'العلاجات';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get about => 'حول التطبيق';

  @override
  String get myProfile => 'ملفي الشخصي';

  @override
  String get personalInfo => 'المعلومات الشخصية';

  @override
  String get manageProfile => 'إدارة معلومات ملفك الشخصي';

  @override
  String get firstName => 'الاسم الشخصي';

  @override
  String get lastName => 'اسم العائلة';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get birthDate => 'تاريخ الميلاد';

  @override
  String get gender => 'الجنس';

  @override
  String get female => 'أنثى';

  @override
  String get male => 'ذكر';

  @override
  String get other => 'آخر';

  @override
  String get saveProfile => 'حفظ الملف الشخصي';

  @override
  String get saving => 'جارٍ الحفظ...';

  @override
  String get profileSaved => 'تم حفظ الملف الشخصي بنجاح.';

  @override
  String get profileSaveError => 'حدث خطأ أثناء الحفظ.';

  @override
  String get chooseLanguage => 'اختيار اللغة';

  @override
  String get manageReminders => 'إدارة التذكيرات';

  @override
  String get appInformation => 'معلومات حول التطبيق';

  @override
  String get close => 'إغلاق';

  @override
  String get notificationSettings => 'إعدادات الإشعارات';

  @override
  String get enableNotifications => 'تفعيل الإشعارات';

  @override
  String get notificationDescription =>
      'تلقي تذكيرات حتى لا تنسي تناول أدويتك.';

  @override
  String get aboutDescription =>
      'تطبيق لتنظيم وتتبع الأدوية والعلاجات الخاصة بك.';

  @override
  String get version => 'الإصدار';

  @override
  String get developer => 'تم تطويره في إطار مشروع جامعي';

  @override
  String get choosePhoto => 'اختيار صورة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirmation => 'هل تريد تسجيل الخروج؟';

  @override
  String get showMenu => 'إظهار القائمة';

  @override
  String get hideMenu => 'إخفاء القائمة';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get medicationTracking => 'تتبع الجرعات';

  @override
  String get myMedications => 'أدويتي';

  @override
  String get myTreatments => 'علاجاتي';

  @override
  String get deleteQuestion => 'هل تريدين الحذف؟';

  @override
  String deleteMedicationQuestion(Object name) {
    return 'هل تريدين حذف $name؟';
  }

  @override
  String get delete => 'حذف';

  @override
  String get noMedication => 'لا توجد أدوية';

  @override
  String get noTreatment => 'لا توجد علاجات';

  @override
  String get error => 'خطأ';

  @override
  String get stopped => 'متوقف';

  @override
  String get completed => 'مكتمل';

  @override
  String get inProgress => 'قيد التنفيذ';

  @override
  String get stop => 'إيقاف';

  @override
  String get allTreatments => 'جميع العلاجات';

  @override
  String get medication => 'الدواء';

  @override
  String get dose => 'الجرعة';

  @override
  String get duration => 'المدة';

  @override
  String get days => 'أيام';

  @override
  String get start => 'البداية';

  @override
  String get status => 'الحالة';

  @override
  String get active => 'نشط';

  @override
  String get takenDoses => 'الجرعات المتناولة';

  @override
  String get missedDoses => 'الجرعات المنسية';

  @override
  String get noRecordedDose => 'لا توجد جرعات مسجلة';

  @override
  String get globalAdherenceRate => 'معدل الالتزام الإجمالي';

  @override
  String get adherenceRate => 'معدل الالتزام';

  @override
  String get doseHistory => 'سجل الجرعات';

  @override
  String get date => 'التاريخ';

  @override
  String get scheduledTime => 'الوقت المحدد';

  @override
  String get actualDoseTime => 'وقت تناول الجرعة الفعلي';

  @override
  String get pending => 'في الانتظار';

  @override
  String get doseTaken => 'تم تناول الجرعة';

  @override
  String get missed => 'منسية';

  @override
  String get postponed => 'مؤجلة';

  @override
  String get noDoseToday => 'لا توجد جرعات في هذا اليوم';

  @override
  String get dosesOf => 'جرعات يوم';

  @override
  String get taken => 'تم تناولها';

  @override
  String get day => 'يوم';

  @override
  String get week => 'أسبوع';

  @override
  String get month => 'شهر';

  @override
  String get dailySevenDays => 'يومي - 7 أيام';

  @override
  String get weeklyFourWeeks => 'أسبوعي - 4 أسابيع';

  @override
  String get monthlySixMonths => 'شهري - 6 أشهر';

  @override
  String get adherenceCharts => 'رسوم بيانية لمعدل الالتزام';

  @override
  String get performed => 'تم تناولها';

  @override
  String get forgotten => 'منسية';

  @override
  String get day6 => 'قبل 6 أيام';

  @override
  String get day5 => 'قبل 5 أيام';

  @override
  String get day4 => 'قبل 4 أيام';

  @override
  String get day3 => 'قبل 3 أيام';

  @override
  String get day2 => 'قبل يومين';

  @override
  String get yesterday => 'أمس';

  @override
  String get todayShort => 'اليوم';

  @override
  String get week3 => 'قبل 3 أسابيع';

  @override
  String get week2 => 'قبل أسبوعين';

  @override
  String get week1 => 'الأسبوع الماضي';

  @override
  String get thisWeek => 'هذا';

  @override
  String get month5 => 'قبل 5 أشهر';

  @override
  String get month4 => 'قبل 4 أشهر';

  @override
  String get month3 => 'قبل 3 أشهر';

  @override
  String get month2 => 'قبل شهرين';

  @override
  String get month1 => 'الشهر الماضي';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get editMedication => 'تعديل الدواء';

  @override
  String get newMedication => 'دواء جديد';

  @override
  String get name => 'الاسم';

  @override
  String get nameRequired => 'الاسم إجباري';

  @override
  String get form => 'الشكل (أقراص، شراب...)';

  @override
  String get dosage => 'التركيز (مثال: 500 mg)';

  @override
  String get save => 'حفظ';

  @override
  String get newTreatment => 'علاج جديد';

  @override
  String get addMedicationFirst => 'أضيفي دواءً أولاً';

  @override
  String get chooseMedication => 'اختاري دواءً';

  @override
  String get doseExample => 'الجرعة (مثال: قرص واحد)';

  @override
  String get doseRequired => 'الجرعة إجبارية';

  @override
  String get doseSchedule => 'مواعيد تناول الجرعات';

  @override
  String get add => 'إضافة';

  @override
  String get meal => 'الوجبات';

  @override
  String get before => 'قبل الأكل';

  @override
  String get after => 'بعد الأكل';

  @override
  String get anytime => 'لا يهم';

  @override
  String get startDate => 'تاريخ البداية';

  @override
  String get durationDays => 'المدة (بالأيام)';

  @override
  String get durationValidation => 'من يوم إلى 365 يوماً';

  @override
  String get addScheduleRequired => 'أضيفي موعداً واحداً على الأقل';

  @override
  String get treatmentDetails => 'تفاصيل العلاج';

  @override
  String get adherenceHistory => 'سجل الجرعات';

  @override
  String get navStatistics => 'الإحصائيات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get navAbout => 'حول التطبيق';

  @override
  String greeting(Object name) {
    return 'مرحباً، $name';
  }

  @override
  String get homeHeroTitle => 'اعتني بصحتك';

  @override
  String get homeHeroDescription => 'تابعي علاجاتك وجرعاتك اليومية بكل سهولة.';

  @override
  String get dailyTracking => 'متابعة اليوم';

  @override
  String get nextDose => 'الجرعة القادمة';

  @override
  String get quickAccess => 'الوصول السريع';

  @override
  String get remaining => 'المتبقية';

  @override
  String scheduledToday(Object count) {
    return '$count جرعة مبرمجة اليوم';
  }

  @override
  String get noUpcomingDose => 'لا توجد جرعات قادمة';

  @override
  String get today => 'اليوم';

  @override
  String get upcoming => 'قادمة';

  @override
  String get stockEmpty => 'نفد المخزون';

  @override
  String get stockLow => 'المخزون منخفض';

  @override
  String get stockAvailable => 'المخزون متوفر';

  @override
  String get medicationExpired => 'الدواء منتهي الصلاحية';

  @override
  String get expirySoon => 'اقترب تاريخ انتهاء الصلاحية';

  @override
  String get expiresToday => 'تنتهي صلاحيته اليوم';

  @override
  String expiresInDays(Object days) {
    return 'تنتهي صلاحيته خلال $days أيام';
  }

  @override
  String expiredSinceDays(Object days) {
    return 'انتهت صلاحيته منذ $days أيام';
  }

  @override
  String get quantityToAdd => 'الكمية المراد إضافتها';

  @override
  String get stockLabel => 'المخزون:';

  @override
  String get expiryLabel => 'تاريخ الصلاحية:';

  @override
  String get stockManagementTitle => 'إدارة الأدوية';

  @override
  String get stockManagementDescription => 'أديري أدويتك وراقبي مخزونها.';

  @override
  String get searchMedication => 'البحث عن دواء...';

  @override
  String get totalMedications => 'إجمالي الأدوية';

  @override
  String get availableStock => 'المخزون المتوفر';

  @override
  String get lowStockCount => 'المخزون المنخفض';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterLowStock => 'المخزون المنخفض';

  @override
  String get filterExpiringSoon => 'قريبة الانتهاء';

  @override
  String get filterExpired => 'منتهية الصلاحية';

  @override
  String get noMedicationFound => 'لم يتم العثور على أي دواء';

  @override
  String get renewTreatment => 'تجديد العلاج';

  @override
  String get newDurationDays => 'المدة الجديدة (بالأيام)';

  @override
  String get confirm => 'تأكيد';

  @override
  String get durationRangeError => 'يجب أن تكون المدة بين يوم و365 يوماً.';

  @override
  String get treatmentCreated => 'تم إنشاء العلاج الجديد بنجاح.';

  @override
  String get confirmStopTreatment => 'هل تريدين حقاً إيقاف هذا العلاج؟';

  @override
  String get confirmDeleteTreatment => 'هل تريدين حقاً حذف هذا العلاج؟';

  @override
  String get renew => 'تجديد';

  @override
  String get seeDetails => 'عرض التفاصيل';

  @override
  String get firstTreatmentHint => 'أضيفي علاجك الأول للبدء.';

  @override
  String get treatmentTrackingTitle => 'متابعة علاجك';

  @override
  String get treatmentTrackingDescription =>
      'اطلعي على علاجاتك وأديريها بسهولة.';

  @override
  String get all => 'الكل';

  @override
  String get activeTreatments => 'النشطة';

  @override
  String get stoppedTreatments => 'المتوقفة';

  @override
  String get followDosesDescription => 'تابعي تقدمك ومدى التزامك بالعلاج.';

  @override
  String get generalSummary => 'الملخص العام';

  @override
  String get performedDoseRate => 'معدل الجرعات المتناولة';

  @override
  String get adherenceEvolution => 'تطور الالتزام بالعلاج';

  @override
  String get doseDistribution => 'توزيع الجرعات';

  @override
  String get totalRecordedDoses => 'إجمالي الجرعات المسجلة';

  @override
  String get additionalInformation => 'معلومات إضافية';

  @override
  String get addMedicationPhoto => 'إضافة صورة الدواء';

  @override
  String get addStock => 'إضافة مخزون';

  @override
  String get alertThreshold => 'حد التنبيه';

  @override
  String get atTime => 'على الساعة';

  @override
  String get chooseDate => 'اختيار التاريخ';

  @override
  String get chooseDoseTimes => 'اختيار أوقات الجرعات';

  @override
  String get createTreatmentDescription => 'إنشاء علاج جديد';

  @override
  String get currentStock => 'المخزون الحالي';

  @override
  String get deleteDate => 'حذف التاريخ';

  @override
  String get doseLabel => 'الجرعة';

  @override
  String get edit => 'تعديل';

  @override
  String get editTreatment => 'تعديل العلاج';

  @override
  String get editTreatmentDescription => 'تعديل معلومات العلاج';

  @override
  String get enterDosage => 'أدخل الجرعة';

  @override
  String enterField(String champ) {
    return 'أدخل $champ';
  }

  @override
  String get enterForm => 'أدخل الشكل الدوائي';

  @override
  String get enterValidNumber => 'أدخل رقماً صحيحاً';

  @override
  String get expiryDate => 'تاريخ انتهاء الصلاحية';

  @override
  String get imageError => 'خطأ في الصورة';

  @override
  String get invalidQuantity => 'الكمية غير صالحة';

  @override
  String get medicationAndDosage => 'الدواء والجرعة';

  @override
  String get medicationDetails => 'تفاصيل الدواء';

  @override
  String get medicationInformation => 'معلومات الدواء';

  @override
  String get noStockMovement => 'لا توجد حركات للمخزون';

  @override
  String get notes => 'ملاحظات';

  @override
  String get notificationsDisabled => 'الإشعارات غير مفعلة';

  @override
  String get notSpecified => 'غير محدد';

  @override
  String get noUsageHistory => 'لا يوجد سجل للاستعمال';

  @override
  String get quantityMustBePositive => 'يجب أن تكون الكمية أكبر من صفر';

  @override
  String get quantityPerDose => 'الكمية في كل جرعة';

  @override
  String get quantityPerDoseHelper => 'الكمية التي تؤخذ في كل مرة';

  @override
  String get statisticsDescription => 'ملخص إحصائيات العلاجات والجرعات';

  @override
  String get statusLabel => 'الحالة';

  @override
  String get stockAddedSuccessfully => 'تمت إضافة المخزون بنجاح';

  @override
  String get stockAddition => 'إضافة مخزون';

  @override
  String get stockAlertHelper => 'سيتم تنبيهك عندما يصل المخزون إلى هذا الحد';

  @override
  String get stockManagement => 'إدارة المخزون';

  @override
  String get stockMovementHistory => 'سجل حركات المخزون';

  @override
  String get stockRemoval => 'إزالة من المخزون';

  @override
  String get stockUnit => 'وحدة المخزون';

  @override
  String get tapToChoosePhoto => 'اضغط لاختيار صورة';

  @override
  String get testNotificationSent => 'تم إرسال إشعار تجريبي';

  @override
  String get testStockAlert => 'اختبار تنبيه المخزون';

  @override
  String get treatmentDuration => 'مدة العلاج';

  @override
  String get unitCapsule => 'كبسولة';

  @override
  String get unitDose => 'جرعة';

  @override
  String get unitDrop => 'قطرة';

  @override
  String get unitMl => 'مل';

  @override
  String get unitSachet => 'كيس';

  @override
  String get unitTablet => 'قرص';

  @override
  String get unitUnit => 'وحدة';

  @override
  String get usageHistory => 'سجل الاستعمال';
}
