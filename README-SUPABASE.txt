WINCOACH PC v1.17 — ADAPTATION SUPABASE

Cette version conserve l’interface et les fonctions de la v1.15 : création de dossiers, checklists formation et paramétrage, PDF de référence, notes, date de fin, signature, export PDF, préparation d’e-mail, bibliothèque de documents, PDF personnalisés et PWA.

Les dossiers, informations, notes, signatures et états de checklist sont synchronisés avec le projet Supabase WinCoach partagé avec WinCoach Manager. Les PDF intégrés et la bibliothèque de PDF personnalisés gardent le comportement local d’origine (fichiers intégrés au site ou IndexedDB sur l’appareil).

IMPORTANT AVANT TEST : exécuter une seule fois le script 02_wincoach_pc_v1_17_migration.sql dans Supabase > SQL Editor. Il ajoute la fonction sécurisée de création de dossier par un formateur et la politique permettant au formateur affecté de mettre à jour les informations de son dossier.

Déploiement : publier le contenu de ce dossier dans un dépôt GitHub distinct, ou dans un sous-dossier distinct du même hébergement. Ne pas écraser le dépôt WinCoach Manager. Vérifier que index.html et supabase-config.js sont à la racine du site publié.

Le dépôt source GitHub public ne doit contenir aucune donnée réelle de pharmacie. La clé publishable Supabase est prévue pour le navigateur ; ne jamais ajouter de clé service_role, mot de passe ou secret. La sécurité réelle dépend des politiques RLS Supabase.
