# ZANORA Mobile (Flutter)

Ce dossier contient le début de l'application mobile Flutter. Le backend NestJS existant à la racine n'est pas remplacé.

## Fonctionnalités présentes dans ce premier socle

- Initialisation Firebase avec `firebase_options.dart` généré par FlutterFire.
- Création de compte e-mail/mot de passe.
- Connexion e-mail/mot de passe.
- Envoi et contrôle de la vérification de l'adresse e-mail.
- Interface de départ blanche et bleue.

## Configuration requise

1. Installer Flutter, Dart et la Firebase CLI dans un environnement de développement compatible.
2. Depuis ce dossier, créer les plateformes Flutter manquantes si nécessaire avec `flutter create . --platforms=ios,android,web`.
3. Exécuter `flutter pub get`.
4. Installer FlutterFire CLI : `dart pub global activate flutterfire_cli`.
5. Se connecter : `firebase login`.
6. Depuis le dossier `mobile`, exécuter `flutterfire configure` et sélectionner le projet Firebase existant ainsi que iOS (et les autres plateformes souhaitées).
7. Dans Firebase Console > Authentication > Sign-in method, activer Email/Password.
8. Lancer `flutter analyze`, puis tester sur un appareil ou simulateur compatible.

Le fichier `lib/firebase_options.dart` est généré pour le vrai projet Firebase : il n'est volontairement pas inventé ni inclus ici.

## Prochaine étape

Ajouter la vérification du numéro par SMS et l'associer au même compte Firebase avec `linkWithCredential`. Ensuite, protéger les routes du backend NestJS en vérifiant les ID tokens Firebase avec Firebase Admin SDK.

## iPhone

La compilation et la signature iOS nécessitent Xcode sur macOS. Un iPhone seul peut servir à consulter le dépôt et modifier le code, mais ne remplace pas l'environnement de compilation iOS.
