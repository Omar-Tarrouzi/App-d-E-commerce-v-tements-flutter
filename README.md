# ARN AQUE — TP2 Flutter · MIAGE–EMSI

Application de vente de vêtements développée avec Flutter Web, Firebase Authentication et Cloud Firestore. Un classificateur CLIP détermine automatiquement la catégorie d’un vêtement à partir de sa photo.

**Démo Web** · [Ouvrir ARN AQUE](https://omar-tarrouzi.github.io/App-d-E-commerce-v-tements-flutter/) (accessible après publication)

## Comptes de test

| Login | Mot de passe |
|---|---|
| `picsou@gmail.com` | `donrosa` |
| `petitspirou@gmail.com` | `jaioublier` |

Chaque compte dispose de son propre profil et de son propre panier.

## Fonctionnalités implémentées

| User Story | Fonctionnalité |
|---|---|
| **US#1 · Connexion** | Authentification par e-mail et mot de passe avec Firebase Authentication. |
| **US#2 · Catalogue** | Liste des vêtements chargée depuis Firestore, avec photo, titre, taille et prix. |
| **US#3 · Détail** | Consultation des caractéristiques d’un vêtement et ajout ou retrait du panier depuis sa fiche. |
| **US#4 · Panier** | Consultation du panier personnel, retrait d’articles et recalcul automatique du total. |
| **US#5 · Profil** | Consultation et modification des informations personnelles, changement facultatif du mot de passe et déconnexion. |
| **US#6 · Ajout** | Ajout d’un vêtement depuis le profil, avec classification automatique de sa photo par CLIP. |

## Lancer l’application en local

Depuis la racine du dépôt, avec Flutter 3.50.1 et Dart 3.14.0, exécuter :

```powershell
flutter pub get
flutter run -d edge --web-port=8080
```

## Tester la classification automatique (US#6)

Dans un deuxième terminal, depuis la racine du dépôt, exécuter :

```powershell
python -m pip install fastapi uvicorn python-multipart transformers torch pillow
python -m uvicorn classifier_api:app --app-dir classifier --host 127.0.0.1 --port 8000
```

Le premier démarrage télécharge le modèle CLIP. Laisser le serveur actif, puis suivre ces étapes dans l’application lancée en local :

1. Se connecter et ouvrir **Profil → Ajouter un vêtement**.
2. Télécharger et sélectionner une des images du tableau.
3. Vérifier que la catégorie s’affiche automatiquement.
4. Compléter les autres champs, cliquer sur **Valider**, puis retrouver le vêtement dans **Acheter**.

| Image à télécharger | Catégorie attendue |
|---|---|
| [Casquette bleue](demo/images/Baseball_cap.png) | Casquette |
| [Ceinture](demo/images/Ceinture.jpg) | Ceinture |
| [Chaussures Dr. Martens](demo/images/dr%20martens.jpg) | Chaussures |
| [Haut Zara](demo/images/zara%20haut.jpg) | Haut |

La démo GitHub Pages permet de tester les US#1 à US#5 directement dans le navigateur. Pour tester l’US#6 avec la classification automatique, utiliser le lancement local décrit ci-dessus.