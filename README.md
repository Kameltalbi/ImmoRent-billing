# ImmoRent - Gestion Locative Intelligente 🏠

**ImmoRent** est une application Flutter complète pour les propriétaires bailleurs (particuliers ou petites SCI) qui automatise la gestion administrative et financière de leurs biens immobiliers.

## 🎯 Concept

Une solution tout-en-un pour gérer vos locations immobilières avec :
- **Automatisation** : Génération automatique des quittances de loyer
- **Suivi financier** : Dashboard en temps réel des paiements et charges
- **Conformité** : Respect des réglementations locatives
- **Impact environnemental** : Calcul de l'empreinte carbone (Scope 3)

## ✨ Fonctionnalités Principales

### 📋 Gestion des Biens
- Enregistrement de vos propriétés (appartements, maisons, commerces, etc.)
- Informations détaillées : surface, nombre de pièces, adresse
- Suivi du DPE (Diagnostic de Performance Énergétique)
- Historique complet par bien

### 👥 Gestion des Locataires
- Profils complets des locataires
- Contrats de location avec dates de début/fin
- Montants des loyers et charges
- Gestion des dépôts de garantie
- Statut actif/inactif

### 💰 Gestion des Paiements
- Tableau de bord des paiements (en attente, en retard, payés)
- Calcul automatique des échéances
- Alertes pour les retards de paiement
- Historique des transactions
- Modes de paiement multiples (virement, chèque, espèces, carte)

### 📄 Génération de Quittances
- Création automatique de quittances de loyer au format PDF
- Design professionnel et conforme
- Envoi par email ou partage direct
- Archivage automatique
- Personnalisation avec vos informations

### 💸 Gestion des Charges
- Enregistrement de toutes les dépenses
- Catégorisation (entretien, réparations, assurance, taxes, etc.)
- Scan de factures via l'appareil photo
- Marquage des charges déductibles fiscalement
- Charges refacturables aux locataires
- Statistiques et totaux

### 📊 Indexation des Loyers
- Calcul automatique de la révision annuelle
- Indices IRL (Indice de Référence des Loyers) intégrés
- Simulation de l'augmentation
- Respect de la législation française
- Historique des révisions

### 🌱 Bilan Énergétique & Carbone
- Suivi des consommations (électricité, gaz, eau)
- Calcul de l'empreinte carbone du logement
- Estimation du DPE
- Recommandations d'amélioration
- Score d'efficacité énergétique
- Estimation des coûts de rénovation

## 🏗️ Architecture Technique

### Structure du Projet

```
lib/
├── main.dart                          # Point d'entrée de l'application
├── models/                            # Modèles de données
│   ├── property.dart                  # Modèle Bien immobilier
│   ├── tenant.dart                    # Modèle Locataire
│   ├── payment.dart                   # Modèle Paiement
│   ├── expense.dart                   # Modèle Charge/Dépense
│   └── energy_consumption.dart        # Modèle Consommation énergétique
├── providers/                         # State Management (Provider)
│   ├── property_provider.dart
│   ├── tenant_provider.dart
│   ├── payment_provider.dart
│   └── expense_provider.dart
├── services/                          # Services métier
│   ├── database_service.dart          # SQLite
│   ├── pdf_service.dart               # Génération PDF
│   ├── rent_indexation_service.dart   # Calcul révision loyers
│   └── carbon_footprint_service.dart  # Calcul empreinte carbone
└── screens/                           # Interfaces utilisateur
    ├── home_screen.dart
    ├── dashboard_screen.dart
    ├── properties_screen.dart
    ├── property_detail_screen.dart
    ├── tenants_screen.dart
    ├── payments_screen.dart
    └── expenses_screen.dart
```

### Technologies Utilisées

- **Flutter 3.0+** : Framework multiplateforme
- **Provider** : Gestion d'état
- **SQLite** : Base de données locale
- **PDF** : Génération de documents
- **Image Picker** : Scan de documents
- **Charts** : Visualisation de données

## 🚀 Installation

### Prérequis

- Flutter SDK 3.0 ou supérieur
- Dart 3.0 ou supérieur
- Android Studio / Xcode (pour émulateurs)

### Étapes d'installation

1. **Cloner le projet**
```bash
cd ImmoRent-Billing
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Lancer l'application**
```bash
# Sur émulateur/simulateur
flutter run

# Sur appareil physique
flutter run -d <device_id>
```

4. **Build pour production**
```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## 📱 Utilisation

### Premier lancement

1. **Ajouter un bien immobilier**
   - Allez dans l'onglet "Biens"
   - Cliquez sur "Ajouter un bien"
   - Remplissez les informations (nom, adresse, surface, etc.)

2. **Ajouter un locataire**
   - Allez dans l'onglet "Locataires"
   - Cliquez sur "Ajouter un locataire"
   - Sélectionnez le bien loué
   - Renseignez les informations du locataire et du bail

3. **Créer un paiement**
   - Allez dans l'onglet "Paiements"
   - Cliquez sur "Nouveau paiement"
   - Les montants sont pré-remplis selon le locataire

4. **Générer une quittance**
   - Marquez un paiement comme "Payé"
   - Cliquez sur "Générer quittance"
   - Partagez ou imprimez le PDF

### Fonctionnalités avancées

#### Révision de loyer
```dart
// Le service calcule automatiquement l'augmentation selon l'IRL
final revision = RentIndexationService.calculateRentRevision(
  currentRent: 800.0,
  leaseStartDate: DateTime(2022, 1, 1),
  revisionDate: DateTime(2024, 1, 1),
);
// Résultat : nouveau loyer, augmentation, pourcentage
```

#### Calcul empreinte carbone
```dart
// Calcul automatique basé sur les consommations
final footprint = CarbonFootprintService.calculatePropertyFootprint(
  property: myProperty,
  consumptions: energyConsumptions,
);
// Résultat : DPE, émissions totales, recommandations
```

## 🌍 Conformité Internationale

L'application est conçue pour s'adapter aux différentes législations :
- **France** : IRL, loi Alur, DPE
- **Extensible** : Ajout facile d'autres pays et indices

## 💡 Cas d'Usage

### Pour un particulier
- Gérer 1 à 5 biens en location
- Automatiser les quittances mensuelles
- Suivre les paiements et relancer les retards
- Préparer sa déclaration fiscale

### Pour une petite SCI
- Gérer un portefeuille de biens
- Centraliser toutes les informations
- Générer des rapports financiers
- Suivre l'impact environnemental

## 🔐 Sécurité & Données

- **Stockage local** : Toutes les données sont sur l'appareil (SQLite)
- **Pas de cloud** : Aucune donnée n'est envoyée sur internet
- **Confidentialité** : Vos informations restent privées
- **Backup** : Possibilité d'export des données

## 🎨 Design & UX

- **Material Design 3** : Interface moderne et intuitive
- **Thème vert** : Couleurs rappelant l'immobilier et l'écologie
- **Navigation fluide** : Bottom navigation bar
- **Responsive** : Adapté aux différentes tailles d'écran

## 📈 Roadmap

### Version 1.1 (À venir)
- [ ] Export Excel des données
- [ ] Graphiques de revenus mensuels
- [ ] Notifications push pour les échéances
- [ ] Multi-devises

### Version 1.2
- [ ] Synchronisation cloud (optionnelle)
- [ ] Application web
- [ ] Envoi automatique des quittances par email
- [ ] Intégration WhatsApp

### Version 2.0
- [ ] IA pour prédiction des impayés
- [ ] Recommandations de rénovation énergétique
- [ ] Marketplace de services (artisans, assurances)
- [ ] API pour comptables

## 🤝 Contribution

Les contributions sont les bienvenues ! Pour contribuer :

1. Fork le projet
2. Créez une branche (`git checkout -b feature/AmazingFeature`)
3. Committez vos changements (`git commit -m 'Add AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrez une Pull Request

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier `LICENSE` pour plus de détails.

## 👨‍💻 Auteur

**Kamel Talbi** - Expert IFC & Développeur

- Spécialiste en conformité financière et carbone
- Créateur de la Business Suite (5 applications)

## 🌟 La Business Suite Complète

ImmoRent fait partie d'un écosystème de 5 applications :

1. **Carboscan** - Bilan carbone complet pour PME
2. **Factu-Sign** - Factures pro, devis et signatures
3. **BudgetMaster** - Trésorerie globale et prévisionnel
4. **EcoMile** - Frais kilométriques financiers et CO2
5. **ImmoRent** - Gestion locative et quittances ⭐

Chaque application peut fonctionner indépendamment ou en synergie avec les autres.

## 📞 Support

Pour toute question ou problème :
- Ouvrez une issue sur GitHub
- Email : support@immorent.app

## 🙏 Remerciements

- Flutter Team pour le framework
- Communauté open-source
- Tous les contributeurs

---

**ImmoRent** - Simplifiez votre gestion locative 🏠💚
