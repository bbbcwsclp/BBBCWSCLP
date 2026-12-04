-- Admin-only writes for BBBCWSCLP
--
-- Anyone can still READ players, weeks and picks (the public pages need that).
-- Only a signed-in user listed in public.admins can add, change or delete them.
--
-- One exception keeps automatic grading: anyone viewing the Weekly page can
-- record a final result through record_result(). It can only fill in the
-- result (W, L or D) and margin of a pick that is not final yet. It cannot
-- change a final result, edit a pick, or touch weeks or players. The admin
-- page can still correct anything.
--
-- How to run it (once):
--   1. Supabase dashboard -> Authentication -> Users -> Add user.
--      Give the admin an email and password. Repeat for a second admin.
--   2. Supabase dashboard -> SQL Editor -> New query. Paste this whole file.
--   3. Change the email in the LAST statement to the admin's email
--      (add more emails to the list for more admins), then Run.
--
-- Safe to run again: it replaces its own rules each time.

-- Who counts as an admin.
create table if not exists public.admins (
  user_id uuid primary key references auth.users (id) on delete cascade
);
alter table public.admins enable row level security;

drop policy if exists "Admins can see their own row" on public.admins;
create policy "Admins can see their own row" on public.admins
  for select to authenticated using (user_id = auth.uid());

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;

-- Remove every existing rule on the league tables first. Rules add together,
-- so one old "allow everything" rule would keep the tables open.
do $$
declare r record;
begin
  for r in
    select policyname, tablename from pg_policies
    where schemaname = 'public' and tablename in ('players', 'weeks', 'picks')
  loop
    execute format('drop policy %I on public.%I', r.policyname, r.tablename);
  end loop;
end $$;

-- Same rules for each league table: everyone reads, admins write.
do $$
declare t text;
begin
  foreach t in array array['players', 'weeks', 'picks'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy "Anyone can read" on public.%I for select to anon, authenticated using (true)', t);
    execute format('create policy "Admins can add" on public.%I for insert to authenticated with check (public.is_admin())', t);
    execute format('create policy "Admins can change" on public.%I for update to authenticated using (public.is_admin()) with check (public.is_admin())', t);
    execute format('create policy "Admins can delete" on public.%I for delete to authenticated using (public.is_admin())', t);
  end loop;
end $$;

-- Automatic grading from the Weekly page (see the note at the top).
create or replace function public.record_result(p_pick_id bigint, p_result text, p_margin numeric)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_result not in ('W', 'L', 'D') then
    raise exception 'result must be W, L or D';
  end if;
  update public.picks
     set result = p_result, margin = p_margin, is_finalized = true
   where id = p_pick_id
     and coalesce(is_finalized, false) = false;
end;
$$;
revoke all on function public.record_result(bigint, text, numeric) from public;
grant execute on function public.record_result(bigint, text, numeric) to anon, authenticated;

-- Make the admin(s). Change this email before running.
insert into public.admins (user_id)
select id from auth.users where email in ('admin@example.com')
on conflict do nothing;

-- Check: this should list your admin email(s).
select u.email from public.admins a join auth.users u on u.id = a.user_id;
