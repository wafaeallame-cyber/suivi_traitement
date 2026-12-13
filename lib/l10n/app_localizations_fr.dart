// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Suivi Traitement';

  @override
  String get home => 'Accueil';

  @override
  String get medicaments => 'Médicaments';

  @override
  String get traitements => 'Traitements';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Paramètres';

  @override
  String get language => 'Langue';

  @override
  String get notifications => 'Notifications';

  @override
  String get about => 'À propos';

  @override
  String get myProfile => 'Mon profil';

  @override
  String get personalInfo => 'Informations personnelles';

  @override
  String get manageProfile => 'Gérez vos informations de profil';

  @override
  String get firstName => 'Prénom';

  @override
  String get lastName => 'Nom';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get phone => 'Téléphone';

  @override
  String get birthDate => 'Date de naissance';

  @override
  String get gender => 'Sexe';

  @override
  String get female => 'Femme';

  @override
  String get male => 'Homme';

  @override
  String get other => 'Autre';

  @override
  String get saveProfile => 'Enregistrer le profil';

  @override
  String get saving => 'Enregistrement...';

  @override
  String get profileSaved => 'Profil enregistré avec succès.';

  @override
  String get profileSaveError => 'Erreur lors de l’enregistrement.';

  @override
  String get chooseLanguage => 'Choisir la langue';

  @override
  String get manageReminders => 'Gérer les rappels';

  @override
  String get appInformation => 'Informations sur l’application';

  @override
  String get close => 'Fermer';

  @override
  String get notificationSettings => 'Paramètres des notifications';

  @override
  String get enableNotifications => 'Activer les notifications';

  @override
  String get notificationDescription =>
      'Recevez des rappels pour ne pas oublier vos médicaments.';

  @override
  String get aboutDescription =>
      'Une application pour organiser et suivre vos médicaments et traitements.';

  @override
  String get version => 'Version';

  @override
  String get developer => 'Développé dans le cadre d’un projet universitaire';

  @override
  String get choosePhoto => 'Choisir une photo';

  @override
  String get cancel => 'Annuler';

  @override
  String get logout => 'Déconnexion';

  @override
  String get logoutConfirmation => 'Voulez-vous vraiment vous déconnecter ?';

  @override
  String get showMenu => 'Afficher le menu';

  @override
  String get hideMenu => 'Masquer le menu';

  @override
  String get statistics => 'Statistiques';

  @override
  String get medicationTracking => 'Suivi des prises';

  @override
  String get myMedications => 'Mes médicaments';

  @override
  String get myTreatments => 'Mes traitements';

  @override
  String get deleteQuestion => 'Supprimer ?';

  @override
  String deleteMedicationQuestion(Object name) {
    return 'Supprimer $name ?';
  }

  @override
  String get delete => 'Supprimer';

  @override
  String get noMedication => 'Aucun médicament';

  @override
  String get noTreatment => 'Aucun traitement';

  @override
  String get error => 'Erreur';

  @override
  String get stopped => 'Arrêté';

  @override
  String get completed => 'Terminé';

  @override
  String get inProgress => 'En cours';

  @override
  String get stop => 'Arrêter';

  @override
  String get allTreatments => 'Tous les traitements';

  @override
  String get medication => 'Médicament';

  @override
  String get dose => 'Dose';

  @override
  String get duration => 'Durée';

  @override
  String get days => 'jours';

  @override
  String get start => 'Début';

  @override
  String get status => 'Statut';

  @override
  String get active => 'Actif';

  @override
  String get takenDoses => 'Prises effectuées';

  @override
  String get missedDoses => 'Prises oubliées';

  @override
  String get noRecordedDose => 'Aucune prise enregistrée';

  @override
  String get globalAdherenceRate => 'Taux d’observance global';

  @override
  String get adherenceRate => 'Taux d’observance';

  @override
  String get doseHistory => 'Historique des prises';

  @override
  String get date => 'Date';

  @override
  String get scheduledTime => 'Heure prévue';

  @override
  String get actualDoseTime => 'Heure réelle de prise';

  @override
  String get pending => 'En attente';

  @override
  String get doseTaken => 'Prise effectuée';

  @override
  String get missed => 'Oubliée';

  @override
  String get postponed => 'Reportée';

  @override
  String get noDoseToday => 'Aucune prise ce jour';

  @override
  String get dosesOf => 'Prises du';

  @override
  String get taken => 'Effectuée';

  @override
  String get day => 'Jour';

  @override
  String get week => 'Semaine';

  @override
  String get month => 'Mois';

  @override
  String get dailySevenDays => 'Journalier - 7 jours';

  @override
  String get weeklyFourWeeks => 'Hebdomadaire - 4 semaines';

  @override
  String get monthlySixMonths => 'Mensuel - 6 mois';

  @override
  String get adherenceCharts => 'Graphiques d’observance';

  @override
  String get performed => 'Effectuées';

  @override
  String get forgotten => 'Oubliées';

  @override
  String get day6 => 'J-6';

  @override
  String get day5 => 'J-5';

  @override
  String get day4 => 'J-4';

  @override
  String get day3 => 'J-3';

  @override
  String get day2 => 'J-2';

  @override
  String get yesterday => 'Hier';

  @override
  String get todayShort => 'Auj.';

  @override
  String get week3 => 'S-3';

  @override
  String get week2 => 'S-2';

  @override
  String get week1 => 'S-1';

  @override
  String get thisWeek => 'Cette';

  @override
  String get month5 => 'M-5';

  @override
  String get month4 => 'M-4';

  @override
  String get month3 => 'M-3';

  @override
  String get month2 => 'M-2';

  @override
  String get month1 => 'M-1';

  @override
  String get thisMonth => 'Ce mois';

  @override
  String get editMedication => 'Modifier le médicament';

  @override
  String get newMedication => 'Nouveau médicament';

  @override
  String get name => 'Nom';

  @override
  String get nameRequired => 'Nom obligatoire';

  @override
  String get form => 'Forme (comprimé, sirop...)';

  @override
  String get dosage => 'Dosage (ex : 500 mg)';

  @override
  String get save => 'Enregistrer';

  @override
  String get newTreatment => 'Nouveau traitement';

  @override
  String get addMedicationFirst => 'Ajoutez d\'abord un médicament';

  @override
  String get chooseMedication => 'Choisissez un médicament';

  @override
  String get doseExample => 'Dose (ex : 1 comprimé)';

  @override
  String get doseRequired => 'Dose obligatoire';

  @override
  String get doseSchedule => 'Horaires de prise';

  @override
  String get add => 'Ajouter';

  @override
  String get meal => 'Repas';

  @override
  String get before => 'Avant';

  @override
  String get after => 'Après';

  @override
  String get anytime => 'Peu importe';

  @override
  String get startDate => 'Début';

  @override
  String get durationDays => 'Durée (jours)';

  @override
  String get durationValidation => 'Entre 1 et 365 jours';

  @override
  String get addScheduleRequired => 'Ajoutez au moins un horaire';

  @override
  String get treatmentDetails => 'Détails du traitement';

  @override
  String get adherenceHistory => 'Historique des prises';

  @override
  String get navStatistics => 'Statistiques';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get navAbout => 'À propos';

  @override
  String greeting(Object name) {
    return 'Bonjour, $name';
  }

  @override
  String get homeHeroTitle => 'Prenez soin de votre santé';

  @override
  String get homeHeroDescription =>
      'Suivez vos traitements et vos prises quotidiennes en toute simplicité.';

  @override
  String get dailyTracking => 'Suivi du jour';

  @override
  String get nextDose => 'Prochaine prise';

  @override
  String get quickAccess => 'Accès rapide';

  @override
  String get remaining => 'Restantes';

  @override
  String scheduledToday(Object count) {
    return '$count prises programmées aujourd’hui';
  }

  @override
  String get noUpcomingDose => 'Aucune prise à venir';

  @override
  String get today => 'Aujourd’hui';

  @override
  String get upcoming => 'À venir';

  @override
  String get stockEmpty => 'Stock épuisé';

  @override
  String get stockLow => 'Stock faible';

  @override
  String get stockAvailable => 'Stock disponible';

  @override
  String get medicationExpired => 'Médicament périmé';

  @override
  String get expirySoon => 'Péremption proche';

  @override
  String get expiresToday => 'Expire aujourd’hui';

  @override
  String expiresInDays(Object days) {
    return 'Expire dans $days jours';
  }

  @override
  String expiredSinceDays(Object days) {
    return 'Périmé depuis $days jours';
  }

  @override
  String get quantityToAdd => 'Quantité à ajouter';

  @override
  String get stockLabel => 'Stock :';

  @override
  String get expiryLabel => 'Péremption :';

  @override
  String get stockManagementTitle => 'Gestion des médicaments';

  @override
  String get stockManagementDescription =>
      'Gérez vos médicaments et surveillez votre stock.';

  @override
  String get searchMedication => 'Rechercher un médicament...';

  @override
  String get totalMedications => 'Total médicaments';

  @override
  String get availableStock => 'Stock disponible';

  @override
  String get lowStockCount => 'Stock faible';

  @override
  String get filterAll => 'Tous';

  @override
  String get filterLowStock => 'Stock faible';

  @override
  String get filterExpiringSoon => 'Périmés bientôt';

  @override
  String get filterExpired => 'Périmés';

  @override
  String get noMedicationFound => 'Aucun médicament trouvé';

  @override
  String get renewTreatment => 'Renouveler le traitement';

  @override
  String get newDurationDays => 'Nouvelle durée (jours)';

  @override
  String get confirm => 'Confirmer';

  @override
  String get durationRangeError => 'La durée doit être entre 1 et 365 jours.';

  @override
  String get treatmentCreated => 'Nouveau traitement créé avec succès.';

  @override
  String get confirmStopTreatment =>
      'Voulez-vous vraiment arrêter ce traitement ?';

  @override
  String get confirmDeleteTreatment =>
      'Voulez-vous vraiment supprimer ce traitement ?';

  @override
  String get renew => 'Renouveler';

  @override
  String get seeDetails => 'Voir les détails';

  @override
  String get firstTreatmentHint =>
      'Ajoutez votre premier traitement pour commencer.';

  @override
  String get treatmentTrackingTitle => 'Votre suivi de traitement';

  @override
  String get treatmentTrackingDescription =>
      'Consultez et gérez vos traitements facilement.';

  @override
  String get all => 'Tous';

  @override
  String get activeTreatments => 'Actifs';

  @override
  String get stoppedTreatments => 'Arrêtés';

  @override
  String get followDosesDescription =>
      'Suivez votre progression et votre observance.';

  @override
  String get generalSummary => 'Résumé général';

  @override
  String get performedDoseRate => 'Taux de prises effectuées';

  @override
  String get adherenceEvolution => 'Évolution de l’observance';

  @override
  String get doseDistribution => 'Répartition des prises';

  @override
  String get totalRecordedDoses => 'Total des prises enregistrées';

  @override
  String get additionalInformation => 'Informations supplémentaires';

  @override
  String get addMedicationPhoto => 'Ajouter une photo du médicament';

  @override
  String get addStock => 'Ajouter du stock';

  @override
  String get alertThreshold => 'Seuil d\'alerte';

  @override
  String get atTime => 'à';

  @override
  String get chooseDate => 'Choisir une date';

  @override
  String get chooseDoseTimes => 'Choisir les heures de prise';

  @override
  String get createTreatmentDescription => 'Créer un nouveau traitement';

  @override
  String get currentStock => 'Stock actuel';

  @override
  String get deleteDate => 'Supprimer la date';

  @override
  String get doseLabel => 'Dose';

  @override
  String get edit => 'Modifier';

  @override
  String get editTreatment => 'Modifier le traitement';

  @override
  String get editTreatmentDescription =>
      'Modifier les informations du traitement';

  @override
  String get enterDosage => 'Saisir le dosage';

  @override
  String enterField(String champ) {
    return 'Saisir $champ';
  }

  @override
  String get enterForm => 'Saisir la forme';

  @override
  String get enterValidNumber => 'Saisir un nombre valide';

  @override
  String get expiryDate => 'Date d\'expiration';

  @override
  String get imageError => 'Erreur liée à l\'image';

  @override
  String get invalidQuantity => 'Quantité invalide';

  @override
  String get medicationAndDosage => 'Médicament et dosage';

  @override
  String get medicationDetails => 'Détails du médicament';

  @override
  String get medicationInformation => 'Informations sur le médicament';

  @override
  String get noStockMovement => 'Aucun mouvement de stock';

  @override
  String get notes => 'Notes';

  @override
  String get notificationsDisabled => 'Notifications désactivées';

  @override
  String get notSpecified => 'Non spécifié';

  @override
  String get noUsageHistory => 'Aucun historique d\'utilisation';

  @override
  String get quantityMustBePositive =>
      'La quantité doit être supérieure à zéro';

  @override
  String get quantityPerDose => 'Quantité par prise';

  @override
  String get quantityPerDoseHelper => 'Quantité à prendre à chaque prise';

  @override
  String get statisticsDescription =>
      'Résumé des statistiques des traitements et des prises';

  @override
  String get statusLabel => 'Statut';

  @override
  String get stockAddedSuccessfully => 'Stock ajouté avec succès';

  @override
  String get stockAddition => 'Ajout de stock';

  @override
  String get stockAlertHelper =>
      'Une alerte sera envoyée lorsque le stock atteindra ce seuil';

  @override
  String get stockManagement => 'Gestion du stock';

  @override
  String get stockMovementHistory => 'Historique des mouvements de stock';

  @override
  String get stockRemoval => 'Retrait de stock';

  @override
  String get stockUnit => 'Unité de stock';

  @override
  String get tapToChoosePhoto => 'Appuyer pour choisir une photo';

  @override
  String get testNotificationSent => 'Notification de test envoyée';

  @override
  String get testStockAlert => 'Tester l\'alerte de stock';

  @override
  String get treatmentDuration => 'Durée du traitement';

  @override
  String get unitCapsule => 'Capsule';

  @override
  String get unitDose => 'Dose';

  @override
  String get unitDrop => 'Goutte';

  @override
  String get unitMl => 'mL';

  @override
  String get unitSachet => 'Sachet';

  @override
  String get unitTablet => 'Comprimé';

  @override
  String get unitUnit => 'Unité';

  @override
  String get usageHistory => 'Historique d\'utilisation';
}
