# Rapport Complet du Projet — EssamApp (Bibliothèque)

Ce rapport présente une description détaillée de l'application **EssamApp**, une solution mobile moderne de gestion de bibliothèque développée avec **Flutter**.

---

## 1. Vue d'Ensemble du Projet
**EssamApp** est conçue pour offrir une expérience utilisateur premium, alliant esthétique moderne (**Glassmorphism**) et fonctionnalités robustes de gestion de données. L'application permet de gérer une collection de livres avec deux modes d'accès distincts : **Client** et **Bibliothécaire**.

### Caractéristiques Principales :
- **Design de pointe** : Utilisation de dégradés animés, d'effets de flou (Frosted Glass) et de particules flottantes.
- **Thèmes Adaptatifs** : Passage fluide entre un mode clair (Pastel/Rose) et un mode sombre (Glow/Violet) avec changement automatique de polices.
- **Gestion Complète (CRUD)** : Ajout, modification, suppression et consultation détaillée de livres.
- **Persistance locale** : Sauvegarde permanente des données sur l'appareil.

---

## 2. Architecture Technique

### Pile Technologique
- **Framework** : Flutter (Canal Stable).
- **Langage** : Dart.
- **Gestion d'État** : `StatefulWidget` pour une réactivité immédiate et performante.
- **Persistance** : `shared_preferences` (stockage NoSQL léger).
- **Design** : `Material 3` personnalisé avec des filtres graphiques `BackdropFilter`.

### Structure des Fichiers
```text
lib/
├── main.dart          # Initialisation, configuration des thèmes et routage.
├── models/
│   └── book.dart      # Modèle de données (classe Book).
├── screens/
│   ├── login_screen.dart     # Portail d'authentification et choix de rôle.
│   ├── home_screen.dart      # Hub central (Grille/Liste, Filtres).
│   ├── add_book_screen.dart  # Formulaire dynamique avec aperçu live.
│   ├── book_details.dart     # Vue détaillée et actions rapides.
│   ├── favorites_screen.dart # Gestion des coups de cœur.
│   ├── settings_screen.dart  # Préférences (Thème, Affichage).
│   └── about_screen.dart     # Informations développeur (Micka Ramananjatovo).
└── utils/
    └── app_theme.dart # Système de design centralisé (thèmes dynamiques).
```

---

## 3. Fonctionnement des Modules Clés

### A. Authentification et Rôles
Le projet implémente une logique de restriction basée sur le mot de passe :
- **Client** : Accès en lecture seule (recherche, favoris, réglages).
- **Bibliothécaire** (Pass: `admin123`) : Déverrouille les fonctions d'édition (Ajouter, Modifier, Supprimer).

### B. Gestion des Données (Modèle Book)
Chaque livre est une instance de la classe `Book` contenant :
- Identifiant unique, Titre, Auteur, Catégorie, Année, Résumé, URL d'image, Statut Favori.
Les données sont converties en format **JSON** pour être enregistrées dans la mémoire du téléphone via le plugin `shared_preferences`.

### C. Système de Thèmes Dynamiques (`AppTheme`)
Une architecture innovante a été mise en place dans `app_theme.dart` :
- **Mode Sombre** : Utilise la police **Poppins**, des couleurs néon (Violet/Teal) et un design "Cyberpunk".
- **Mode Clair** : Utilise la police **Nunito**, des couleurs pastel (Lavande/Rose) et un design "Soft UI".
Toutes les vues consomment les couleurs via `AppTheme.of(context)`, assurant une cohérence parfaite lors du basculement.

---

## 4. Fonctionnalités de Recherche et Filtrage
L'application propose un système de filtrage multicritères :
1. **Texte** : Recherche en temps réel dans le titre ou le nom de l'auteur.
2. **Catégorie** : Filtrage par chips (Fiction, Science, Histoire, etc.).
3. **Affichage** : Basculement instantané entre Vue Grille (centrée sur les couvertures) et Vue Liste (centrée sur les textes).

---

## 5. Détails du Développeur
Le projet intègre une section "À Propos" valorisant les compétences de :
- **Nom** : Micka Ramananjatovo.
- **Statut** : Étudiant L3 Informatique — Parcours Génie Logiciel.
- **Contact** : 032 43 900 61.

---

## Conclusion
EssamApp n'est pas seulement un outil de gestion, c'est une démonstration de savoir-faire en design d'interface (UI) et en expérience utilisateur (UX) sur mobile. Elle offre une base solide et évolutive pour toute application de gestion de catalogue complexe.
