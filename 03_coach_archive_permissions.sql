-- WinCoach : coach principal et archivage réservé au coach ou à l'administrateur.
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Ne supprime aucune pharmacie ni donnée existante.

ALTER TABLE public.pharmacies
  ADD COLUMN IF NOT EXISTS coach_user_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL;

-- Reprise prudente : si un seul formateur actif est déjà affecté au dossier,
-- il devient coach. Si plusieurs formateurs sont affectés, aucune supposition
-- n'est faite : un responsable devra choisir le coach dans Manager.
WITH single_trainer AS (
  SELECT a.pharmacy_id, MIN(a.user_id::text)::uuid AS coach_id
  FROM public.assignments a
  JOIN public.profiles pr ON pr.id = a.user_id AND pr.role = 'trainer'
  WHERE a.removed_at IS NULL
  GROUP BY a.pharmacy_id
  HAVING COUNT(*) = 1
)
UPDATE public.pharmacies p
SET coach_user_id = st.coach_id
FROM single_trainer st
WHERE p.id = st.pharmacy_id
  AND p.coach_user_id IS NULL;

-- Un seul point d'entrée RLS pour les mises à jour de dossiers :
-- admin/manager, ou formateur affecté. Le trigger ci-dessous réserve
-- spécifiquement l'archivage au coach principal ou à l'admin.
DROP POLICY IF EXISTS pharmacies_update_assigned_trainers ON public.pharmacies;
DROP POLICY IF EXISTS pharmacies_update_managers ON public.pharmacies;
DROP POLICY IF EXISTS pharmacies_update_authorized_users ON public.pharmacies;
CREATE POLICY pharmacies_update_authorized_users ON public.pharmacies
FOR UPDATE TO authenticated
USING (
  (SELECT public.is_manager_or_admin())
  OR (
    (SELECT public.current_user_role()) = 'trainer'
    AND (SELECT public.is_assigned_to_pharmacy(id))
  )
)
WITH CHECK (
  (SELECT public.is_manager_or_admin())
  OR (
    (SELECT public.current_user_role()) = 'trainer'
    AND (SELECT public.is_assigned_to_pharmacy(id))
  )
);

-- Le coach ne peut être modifié que par un responsable/administrateur,
-- et doit être un formateur actuellement affecté au dossier.
CREATE OR REPLACE FUNCTION public.validate_pharmacy_coach()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  IF NEW.coach_user_id IS DISTINCT FROM OLD.coach_user_id THEN
    IF NOT (SELECT public.is_manager_or_admin()) THEN
      RAISE EXCEPTION 'Seul un responsable ou un administrateur peut désigner le coach principal.'
        USING ERRCODE = '42501';
    END IF;
    IF NEW.coach_user_id IS NOT NULL AND NOT EXISTS (
      SELECT 1
      FROM public.assignments a
      JOIN public.profiles pr ON pr.id = a.user_id
      WHERE a.pharmacy_id = NEW.id
        AND a.user_id = NEW.coach_user_id
        AND a.removed_at IS NULL
        AND pr.role = 'trainer'
    ) THEN
      RAISE EXCEPTION 'Le coach principal doit être un formateur actuellement affecté à ce démarrage.'
        USING ERRCODE = '23514';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS pharmacies_validate_coach ON public.pharmacies;
CREATE TRIGGER pharmacies_validate_coach
BEFORE UPDATE OF coach_user_id ON public.pharmacies
FOR EACH ROW EXECUTE FUNCTION public.validate_pharmacy_coach();

-- Interdiction d'archiver par un formateur simplement associé ou par un manager.
-- Seul l'administrateur ou le coach principal peut passer status à 'deleted'.
CREATE OR REPLACE FUNCTION public.guard_pharmacy_archive()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  IF NEW.status = 'deleted' AND OLD.status IS DISTINCT FROM 'deleted' THEN
    IF NOT (
      (SELECT public.current_user_role()) = 'admin'
      OR OLD.coach_user_id = (SELECT auth.uid())
    ) THEN
      RAISE EXCEPTION 'Archivage réservé au coach principal de ce démarrage ou à un administrateur.'
        USING ERRCODE = '42501';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS pharmacies_guard_archive ON public.pharmacies;
CREATE TRIGGER pharmacies_guard_archive
BEFORE UPDATE OF status ON public.pharmacies
FOR EACH ROW EXECUTE FUNCTION public.guard_pharmacy_archive();

-- Création d'un dossier par un formateur : ce créateur devient son coach principal.
CREATE OR REPLACE FUNCTION public.create_pharmacy_for_trainer(
  p_name text,
  p_email text DEFAULT NULL,
  p_holder text DEFAULT NULL,
  p_city text DEFAULT NULL,
  p_start_date date DEFAULT NULL,
  p_akicode text DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE v_id uuid;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Authentification requise'; END IF;
  IF public.current_user_role() <> 'trainer' THEN
    RAISE EXCEPTION 'Cette fonction est réservée aux formateurs';
  END IF;
  INSERT INTO public.pharmacies
    (name,email,holder,city,start_date,akicode,status,created_by,coach_user_id)
  VALUES
    (p_name,p_email,p_holder,p_city,p_start_date,p_akicode,'active',auth.uid(),auth.uid())
  RETURNING id INTO v_id;
  INSERT INTO public.assignments (pharmacy_id,user_id,assigned_by)
  VALUES (v_id,auth.uid(),auth.uid());
  INSERT INTO public.activity_log (pharmacy_id,actor_id,action,details)
  VALUES (v_id,auth.uid(),'pharmacy_created',jsonb_build_object('source','WinCoach PC'));
  RETURN v_id;
END;
$$;
REVOKE ALL ON FUNCTION public.create_pharmacy_for_trainer(text,text,text,text,date,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_pharmacy_for_trainer(text,text,text,text,date,text) TO authenticated;

GRANT SELECT, INSERT, UPDATE ON public.pharmacies TO authenticated;
