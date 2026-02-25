# Changelog

Toutes les modifications notables de ce projet seront documentées dans ce fichier.

Le format est basé sur [Keep a Changelog](https://keepachangelog.com/fr/1.0.0/),
et ce projet adhère au [Semantic Versioning](https://semver.org/lang/fr/).

## [1.0.0] - 2024-02-25

### Ajouté
- 🏠 **Gestion complète des biens immobiliers**
  - Ajout, modification, suppression de biens
  - Support de 6 types de biens (appartement, maison, studio, commercial, parking, autre)
  - Informations détaillées (surface, pièces, DPE, consommation énergétique)
  - Vue détaillée par bien avec statistiques

- 👥 **Gestion des locataires**
  - Profils complets avec coordonnées
  - Association aux biens
  - Gestion des baux (dates, loyer, charges, dépôt)
  - Statut actif/inactif
  - Jour de paiement personnalisable

- 💰 **Système de paiements**
  - Création et suivi des paiements
  - 4 statuts (En attente, Payé, En retard, Annulé)
  - Calcul automatique des retards
  - 5 modes de paiement (virement, chèque, espèces, carte, autre)
  - Tableau de bord avec 3 onglets
  - Totaux en temps réel

- 📄 **Génération de quittances PDF**
  - Création automatique de quittances professionnelles
  - Format PDF conforme
  - Partage direct (email, WhatsApp, etc.)
  - Impression possible
  - Informations complètes (bailleur, locataire, bien, montants)

- 💸 **Gestion des charges**
  - 9 catégories de dépenses
  - Scan de factures via appareil photo
  - Marquage déductible/refacturable
  - Statistiques et totaux
  - Historique complet

- 📊 **Indexation des loyers**
  - Calcul automatique selon IRL France
  - Indices 2018-2024 intégrés
  - Simulation de révision
  - Vérification d'éligibilité
  - Conformité légale

- 🌱 **Bilan énergétique et carbone**
  - Suivi des consommations (électricité, gaz, eau, chauffage)
  - Calcul de l'empreinte carbone
  - Estimation du DPE (A à G)
  - Score d'efficacité énergétique
  - Recommandations d'amélioration
  - Estimation coût de rénovation

- 📱 **Interface utilisateur**
  - Navigation par onglets (5 sections)
  - Tableau de bord avec statistiques
  - Design Material 3
  - Thème vert
  - Pull-to-refresh
  - Formulaires complets

- 💾 **Base de données**
  - SQLite local
  - 5 tables avec relations
  - CRUD complet
  - Pas de connexion internet requise

- 🏗️ **Architecture**
  - Pattern Provider
  - Code modulaire
  - Services réutilisables
  - Gestion d'erreurs

### Technique
- Flutter 3.0+
- Dart 3.0+
- Provider pour state management
- SQLite pour persistance
- PDF generation
- Image picker pour scan
- Charts pour visualisations

### Documentation
- README complet avec guide d'utilisation
- FEATURES.md détaillant toutes les fonctionnalités
- CHANGELOG.md pour suivi des versions
- Commentaires dans le code
- Architecture documentée

### Sécurité
- Stockage local uniquement
- Aucune donnée cloud par défaut
- Conformité RGPD
- Confidentialité totale

## [Non publié]

### Prévu pour v1.1
- Export Excel/CSV
- Graphiques de revenus
- Notifications push
- Multi-devises
- Thème sombre
- Recherche avancée

### Prévu pour v1.2
- Synchronisation cloud optionnelle
- Application web
- Envoi automatique emails
- Templates personnalisables
- Multi-langues

### Prévu pour v2.0
- IA prédictive
- Marketplace services
- API pour comptables
- Signature électronique
- États des lieux

---

## Format des versions

### [X.Y.Z] - AAAA-MM-JJ

#### Ajouté
- Nouvelles fonctionnalités

#### Modifié
- Changements dans les fonctionnalités existantes

#### Déprécié
- Fonctionnalités bientôt supprimées

#### Supprimé
- Fonctionnalités supprimées

#### Corrigé
- Corrections de bugs

#### Sécurité
- Correctifs de sécurité
