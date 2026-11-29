# ZANORA Mobile (Flutter)

Ce dossier contient le début de l'application mobile Flutter. Le backend NestJS existant à la racine n'est pas remplacé.

## Fonctionnalités présentes dans ce premier socle

- Initialisation Firebase avec `firebase_options.dart` généré par FlutterFire.
- Création de compte e-mail/mot de passe.
- Connexion e-mail/mot de passe.
- Envoi et contrôle de la vérification de l'adresse e-mail.
- Vérification du numéro par SMS après validation de l'e-mail.
- Liaison du numéro au compte e-mail existant avec `linkWithCredential` (pas de second compte).
- Interface de départ blanche et bleue.

## Configuration requise

1. Installer Flutter, Dart et la Firebase CLI dans un environnement de développement compatible.
2. Depuis ce dossier, créer les plateformes Flutter manquantes si nécessaire avec `flutter create . --platforms=ios,android,web`.
3. Exécuter `flutter pub get`.
4. Installer FlutterFire CLI : `dart pub global activate flutterfire_cli`.
5. Se connecter : `firebase login`.
6. Depuis le dossier `mobile`, exécuter `flutterfire configure` et sélectionner le projet Firebase existant ainsi que iOS (et les autres plateformes souhaitées).
7. Dans Firebase Console > Authentication > Sign-in method, activer Email/Password et Phone.
8. Dans les réglages Authentication, vérifier que la région du numéro est autorisée pour l'envoi de SMS et surveiller les quotas et coûts applicables.
9. Pour iOS, configurer l'application iOS dans Firebase, puis les capacités nécessaires dans Xcode. Firebase Phone Auth utilise la vérification d'application ; sur iOS, configurez APNs (clé/certificat dans les réglages du projet Firebase) et activez les capacités Push Notifications et Background Modes / Remote notifications dans Xcode selon la documentation Firebase actuelle. Le flux de reCAPTCHA peut servir de solution de secours si la vérification silencieuse échoue.
10. Lancer `flutter analyze`, puis tester sur un appareil ou simulateur compatible. Utilisez les numéros de test Firebase pendant le développement pour éviter des SMS réels.

## Parcours SMS implémenté

- Après validation de l'adresse e-mail, l'utilisateur doit confirmer son numéro avant d'accéder à l'accueil.
- Le numéro doit être saisi au format international E.164, par exemple `+243XXXXXXXXX` pour un numéro de RDC (remplacez les X par les chiffres du numéro ; ne mettez pas d'espaces).
- Firebase envoie le code à 6 chiffres. L'application utilise `verifyPhoneNumber`, puis `PhoneAuthProvider.credential` et `currentUser.linkWithCredential` pour rattacher le téléphone au compte connecté.
- Si le numéro est déjà associé à un autre compte, l'application affiche un message au lieu de fusionner les comptes automatiquement.
- Le renvoi du code est disponible après la première demande ; Firebase contrôle les délais et quotas.

Le fichier `lib/firebase_options.dart` est généré pour le vrai projet Firebase : il n'est volontairement pas inventé ni inclus ici.

## Prochaine étape

Étape suivante : connecter l'application au backend NestJS et protéger les routes en vérifiant les ID tokens Firebase avec Firebase Admin SDK.

## iPhone

La compilation et la signature iOS nécessitent Xcode sur macOS. Un iPhone seul peut servir à consulter le dépôt et modifier le code, mais ne remplace pas l'environnement de compilation iOS.
