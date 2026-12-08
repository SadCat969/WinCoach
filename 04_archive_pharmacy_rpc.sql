-- WinCoach PC v1.22 — archivage sécurisé via RPC
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- N'efface aucune ligne : status passe à 'deleted'.

CREATE OR REPLACE FUNCTION public.archive_pharmacy(p_pharmacy_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_role text;
  v_coach uuid;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentification requise.' USING ERRCODE = '42501';
  END IF;

  SELECT pr.role INTO v_role
  FROM public.profiles AS pr
  WHERE pr.id = v_uid;

  IF v_role IS NULL THEN
    RAISE EXCEPTION 'Profil utilisateur introuvable.' USING ERRCODE = '42501';
  END IF;

  SELECT p.coach_user_id INTO v_coach
  FROM public.pharmacies AS p
  WHERE p.id = p_pharmacy_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Dossier introuvable.' USING ERRCODE = 'P0002';
  END IF;

  IF NOT (v_role = 'admin' OR v_coach = v_uid) THEN
    RAISE EXCEPTION 'Archivage réservé au coach principal ou à un administrateur.'
      USING ERRCODE = '42501';
  END IF;

  UPDATE public.pharmacies
  SET status = 'deleted',
      deleted_at = now(),
      updated_at = now()
  WHERE id = p_pharmacy_id
    AND status IS DISTINCT FROM 'deleted';
END;
$$;

REVOKE ALL ON FUNCTION public.archive_pharmacy(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.archive_pharmacy(uuid) TO authenticated;
