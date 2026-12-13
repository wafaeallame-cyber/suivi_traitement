# Suivi Traitement

Application Flutter pour organiser les médicaments et traitements, suivre les
prises, gérer les stocks et recevoir des rappels. L'interface est disponible en
français, anglais et arabe, avec thèmes clair et sombre.

## Vérification et lancement

Prérequis : Flutter installé et accès au projet Supabase configuré dans
`lib/main.dart`.

```shell
flutter pub get
flutter analyze
flutter test
flutter run
```

## Fonctionnalités

- Comptes utilisateurs et accès administrateur via Supabase Auth.
- Gestion des médicaments, traitements, prises planifiées et stocks.
- Rappels locaux, historique, statistiques, export et sauvegarde/restauration.
- Stockage SQLite local et synchronisation des données avec Supabase.

## Sécurité avant déploiement

Les contrôles d'accès de l'interface ne remplacent pas les règles côté serveur.
Activez et vérifiez les politiques Row Level Security (RLS) sur chaque table et
fonction Supabase, en limitant les données au compte authentifié. La base SQLite
locale et les fichiers de sauvegarde ne sont pas chiffrés par cette version :
protégez l'appareil et évitez de partager des sauvegardes non fiables. Ne placez
jamais de clé `service_role` dans l'application cliente.
