# Suivi Traitement

Application mobile Flutter de suivi de traitement médicamenteux (sujet n° 2, domaine Santé).

Elle centralise les médicaments et les traitements, planifie les prises, envoie des rappels, surveille le stock, calcule le taux d'observance et produit un rapport PDF.

> L'application est un outil d'organisation. Elle ne prescrit rien et ne remplace pas l'avis d'un médecin ou d'un pharmacien.

## Fonctionnalités

- Inscription, connexion, réinitialisation du mot de passe et profil
- Gestion des médicaments : stock, seuil d'alerte, péremption, photo
- Gestion des traitements : dose, quantité, horaires, durée, moment du repas
- Rappels locaux avec les actions « Pris », « Reporter 10 min » et « Ignorer »
- Calendrier de suivi des prises
- Statistiques et taux d'observance
- Alertes de stock faible
- Export PDF avec choix de la période
- Sauvegarde et restauration
- Français, arabe et anglais ; thèmes clair et sombre
- Espace administrateur

## Captures d'écran

### Accueil
![Écran d'accueil](screenshots/accueil.png)

### Médicaments
![Liste des médicaments](screenshots/medicaments.png)
![Ajout d'un médicament](screenshots/ajout_medicament.png)

### Traitements
![Liste des traitements](screenshots/traitements.png)
![Ajout d'un traitement](screenshots/ajout_traitement.png)

### Suivi des prises
![Calendrier des prises](screenshots/calendrier.png)

### Statistiques
![Statistiques](screenshots/statistiques.png)

## Technologies

| Outil | Rôle |
|---|---|
| Flutter / Dart (SDK ≥ 3.14) | Développement de l'application |
| Riverpod | Gestion de l'état |
| go_router | Navigation |
| SQLite (sqflite) | Base de données locale |
| Supabase | Authentification et copie distante des données |
| flutter_local_notifications, timezone | Rappels |
| fl_chart, table_calendar, pdf | Graphiques, calendrier, rapport PDF |

## Architecture

```
lib/
├── domain/        Modèles et génération des prises
├── data/          Base locale et repositories
├── presentation/  Écrans et providers Riverpod
├── services/      Notifications, synchronisation, PDF, sauvegarde, thème, langue
└── l10n/          Traductions (FR, AR, EN)
```

## Installation

### Prérequis

- Flutter SDK
- Android Studio (SDK Android)
- Un appareil Android ou un émulateur

### Lancer l'application

```bash
git clone https://github.com/wafaeallame-cyber/suivi_traitement
cd suivi_traitement
flutter pub get
flutter run
```

### Générer l'APK

```bash
flutter build apk --release
```

Le fichier se trouve dans `build/app/outputs/flutter-apk/app-release.apk`.

### Installer l'APK sur un téléphone

1. Copier le fichier APK sur le téléphone.
2. L'ouvrir et autoriser l'installation d'applications inconnues.
3. Autoriser les notifications et les alarmes exactes au premier usage.

## Tests

```bash
flutter test
```

## Limites connues

- La synchronisation se fait uniquement de l'appareil vers le serveur.
- L'export PDF et la sauvegarde concernent toute la base locale.
- La base locale n'est pas chiffrée.
- Les tests automatisés sont peu nombreux.

## Équipe (groupe 24)

- Siham Bouzid
- Wafaa Allam
- Imane Arssi
- Yasmine Zaid

Encadrant : Pr. Aissa Kerkour Elmiad

Faculté des Sciences d'Oujda, Université Mohammed Premier, 2026 / 2027
