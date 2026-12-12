# Connexion Google et synchronisation Strasse

Strasse utilise Google comme fournisseur d'identité. Après l'authentification, Supabase Auth ouvre la session Strasse et le moteur de synchronisation synchronise les favoris, collections, trajets planifiés et préférences entre appareils. L'historique GPS reste local.

## Google Cloud

Les trois clients OAuth de l'application doivent exister dans le même projet Google Cloud :

- Web : client Web Strasse déjà enregistré dans `AppConfig`.
- Android : application `com.pyramid.strasse`, avec le SHA-1 du certificat qui signe l'APK. Le certificat CI de test actuellement connu est `3F:B8:AE:35:33:2D:10:59:2B:79:31:F1:D0:F2:44:FF:66:6F:D4:CB`. Si l'APK de production est signé par une autre clé, ajouter aussi son SHA-1 dans Google Cloud.
- iOS : identifiant de bundle `com.pyramid.strasse`, avec le Client ID iOS et son schéma inversé déjà configurés dans `ios/Runner/Info.plist`.

Sur le client OAuth Web, ajouter comme URI de redirection autorisée l'URL de rappel de Supabase :

`https://msgaoprkocgbsirbjaab.supabase.co/auth/v1/callback`

## Supabase Auth

Dans le tableau de bord du projet Supabase :

1. Ouvrir **Authentication → Sign In / Providers → Google**.
2. Activer Google.
3. Dans **Client IDs**, coller les trois Client IDs Google, séparés par des virgules, dans cet ordre : Web, iOS, Android.
4. Coller le **Client Secret du client Web** dans le champ secret Google de Supabase. Ce secret reste dans Supabase : ne jamais l'ajouter à Strasse, au dépôt Git ou à une commande de compilation.
5. Pour la connexion native iOS, activer **Skip nonce check** dans les options Google de Supabase, comme indiqué dans la documentation Supabase pour Google Sign-In natif.
6. Enregistrer les changements.

Le Client Secret est indispensable à la configuration du fournisseur Supabase. Il ne doit pas être envoyé dans une conversation ni intégré à l'application.

## Envoi des retours par Gmail

L'écran **Envoyer un retour** utilise l'API Gmail du compte Google connecté. Le message est envoyé à `srohsed.barjo.projet@gmail.com` avec le nom d'expéditeur **StrasseMaps** ; l'adresse réelle d'expédition reste celle du compte Google autorisé. Aucun domaine personnalisé n'est nécessaire.

Dans le même projet Google Cloud :

1. Ouvrir **API et services → Bibliothèque** et activer **Google Drive API** et **Gmail API**.
2. Ouvrir **Écran de consentement OAuth** (ou **Audience** selon l'interface).
3. Ajouter les champs d'application `https://www.googleapis.com/auth/drive.appdata` et `https://www.googleapis.com/auth/gmail.send`. Le premier donne accès uniquement au dossier privé de données Strasse dans Drive ; le second autorise l'envoi d'e-mails depuis le compte Google choisi.
4. Si l'application est encore en mode test, ajouter le compte Google utilisé dans StrasseMaps comme utilisateur test.
5. Enregistrer. Lors de la connexion, Strasse demandera l'accès au dossier privé Drive ; lors du premier envoi de retour, l'autorisation Gmail sera demandée séparément.

L'autorisation Drive est demandée lors de la connexion Google. Strasse crée ou met à jour `strasse-sync-v1.json` dans le dossier privé `appDataFolder` : il est caché dans l'interface Drive et réservé à Strasse. Les favoris, collections, trajets planifiés et préférences sont restaurés avant la synchronisation Supabase puis sauvegardés après celle-ci ; l'historique GPS et les trajets enregistrés ne sont pas inclus. L'autorisation Gmail est demandée séparément, uniquement au moment d'envoyer un retour. Les jetons d'accès Google restent temporaires et ne sont pas enregistrés par Strasse.

## Utilisation dans Strasse

Dans **Réglages → Compte et synchronisation**, choisir le backend de compte **Supabase**, puis appuyer sur **Connecter et synchroniser**. La première connexion Google crée ou ouvre le compte Supabase correspondant ; les autres appareils doivent utiliser le même compte Google et le même projet Supabase.

La synchronisation entre appareils dépend également de la migration `supabase/migrations/0001_strasse.sql` appliquée au projet. Elle crée la table `sync_items` et ses règles RLS. La clé publique Supabase utilisée par l'application ne remplace pas l'activation du fournisseur Google dans le tableau de bord.

## Vérification

Tester sur un appareil Android et un appareil iOS :

1. Se connecter avec le même compte Google.
2. Ajouter un lieu favori sur le premier appareil.
3. Déclencher une synchronisation, puis ouvrir le second appareil et synchroniser.
4. Vérifier que le favori apparaît sur le second appareil.
5. Modifier ou supprimer le favori sur le second appareil et vérifier le retour sur le premier.

Une compilation réussie ne valide pas à elle seule l'authentification auprès de Google ou les règles RLS du projet Supabase.
