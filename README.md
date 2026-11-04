# Bibliothèque numérique — EssamApp

EssamApp est une application Flutter de gestion et de consultation d’une collection de livres. Elle propose une interface en français, la recherche et le filtrage du catalogue, les favoris, ainsi que l’ajout et la modification des fiches de livres. Les données et préférences sont enregistrées localement sur l’appareil.

## Fonctionnalités

- Parcourir le catalogue en vue grille ou liste.
- Rechercher un livre par titre ou auteur et filtrer par catégorie.
- Consulter les détails d’un livre : auteur, catégorie, année, résumé et couverture (si une URL d’image est renseignée).
- Ajouter, modifier et supprimer des livres depuis l’interface.
- Marquer des livres comme favoris et retrouver la liste des favoris.
- Choisir entre les thèmes clair et sombre.
- Essayer deux modes de connexion de démonstration : Client et Bibliothécaire.

> **À savoir — démonstration uniquement :** le mot de passe Bibliothécaire `admin123` est inscrit directement dans le code. Cette connexion ne constitue pas un mécanisme d’authentification sécurisé. L’application n’a pas de serveur ni de base de données distante : les livres et préférences restent stockés localement. Ne l’utilisez pas pour protéger des données sensibles ou contrôler des droits réels.

## Technologies

- **Flutter** et **Dart** (SDK Dart déclaré : `>=3.0.0 <4.0.0`).
- **Material 3** pour les composants d’interface.
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) pour la persistance locale.
- [`google_fonts`](https://pub.dev/packages/google_fonts) pour les polices Nunito et Poppins.

## Organisation du dépôt

Le code de l’application se trouve dans `essamapp/` ; exécutez les commandes Flutter depuis ce dossier.

```text
.
├── README.md
├── rapport.docx             # Rapport de projet
└── essamapp/
    ├── lib/
    │   ├── main.dart        # Initialisation, thèmes et écran de connexion
    │   ├── models/          # Modèle Book et conversion des données
    │   ├── screens/         # Accueil, connexion, livres, favoris, réglages, à propos
    │   └── utils/           # Couleurs et styles partagés des thèmes
    ├── assets/images/       # Logo et image du développeur
    ├── test/                # Tests Flutter
    ├── pubspec.yaml         # Dépendances et configuration Flutter
    ├── android/             # Projet natif Android
    ├── ios/                 # Projet natif iOS
    ├── linux/               # Projet natif Linux
    ├── macos/               # Projet natif macOS
    ├── web/                 # Application web
    └── windows/             # Projet natif Windows
```

### Données et fonctionnement

`lib/main.dart` restaure le thème choisi, puis affiche l’écran de connexion. `HomeScreen` charge les livres depuis `SharedPreferences` (ou initialise un catalogue d’exemple lors du premier lancement), gère la recherche, les catégories et les favoris, puis enregistre les changements sous la clé `books`. Le modèle `Book` contient notamment le titre, l’auteur, la catégorie, l’année, le résumé, l’URL d’image et l’état favori.

Les couvertures fournies par URL nécessitent une connexion Internet. Le reste du catalogue est conservé sur l’appareil et n’est pas synchronisé entre plusieurs appareils.

## Prérequis

- Flutter installé, avec le SDK Dart fourni par Flutter.
- Un appareil ou émulateur configuré pour la plateforme visée. Pour compiler iOS ou macOS, un environnement macOS avec Xcode est nécessaire.

Vérifiez votre installation avec `flutter doctor`.

## Installation et démarrage

Depuis la racine du dépôt :

```bash
cd essamapp
flutter pub get
flutter run
```

Pour choisir une cible quand plusieurs appareils sont disponibles :

```bash
flutter devices
flutter run -d <device-id>
```

Dans l’écran de connexion, choisissez **Client** pour ouvrir la bibliothèque, ou **Bibliothécaire** puis utilisez le mot de passe de démonstration `admin123`.

## Tests et analyse

Depuis `essamapp/` :

```bash
flutter test
flutter analyze
```

Le dépôt contient un test widget de base qui vérifie que l’application s’affiche et présente une `AppBar`.

## Build

Les commandes suivantes sont à lancer depuis `essamapp/` et nécessitent les outils de la plateforme ciblée :

```bash
flutter build apk       # Android
flutter build web       # Web
flutter build windows   # Windows
flutter build linux     # Linux
flutter build macos     # macOS
flutter build ios       # iOS (sur macOS avec Xcode)
```

## État du projet

Le dépôt contient les projets Flutter pour Android, iOS, Linux, macOS, Web et Windows. La configuration de publication/signature de production n’est pas fournie ; par exemple, la configuration Android indique encore une signature de débogage pour le build release. Vérifiez et adaptez la configuration de la plateforme avant toute distribution.
