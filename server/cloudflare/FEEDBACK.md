# Configuration de l'envoi des retours

Strasse transmet les retours au Worker Cloudflare. Le Worker utilise Cloudflare Email Service en priorité et Resend en solution de secours. L'application n'intègre aucune clé d'envoi.

## Prérequis

- Le Worker Strasse déployé avec son binding D1 `DB`.
- Cloudflare Email Sending activé sur un domaine expéditeur que vous possédez, ou un domaine expéditeur vérifié dans Resend.
- L'adresse de réception `srohsed.barjo.projet@gmail.com` est déjà renseignée dans `wrangler.toml`.

## Secret expéditeur

Depuis `server/cloudflare`, enregistrer uniquement l'adresse d'expédition vérifiée :

```bash
npx wrangler secret put FEEDBACK_FROM
```

Saisir une adresse appartenant au domaine vérifié, par exemple `Strasse <retours@votre-domaine.fr>`. Ne pas inventer d'adresse d'expéditeur : le domaine doit réellement être sous votre contrôle et vérifié par le fournisseur.

Cloudflare Email Service est le fournisseur principal. Si vous choisissez Resend à la place, vérifier le domaine dans Resend et enregistrer également sa clé d'envoi comme secret :

```bash
npx wrangler secret put RESEND_API_KEY
```

Ne placez jamais ces valeurs dans les fichiers Dart, dans GitHub Actions ou dans le dépôt. `FEEDBACK_TO` est déjà défini comme variable publique dans `wrangler.toml`.

## Première configuration D1

Depuis le dossier `server/cloudflare`, authentifier Wrangler puis créer la base D1 en Europe :

```bash
npx wrangler login
npx wrangler d1 create strasse --location weur
```

La commande retourne un identifiant unique. Remplacer uniquement la valeur `REMPLACER_PAR_L_ID_D1` de `wrangler.toml` par cet identifiant. Ne pas inventer ni réutiliser l'identifiant d'une autre base.

Initialiser la base distante avec le schéma versionné :

```bash
npx wrangler d1 execute strasse --remote --file=./schema.sql
```

Ne pas lancer ce schéma sur une base de production existante sans vérifier sa compatibilité.

## Déploiement et vérification

Après avoir configuré le binding D1 et `FEEDBACK_FROM`, déployer le Worker :

```bash
npx wrangler deploy
```

Vérifier la route de santé :

```bash
curl -fsS https://strasse-server.lastapps888.workers.dev/v1/health
```

Le point d'entrée de l'application est `POST /v1/feedback`. Le Worker retourne `success: true` uniquement si Cloudflare Email Service ou Resend accepte le message. Une réponse positive confirme l'acceptation par le fournisseur, pas la livraison finale dans la boîte de réception.

Le forfait Cloudflare peut limiter les destinataires externes aux adresses vérifiées. Si l'envoi vers Gmail est refusé, vérifier que ce destinataire est autorisé par le forfait et les réglages Email Sending, ou utiliser un fournisseur qui autorise cette destination.
