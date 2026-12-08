WINCOACH PC — v1.21

Cette version applique l'affichage du bouton d'archivage selon le rôle : administrateur ou coach principal.
La sécurité réelle est assurée côté Supabase par la migration 03_coach_archive_permissions.sql.

IMPORTANT : exécuter cette migration dans Supabase SQL Editor AVANT de publier cette version.
Le coach principal est unique par démarrage. Les autres formateurs restent des formateurs associés.
Si un démarrage avait plusieurs formateurs affectés avant la migration, le coach n'est pas choisi automatiquement : un responsable doit le désigner dans WinCoach Manager.
Conserver le fichier supabase-config.js existant lors du remplacement sur GitHub.
