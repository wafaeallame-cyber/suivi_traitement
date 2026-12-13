import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivi Traitement'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get home;

  /// No description provided for @medicaments.
  ///
  /// In fr, this message translates to:
  /// **'Médicaments'**
  String get medicaments;

  /// No description provided for @traitements.
  ///
  /// In fr, this message translates to:
  /// **'Traitements'**
  String get traitements;

  /// No description provided for @profile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @notifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @about.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get about;

  /// No description provided for @myProfile.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get myProfile;

  /// No description provided for @personalInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations personnelles'**
  String get personalInfo;

  /// No description provided for @manageProfile.
  ///
  /// In fr, this message translates to:
  /// **'Gérez vos informations de profil'**
  String get manageProfile;

  /// No description provided for @firstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get lastName;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phone;

  /// No description provided for @birthDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de naissance'**
  String get birthDate;

  /// No description provided for @gender.
  ///
  /// In fr, this message translates to:
  /// **'Sexe'**
  String get gender;

  /// No description provided for @female.
  ///
  /// In fr, this message translates to:
  /// **'Femme'**
  String get female;

  /// No description provided for @male.
  ///
  /// In fr, this message translates to:
  /// **'Homme'**
  String get male;

  /// No description provided for @other.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get other;

  /// No description provided for @saveProfile.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le profil'**
  String get saveProfile;

  /// No description provided for @saving.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement...'**
  String get saving;

  /// No description provided for @profileSaved.
  ///
  /// In fr, this message translates to:
  /// **'Profil enregistré avec succès.'**
  String get profileSaved;

  /// No description provided for @profileSaveError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de l’enregistrement.'**
  String get profileSaveError;

  /// No description provided for @chooseLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la langue'**
  String get chooseLanguage;

  /// No description provided for @manageReminders.
  ///
  /// In fr, this message translates to:
  /// **'Gérer les rappels'**
  String get manageReminders;

  /// No description provided for @appInformation.
  ///
  /// In fr, this message translates to:
  /// **'Informations sur l’application'**
  String get appInformation;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @notificationSettings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres des notifications'**
  String get notificationSettings;

  /// No description provided for @enableNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Activer les notifications'**
  String get enableNotifications;

  /// No description provided for @notificationDescription.
  ///
  /// In fr, this message translates to:
  /// **'Recevez des rappels pour ne pas oublier vos médicaments.'**
  String get notificationDescription;

  /// No description provided for @aboutDescription.
  ///
  /// In fr, this message translates to:
  /// **'Une application pour organiser et suivre vos médicaments et traitements.'**
  String get aboutDescription;

  /// No description provided for @version.
  ///
  /// In fr, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @developer.
  ///
  /// In fr, this message translates to:
  /// **'Développé dans le cadre d’un projet universitaire'**
  String get developer;

  /// No description provided for @choosePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une photo'**
  String get choosePhoto;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion'**
  String get logout;

  /// No description provided for @logoutConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'Voulez-vous vraiment vous déconnecter ?'**
  String get logoutConfirmation;

  /// No description provided for @showMenu.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le menu'**
  String get showMenu;

  /// No description provided for @hideMenu.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le menu'**
  String get hideMenu;

  /// No description provided for @statistics.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get statistics;

  /// No description provided for @medicationTracking.
  ///
  /// In fr, this message translates to:
  /// **'Suivi des prises'**
  String get medicationTracking;

  /// No description provided for @myMedications.
  ///
  /// In fr, this message translates to:
  /// **'Mes médicaments'**
  String get myMedications;

  /// No description provided for @myTreatments.
  ///
  /// In fr, this message translates to:
  /// **'Mes traitements'**
  String get myTreatments;

  /// No description provided for @deleteQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ?'**
  String get deleteQuestion;

  /// No description provided for @deleteMedicationQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer {name} ?'**
  String deleteMedicationQuestion(Object name);

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @noMedication.
  ///
  /// In fr, this message translates to:
  /// **'Aucun médicament'**
  String get noMedication;

  /// No description provided for @noTreatment.
  ///
  /// In fr, this message translates to:
  /// **'Aucun traitement'**
  String get noTreatment;

  /// No description provided for @error.
  ///
  /// In fr, this message translates to:
  /// **'Erreur'**
  String get error;

  /// No description provided for @stopped.
  ///
  /// In fr, this message translates to:
  /// **'Arrêté'**
  String get stopped;

  /// No description provided for @completed.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get completed;

  /// No description provided for @inProgress.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get inProgress;

  /// No description provided for @stop.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter'**
  String get stop;

  /// No description provided for @allTreatments.
  ///
  /// In fr, this message translates to:
  /// **'Tous les traitements'**
  String get allTreatments;

  /// No description provided for @medication.
  ///
  /// In fr, this message translates to:
  /// **'Médicament'**
  String get medication;

  /// No description provided for @dose.
  ///
  /// In fr, this message translates to:
  /// **'Dose'**
  String get dose;

  /// No description provided for @duration.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get duration;

  /// No description provided for @days.
  ///
  /// In fr, this message translates to:
  /// **'jours'**
  String get days;

  /// No description provided for @start.
  ///
  /// In fr, this message translates to:
  /// **'Début'**
  String get start;

  /// No description provided for @status.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get status;

  /// No description provided for @active.
  ///
  /// In fr, this message translates to:
  /// **'Actif'**
  String get active;

  /// No description provided for @takenDoses.
  ///
  /// In fr, this message translates to:
  /// **'Prises effectuées'**
  String get takenDoses;

  /// No description provided for @missedDoses.
  ///
  /// In fr, this message translates to:
  /// **'Prises oubliées'**
  String get missedDoses;

  /// No description provided for @noRecordedDose.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise enregistrée'**
  String get noRecordedDose;

  /// No description provided for @globalAdherenceRate.
  ///
  /// In fr, this message translates to:
  /// **'Taux d’observance global'**
  String get globalAdherenceRate;

  /// No description provided for @adherenceRate.
  ///
  /// In fr, this message translates to:
  /// **'Taux d’observance'**
  String get adherenceRate;

  /// No description provided for @doseHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique des prises'**
  String get doseHistory;

  /// No description provided for @date.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @scheduledTime.
  ///
  /// In fr, this message translates to:
  /// **'Heure prévue'**
  String get scheduledTime;

  /// No description provided for @actualDoseTime.
  ///
  /// In fr, this message translates to:
  /// **'Heure réelle de prise'**
  String get actualDoseTime;

  /// No description provided for @pending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get pending;

  /// No description provided for @doseTaken.
  ///
  /// In fr, this message translates to:
  /// **'Prise effectuée'**
  String get doseTaken;

  /// No description provided for @missed.
  ///
  /// In fr, this message translates to:
  /// **'Oubliée'**
  String get missed;

  /// No description provided for @postponed.
  ///
  /// In fr, this message translates to:
  /// **'Reportée'**
  String get postponed;

  /// No description provided for @noDoseToday.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise ce jour'**
  String get noDoseToday;

  /// No description provided for @dosesOf.
  ///
  /// In fr, this message translates to:
  /// **'Prises du'**
  String get dosesOf;

  /// No description provided for @taken.
  ///
  /// In fr, this message translates to:
  /// **'Effectuée'**
  String get taken;

  /// No description provided for @day.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get day;

  /// No description provided for @week.
  ///
  /// In fr, this message translates to:
  /// **'Semaine'**
  String get week;

  /// No description provided for @month.
  ///
  /// In fr, this message translates to:
  /// **'Mois'**
  String get month;

  /// No description provided for @dailySevenDays.
  ///
  /// In fr, this message translates to:
  /// **'Journalier - 7 jours'**
  String get dailySevenDays;

  /// No description provided for @weeklyFourWeeks.
  ///
  /// In fr, this message translates to:
  /// **'Hebdomadaire - 4 semaines'**
  String get weeklyFourWeeks;

  /// No description provided for @monthlySixMonths.
  ///
  /// In fr, this message translates to:
  /// **'Mensuel - 6 mois'**
  String get monthlySixMonths;

  /// No description provided for @adherenceCharts.
  ///
  /// In fr, this message translates to:
  /// **'Graphiques d’observance'**
  String get adherenceCharts;

  /// No description provided for @performed.
  ///
  /// In fr, this message translates to:
  /// **'Effectuées'**
  String get performed;

  /// No description provided for @forgotten.
  ///
  /// In fr, this message translates to:
  /// **'Oubliées'**
  String get forgotten;

  /// No description provided for @day6.
  ///
  /// In fr, this message translates to:
  /// **'J-6'**
  String get day6;

  /// No description provided for @day5.
  ///
  /// In fr, this message translates to:
  /// **'J-5'**
  String get day5;

  /// No description provided for @day4.
  ///
  /// In fr, this message translates to:
  /// **'J-4'**
  String get day4;

  /// No description provided for @day3.
  ///
  /// In fr, this message translates to:
  /// **'J-3'**
  String get day3;

  /// No description provided for @day2.
  ///
  /// In fr, this message translates to:
  /// **'J-2'**
  String get day2;

  /// No description provided for @yesterday.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get yesterday;

  /// No description provided for @todayShort.
  ///
  /// In fr, this message translates to:
  /// **'Auj.'**
  String get todayShort;

  /// No description provided for @week3.
  ///
  /// In fr, this message translates to:
  /// **'S-3'**
  String get week3;

  /// No description provided for @week2.
  ///
  /// In fr, this message translates to:
  /// **'S-2'**
  String get week2;

  /// No description provided for @week1.
  ///
  /// In fr, this message translates to:
  /// **'S-1'**
  String get week1;

  /// No description provided for @thisWeek.
  ///
  /// In fr, this message translates to:
  /// **'Cette'**
  String get thisWeek;

  /// No description provided for @month5.
  ///
  /// In fr, this message translates to:
  /// **'M-5'**
  String get month5;

  /// No description provided for @month4.
  ///
  /// In fr, this message translates to:
  /// **'M-4'**
  String get month4;

  /// No description provided for @month3.
  ///
  /// In fr, this message translates to:
  /// **'M-3'**
  String get month3;

  /// No description provided for @month2.
  ///
  /// In fr, this message translates to:
  /// **'M-2'**
  String get month2;

  /// No description provided for @month1.
  ///
  /// In fr, this message translates to:
  /// **'M-1'**
  String get month1;

  /// No description provided for @thisMonth.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois'**
  String get thisMonth;

  /// No description provided for @editMedication.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le médicament'**
  String get editMedication;

  /// No description provided for @newMedication.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau médicament'**
  String get newMedication;

  /// No description provided for @name.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get name;

  /// No description provided for @nameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Nom obligatoire'**
  String get nameRequired;

  /// No description provided for @form.
  ///
  /// In fr, this message translates to:
  /// **'Forme (comprimé, sirop...)'**
  String get form;

  /// No description provided for @dosage.
  ///
  /// In fr, this message translates to:
  /// **'Dosage (ex : 500 mg)'**
  String get dosage;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @newTreatment.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau traitement'**
  String get newTreatment;

  /// No description provided for @addMedicationFirst.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez d\'abord un médicament'**
  String get addMedicationFirst;

  /// No description provided for @chooseMedication.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un médicament'**
  String get chooseMedication;

  /// No description provided for @doseExample.
  ///
  /// In fr, this message translates to:
  /// **'Dose (ex : 1 comprimé)'**
  String get doseExample;

  /// No description provided for @doseRequired.
  ///
  /// In fr, this message translates to:
  /// **'Dose obligatoire'**
  String get doseRequired;

  /// No description provided for @doseSchedule.
  ///
  /// In fr, this message translates to:
  /// **'Horaires de prise'**
  String get doseSchedule;

  /// No description provided for @add.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get add;

  /// No description provided for @meal.
  ///
  /// In fr, this message translates to:
  /// **'Repas'**
  String get meal;

  /// No description provided for @before.
  ///
  /// In fr, this message translates to:
  /// **'Avant'**
  String get before;

  /// No description provided for @after.
  ///
  /// In fr, this message translates to:
  /// **'Après'**
  String get after;

  /// No description provided for @anytime.
  ///
  /// In fr, this message translates to:
  /// **'Peu importe'**
  String get anytime;

  /// No description provided for @startDate.
  ///
  /// In fr, this message translates to:
  /// **'Début'**
  String get startDate;

  /// No description provided for @durationDays.
  ///
  /// In fr, this message translates to:
  /// **'Durée (jours)'**
  String get durationDays;

  /// No description provided for @durationValidation.
  ///
  /// In fr, this message translates to:
  /// **'Entre 1 et 365 jours'**
  String get durationValidation;

  /// No description provided for @addScheduleRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez au moins un horaire'**
  String get addScheduleRequired;

  /// No description provided for @treatmentDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails du traitement'**
  String get treatmentDetails;

  /// No description provided for @adherenceHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique des prises'**
  String get adherenceHistory;

  /// No description provided for @navStatistics.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get navStatistics;

  /// No description provided for @navSettings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get navSettings;

  /// No description provided for @navAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get navAbout;

  /// No description provided for @greeting.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour, {name}'**
  String greeting(Object name);

  /// No description provided for @homeHeroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prenez soin de votre santé'**
  String get homeHeroTitle;

  /// No description provided for @homeHeroDescription.
  ///
  /// In fr, this message translates to:
  /// **'Suivez vos traitements et vos prises quotidiennes en toute simplicité.'**
  String get homeHeroDescription;

  /// No description provided for @dailyTracking.
  ///
  /// In fr, this message translates to:
  /// **'Suivi du jour'**
  String get dailyTracking;

  /// No description provided for @nextDose.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine prise'**
  String get nextDose;

  /// No description provided for @quickAccess.
  ///
  /// In fr, this message translates to:
  /// **'Accès rapide'**
  String get quickAccess;

  /// No description provided for @remaining.
  ///
  /// In fr, this message translates to:
  /// **'Restantes'**
  String get remaining;

  /// No description provided for @scheduledToday.
  ///
  /// In fr, this message translates to:
  /// **'{count} prises programmées aujourd’hui'**
  String scheduledToday(Object count);

  /// No description provided for @noUpcomingDose.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise à venir'**
  String get noUpcomingDose;

  /// No description provided for @today.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui'**
  String get today;

  /// No description provided for @upcoming.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get upcoming;

  /// No description provided for @stockEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Stock épuisé'**
  String get stockEmpty;

  /// No description provided for @stockLow.
  ///
  /// In fr, this message translates to:
  /// **'Stock faible'**
  String get stockLow;

  /// No description provided for @stockAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Stock disponible'**
  String get stockAvailable;

  /// No description provided for @medicationExpired.
  ///
  /// In fr, this message translates to:
  /// **'Médicament périmé'**
  String get medicationExpired;

  /// No description provided for @expirySoon.
  ///
  /// In fr, this message translates to:
  /// **'Péremption proche'**
  String get expirySoon;

  /// No description provided for @expiresToday.
  ///
  /// In fr, this message translates to:
  /// **'Expire aujourd’hui'**
  String get expiresToday;

  /// No description provided for @expiresInDays.
  ///
  /// In fr, this message translates to:
  /// **'Expire dans {days} jours'**
  String expiresInDays(Object days);

  /// No description provided for @expiredSinceDays.
  ///
  /// In fr, this message translates to:
  /// **'Périmé depuis {days} jours'**
  String expiredSinceDays(Object days);

  /// No description provided for @quantityToAdd.
  ///
  /// In fr, this message translates to:
  /// **'Quantité à ajouter'**
  String get quantityToAdd;

  /// No description provided for @stockLabel.
  ///
  /// In fr, this message translates to:
  /// **'Stock :'**
  String get stockLabel;

  /// No description provided for @expiryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Péremption :'**
  String get expiryLabel;

  /// No description provided for @stockManagementTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gestion des médicaments'**
  String get stockManagementTitle;

  /// No description provided for @stockManagementDescription.
  ///
  /// In fr, this message translates to:
  /// **'Gérez vos médicaments et surveillez votre stock.'**
  String get stockManagementDescription;

  /// No description provided for @searchMedication.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un médicament...'**
  String get searchMedication;

  /// No description provided for @totalMedications.
  ///
  /// In fr, this message translates to:
  /// **'Total médicaments'**
  String get totalMedications;

  /// No description provided for @availableStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock disponible'**
  String get availableStock;

  /// No description provided for @lowStockCount.
  ///
  /// In fr, this message translates to:
  /// **'Stock faible'**
  String get lowStockCount;

  /// No description provided for @filterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get filterAll;

  /// No description provided for @filterLowStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock faible'**
  String get filterLowStock;

  /// No description provided for @filterExpiringSoon.
  ///
  /// In fr, this message translates to:
  /// **'Périmés bientôt'**
  String get filterExpiringSoon;

  /// No description provided for @filterExpired.
  ///
  /// In fr, this message translates to:
  /// **'Périmés'**
  String get filterExpired;

  /// No description provided for @noMedicationFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucun médicament trouvé'**
  String get noMedicationFound;

  /// No description provided for @renewTreatment.
  ///
  /// In fr, this message translates to:
  /// **'Renouveler le traitement'**
  String get renewTreatment;

  /// No description provided for @newDurationDays.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle durée (jours)'**
  String get newDurationDays;

  /// No description provided for @confirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirm;

  /// No description provided for @durationRangeError.
  ///
  /// In fr, this message translates to:
  /// **'La durée doit être entre 1 et 365 jours.'**
  String get durationRangeError;

  /// No description provided for @treatmentCreated.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau traitement créé avec succès.'**
  String get treatmentCreated;

  /// No description provided for @confirmStopTreatment.
  ///
  /// In fr, this message translates to:
  /// **'Voulez-vous vraiment arrêter ce traitement ?'**
  String get confirmStopTreatment;

  /// No description provided for @confirmDeleteTreatment.
  ///
  /// In fr, this message translates to:
  /// **'Voulez-vous vraiment supprimer ce traitement ?'**
  String get confirmDeleteTreatment;

  /// No description provided for @renew.
  ///
  /// In fr, this message translates to:
  /// **'Renouveler'**
  String get renew;

  /// No description provided for @seeDetails.
  ///
  /// In fr, this message translates to:
  /// **'Voir les détails'**
  String get seeDetails;

  /// No description provided for @firstTreatmentHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez votre premier traitement pour commencer.'**
  String get firstTreatmentHint;

  /// No description provided for @treatmentTrackingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre suivi de traitement'**
  String get treatmentTrackingTitle;

  /// No description provided for @treatmentTrackingDescription.
  ///
  /// In fr, this message translates to:
  /// **'Consultez et gérez vos traitements facilement.'**
  String get treatmentTrackingDescription;

  /// No description provided for @all.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get all;

  /// No description provided for @activeTreatments.
  ///
  /// In fr, this message translates to:
  /// **'Actifs'**
  String get activeTreatments;

  /// No description provided for @stoppedTreatments.
  ///
  /// In fr, this message translates to:
  /// **'Arrêtés'**
  String get stoppedTreatments;

  /// No description provided for @followDosesDescription.
  ///
  /// In fr, this message translates to:
  /// **'Suivez votre progression et votre observance.'**
  String get followDosesDescription;

  /// No description provided for @generalSummary.
  ///
  /// In fr, this message translates to:
  /// **'Résumé général'**
  String get generalSummary;

  /// No description provided for @performedDoseRate.
  ///
  /// In fr, this message translates to:
  /// **'Taux de prises effectuées'**
  String get performedDoseRate;

  /// No description provided for @adherenceEvolution.
  ///
  /// In fr, this message translates to:
  /// **'Évolution de l’observance'**
  String get adherenceEvolution;

  /// No description provided for @doseDistribution.
  ///
  /// In fr, this message translates to:
  /// **'Répartition des prises'**
  String get doseDistribution;

  /// No description provided for @totalRecordedDoses.
  ///
  /// In fr, this message translates to:
  /// **'Total des prises enregistrées'**
  String get totalRecordedDoses;

  /// No description provided for @additionalInformation.
  ///
  /// In fr, this message translates to:
  /// **'Informations supplémentaires'**
  String get additionalInformation;

  /// No description provided for @addMedicationPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo du médicament'**
  String get addMedicationPhoto;

  /// No description provided for @addStock.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter du stock'**
  String get addStock;

  /// No description provided for @alertThreshold.
  ///
  /// In fr, this message translates to:
  /// **'Seuil d\'alerte'**
  String get alertThreshold;

  /// No description provided for @atTime.
  ///
  /// In fr, this message translates to:
  /// **'à'**
  String get atTime;

  /// No description provided for @chooseDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une date'**
  String get chooseDate;

  /// No description provided for @chooseDoseTimes.
  ///
  /// In fr, this message translates to:
  /// **'Choisir les heures de prise'**
  String get chooseDoseTimes;

  /// No description provided for @createTreatmentDescription.
  ///
  /// In fr, this message translates to:
  /// **'Créer un nouveau traitement'**
  String get createTreatmentDescription;

  /// No description provided for @currentStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock actuel'**
  String get currentStock;

  /// No description provided for @deleteDate.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la date'**
  String get deleteDate;

  /// No description provided for @doseLabel.
  ///
  /// In fr, this message translates to:
  /// **'Dose'**
  String get doseLabel;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @editTreatment.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le traitement'**
  String get editTreatment;

  /// No description provided for @editTreatmentDescription.
  ///
  /// In fr, this message translates to:
  /// **'Modifier les informations du traitement'**
  String get editTreatmentDescription;

  /// No description provided for @enterDosage.
  ///
  /// In fr, this message translates to:
  /// **'Saisir le dosage'**
  String get enterDosage;

  /// No description provided for @enterField.
  ///
  /// In fr, this message translates to:
  /// **'Saisir {champ}'**
  String enterField(String champ);

  /// No description provided for @enterForm.
  ///
  /// In fr, this message translates to:
  /// **'Saisir la forme'**
  String get enterForm;

  /// No description provided for @enterValidNumber.
  ///
  /// In fr, this message translates to:
  /// **'Saisir un nombre valide'**
  String get enterValidNumber;

  /// No description provided for @expiryDate.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'expiration'**
  String get expiryDate;

  /// No description provided for @imageError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur liée à l\'image'**
  String get imageError;

  /// No description provided for @invalidQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité invalide'**
  String get invalidQuantity;

  /// No description provided for @medicationAndDosage.
  ///
  /// In fr, this message translates to:
  /// **'Médicament et dosage'**
  String get medicationAndDosage;

  /// No description provided for @medicationDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails du médicament'**
  String get medicationDetails;

  /// No description provided for @medicationInformation.
  ///
  /// In fr, this message translates to:
  /// **'Informations sur le médicament'**
  String get medicationInformation;

  /// No description provided for @noStockMovement.
  ///
  /// In fr, this message translates to:
  /// **'Aucun mouvement de stock'**
  String get noStockMovement;

  /// No description provided for @notes.
  ///
  /// In fr, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notificationsDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Notifications désactivées'**
  String get notificationsDisabled;

  /// No description provided for @notSpecified.
  ///
  /// In fr, this message translates to:
  /// **'Non spécifié'**
  String get notSpecified;

  /// No description provided for @noUsageHistory.
  ///
  /// In fr, this message translates to:
  /// **'Aucun historique d\'utilisation'**
  String get noUsageHistory;

  /// No description provided for @quantityMustBePositive.
  ///
  /// In fr, this message translates to:
  /// **'La quantité doit être supérieure à zéro'**
  String get quantityMustBePositive;

  /// No description provided for @quantityPerDose.
  ///
  /// In fr, this message translates to:
  /// **'Quantité par prise'**
  String get quantityPerDose;

  /// No description provided for @quantityPerDoseHelper.
  ///
  /// In fr, this message translates to:
  /// **'Quantité à prendre à chaque prise'**
  String get quantityPerDoseHelper;

  /// No description provided for @statisticsDescription.
  ///
  /// In fr, this message translates to:
  /// **'Résumé des statistiques des traitements et des prises'**
  String get statisticsDescription;

  /// No description provided for @statusLabel.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get statusLabel;

  /// No description provided for @stockAddedSuccessfully.
  ///
  /// In fr, this message translates to:
  /// **'Stock ajouté avec succès'**
  String get stockAddedSuccessfully;

  /// No description provided for @stockAddition.
  ///
  /// In fr, this message translates to:
  /// **'Ajout de stock'**
  String get stockAddition;

  /// No description provided for @stockAlertHelper.
  ///
  /// In fr, this message translates to:
  /// **'Une alerte sera envoyée lorsque le stock atteindra ce seuil'**
  String get stockAlertHelper;

  /// No description provided for @stockManagement.
  ///
  /// In fr, this message translates to:
  /// **'Gestion du stock'**
  String get stockManagement;

  /// No description provided for @stockMovementHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique des mouvements de stock'**
  String get stockMovementHistory;

  /// No description provided for @stockRemoval.
  ///
  /// In fr, this message translates to:
  /// **'Retrait de stock'**
  String get stockRemoval;

  /// No description provided for @stockUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité de stock'**
  String get stockUnit;

  /// No description provided for @tapToChoosePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Appuyer pour choisir une photo'**
  String get tapToChoosePhoto;

  /// No description provided for @testNotificationSent.
  ///
  /// In fr, this message translates to:
  /// **'Notification de test envoyée'**
  String get testNotificationSent;

  /// No description provided for @testStockAlert.
  ///
  /// In fr, this message translates to:
  /// **'Tester l\'alerte de stock'**
  String get testStockAlert;

  /// No description provided for @treatmentDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée du traitement'**
  String get treatmentDuration;

  /// No description provided for @unitCapsule.
  ///
  /// In fr, this message translates to:
  /// **'Capsule'**
  String get unitCapsule;

  /// No description provided for @unitDose.
  ///
  /// In fr, this message translates to:
  /// **'Dose'**
  String get unitDose;

  /// No description provided for @unitDrop.
  ///
  /// In fr, this message translates to:
  /// **'Goutte'**
  String get unitDrop;

  /// No description provided for @unitMl.
  ///
  /// In fr, this message translates to:
  /// **'mL'**
  String get unitMl;

  /// No description provided for @unitSachet.
  ///
  /// In fr, this message translates to:
  /// **'Sachet'**
  String get unitSachet;

  /// No description provided for @unitTablet.
  ///
  /// In fr, this message translates to:
  /// **'Comprimé'**
  String get unitTablet;

  /// No description provided for @unitUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité'**
  String get unitUnit;

  /// No description provided for @usageHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique d\'utilisation'**
  String get usageHistory;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
