WINCOACH – VERSION MOBILE (PWA)

Cette version est prête à être publiée sur un hébergement HTTPS pour être ouverte dans Chrome sur Android.

IMPORTANT : ne pas ouvrir index.html directement depuis le ZIP ou le stockage du téléphone. Pour installer une PWA, le site doit être servi en HTTPS.

MISE EN LIGNE SIMPLE AVEC NETLIFY DROP
1. Depuis un ordinateur, décompresser cette archive.
2. Ouvrir https://app.netlify.com/drop dans un navigateur et se connecter / créer un compte Netlify.
3. Glisser-déposer le dossier wincoach-v1 (celui qui contient index.html, manifest.webmanifest, sw.js et docs).
4. Netlify fournit une adresse publique en https://…netlify.app.
5. Ouvrir cette adresse sur le téléphone Android avec Chrome.
6. Dans Chrome, menu ⋮ > Installer l’application (ou Ajouter à l’écran d’accueil, selon la version).

DONNÉES
- Les dossiers et checklists sont enregistrés dans le stockage local du navigateur (localStorage).
- Ils restent sur le même téléphone et le même profil Chrome ; ils ne sont pas synchronisés automatiquement avec un autre appareil.
- Éviter d'effacer les données du site ou de désinstaller l'application sans avoir exporté/sauvegardé les dossiers.
- Les PDF sont chargés depuis le site et mis en cache au fur et à mesure de leur consultation. Une première connexion est nécessaire pour les télécharger.

MISE À JOUR
Pour publier une nouvelle version, redéployer le dossier complet sur Netlify. Le cache du service worker porte un numéro de version distinct pour forcer son actualisation.
