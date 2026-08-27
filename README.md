# Prépa Mont Blanc

Application iOS native (SwiftUI + SwiftData), 100% locale, pour suivre une préparation
personnelle à l'ascension du Mont Blanc sur 12 à 18 mois : programme d'entraînement
périodisé, rappels de compléments, suivi d'hydratation et quêtes bonus gamifiées.

Aucun backend, aucune donnée envoyée en ligne : tout est stocké sur l'appareil via
SwiftData, et les notifications sont locales (`UserNotifications`).

## Ouvrir le projet dans Xcode

Ce dossier contient le code source complet mais pas de `.xcodeproj` binaire (ça se
corrompt facilement hors de Xcode). Le projet est généré avec
[XcodeGen](https://github.com/yonaskolb/XcodeGen) à partir de `project.yml`, ce qui est
plus fiable et plus facile à relire/versionner.

Sur un Mac avec Xcode 15+ installé :

```bash
brew install xcodegen
cd PrepaMontBlanc
xcodegen generate
open PrepaMontBlanc.xcodeproj
```

Puis lance sur un simulateur iOS 17+ ou un iPhone (Signing & Capabilities > choisis ton
équipe de développement personnelle dans Xcode).

## Installer sur ton iPhone sans Mac et sans payer (Sideloadly)

Si tu n'as pas de Mac et ne veux rien payer (pas de compte Apple Developer à 99$/an),
voici le chemin 100% gratuit :

1. **Compiler dans le cloud** : ce dépôt contient un workflow GitHub Actions
   (`.github/workflows/build-ipa.yml`) qui compile l'app sur un runner macOS gratuit de
   GitHub — tu n'as jamais besoin d'un Mac toi-même.
   - Pousse ce dossier sur un dépôt GitHub (public = minutes macOS illimitées et
     gratuites ; privé = ~200 min gratuites/mois, largement suffisant).
   - Onglet **Actions** du dépôt > sélectionne le workflow *Build unsigned IPA* >
     **Run workflow**.
   - Une fois terminé (~5-10 min), télécharge l'artefact `PrepaMontBlanc-ipa` : c'est un
     fichier `.ipa` **non signé**.
2. **Installer avec [Sideloadly](https://sideloadly.io/)** (gratuit, tourne sur Windows) :
   - Installe Sideloadly sur ce PC, branche ton iPhone en USB.
   - Glisse le `.ipa` téléchargé dans Sideloadly, renseigne ton **Apple ID gratuit**
     (utilisé uniquement pour signer localement, comme pour une app TestFlight) et lance
     l'installation.
   - L'app apparaît sur l'iPhone. Va dans **Réglages > Général > VPN et gestion des
     appareils** pour faire confiance au profil développeur la première fois.
3. **Limite d'Apple avec un compte gratuit** : la signature expire au bout de **7 jours**
   (l'app cesse de s'ouvrir). Il suffit de rebrancher le téléphone et de relancer
   l'installation dans Sideloadly (30 secondes, aucune donnée locale perdue). Alternative
   : [AltStore](https://altstore.io/) fait ça automatiquement en Wi-Fi si ton PC reste
   allumé et sur le même réseau que le téléphone.

Ce chemin ne coûte rien : GitHub Actions (gratuit), Sideloadly (gratuit), Apple ID
(gratuit). Le seul prix à payer est de relancer l'installation chaque semaine.

## Structure

```
PrepaMontBlanc/
  PrepaMontBlancApp.swift      Point d'entrée, ModelContainer SwiftData
  ContentView.swift            TabView + déclenchement de l'onboarding
  Models/                      Modèles SwiftData + enums + réglages (UserDefaults)
  Data/                        Génération du programme et banques de quêtes (données de démo)
  Managers/                    Logique : notifications, hydratation, report de séance, quêtes
  Views/
    Home/                      Écran "Aujourd'hui"
    Calendar/                  Vue calendrier mensuelle
    Supplements/                Écran Compléments
    Quests/                    Écran Quêtes (quête du jour, du mois, badges)
    Settings/                  Réglages + onboarding premier lancement
```

## Notes de conception

- **Programme périodisé** (`Data/ProgramGenerator.swift`) : découpe la durée choisie par
  l'utilisateur en 4 phases proportionnelles (Base 27% / Volume 33% / Spécifique 33% /
  Affûtage 7%), avec un cycle hebdomadaire fixe (lundi bas du corps, mardi cardio,
  mercredi traction/dips, jeudi marche lestée, vendredi repos complet, samedi mobilité,
  dimanche sortie longue) et une semaine de récupération (deload, -30% de volume) toutes
  les 4 semaines.
- **Hydratation** (`Managers/HydrationManager.swift`) : objectif de base 2,9 L/jour,
  +750 ml les jours d'entraînement, ou +500 ml par heure d'effort les jours de sortie
  longue.
- **Compléments** : créatine/magnésium/oméga-3 ont un rappel quotidien fixe et
  personnalisable ; les électrolytes ne sont rappelés automatiquement que les jours où
  la séance dépasse 1h30 (sinon coche manuelle).
- **Quêtes** : 30 quêtes bonus tirées une par jour (sauf repos), + une quête du mois qui
  change de thème chaque mois (dénivelé cumulé, distance, gainage, tractions, heures
  sac lesté, nuits à 8h de sommeil).

Tous les chiffres de charge/séries du programme de démonstration sont des points de
départ raisonnables pour un pratiquant ~80 kg avec un passé sportif : ajuste-les à
l'usage directement dans `Data/ProgramGenerator.swift` si besoin.
