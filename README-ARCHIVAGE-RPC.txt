WINCOACH PC v1.22 — CORRECTIF D'ARCHIVAGE

1. Dans Supabase > SQL Editor, exécuter une seule fois le fichier :
   04_archive_pharmacy_rpc.sql
2. Remplacer les fichiers du dépôt GitHub WinCoach-PC par le contenu du dossier wincoach-v1.
3. Conserver le fichier supabase-config.js propre au projet.
4. Après publication, recharger le site (Ctrl+F5), puis tester avec l'administrateur et le coach principal.

La fonction archive_pharmacy vérifie côté serveur que l'utilisateur connecté est soit
administrateur, soit coach_user_id du dossier. Les formateurs associés et les managers
non administrateurs ne peuvent pas archiver. Le dossier est archivé logiquement :
aucune ligne ni checklist n'est supprimée.
