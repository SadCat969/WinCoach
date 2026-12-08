# WinCoach – prototype v1

Prototype web/PWA hors connexion pour gérer plusieurs dossiers de démarrage.

## Lancer en local

Depuis ce dossier, lancer un serveur statique, par exemple :

```bash
python -m http.server 8000
```

Puis ouvrir `http://localhost:8000`.

Pour installer la PWA sur Android, héberger le dossier sur un site HTTPS puis ouvrir le site dans Chrome > menu > Installer l'application / Ajouter à l'écran d'accueil.

## Inclus
- Création et gestion de plusieurs pharmacies.
- Stockage local automatique via localStorage.
- Checklist de formation structurée selon le PDF fourni.
- Checklist de paramétrage structurée selon le PDF fourni.
- Saisie des personnes à former, cases à cocher, notes.
- Signature manuscrite sur écran.
- Export imprimable en PDF via la fonction d'impression du navigateur.
- Préparation d'un e-mail avec destinataire et texte préremplis.
- Avertissement de suppression si aucune sauvegarde externe n'a été confirmée.

## Limites de cette première version
- Ce prototype est une PWA, pas encore un APK Android natif.
- L'export PDF passe par l'impression du navigateur.
- `mailto:` ne joint pas automatiquement les fichiers et ne permet pas de confirmer l'envoi réel ; l'état d'envoi est donc déclaré manuellement par le formateur.
- Les données sont stockées dans le navigateur/appareil : elles ne sont pas synchronisées ni sauvegardées dans le cloud. Effacer les données du navigateur peut les supprimer.
- Pour un usage professionnel, prévoir une sauvegarde/export JSON et une politique de sécurité avant déploiement.
