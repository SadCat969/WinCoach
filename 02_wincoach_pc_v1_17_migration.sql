-- WinCoach PC v1.17 : complément au socle Supabase déjà installé.
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Permet au formateur de créer un dossier et de s'y affecter automatiquement.
-- Permet au formateur affecté de mettre à jour les informations du dossier.

create or replace function public.create_pharmacy_for_trainer(
  p_name text,
  p_email text default null,
  p_holder text default null,
  p_city text default null,
  p_start_date date default null,
  p_akicode text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;
  if public.current_user_role() <> 'trainer' then
    raise exception 'Cette fonction est réservée aux formateurs';
  end if;
  insert into public.pharmacies (name,email,holder,city,start_date,akicode,status,created_by)
  values (p_name,p_email,p_holder,p_city,p_start_date,p_akicode,'active',auth.uid())
  returning id into v_id;
  insert into public.assignments (pharmacy_id,user_id,assigned_by)
  values (v_id,auth.uid(),auth.uid());
  insert into public.activity_log (pharmacy_id,actor_id,action,details)
  values (v_id,auth.uid(),'pharmacy_created',jsonb_build_object('source','WinCoach PC'));
  return v_id;
end;
$$;

revoke all on function public.create_pharmacy_for_trainer(text,text,text,text,date,text) from public;
grant execute on function public.create_pharmacy_for_trainer(text,text,text,text,date,text) to authenticated;

drop policy if exists pharmacies_update_assigned_trainers on public.pharmacies;
create policy pharmacies_update_assigned_trainers on public.pharmacies
for update to authenticated
using (
  (select public.current_user_role()) = 'trainer'
  and (select public.is_assigned_to_pharmacy(id))
)
with check (
  (select public.current_user_role()) = 'trainer'
  and (select public.is_assigned_to_pharmacy(id))
);
