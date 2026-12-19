-- FIVE ELEMENTS OATH: safe setup for the existing project.
-- Run this entire script once in Supabase Dashboard > SQL Editor.
-- It preserves existing participant rows and signature files.

-- Ensure expected columns exist (safe if already present).
alter table public.participants add column if not exists language text default 'en';
alter table public.participants add column if not exists "consent given" text default 'yes';

-- Enable row-level security.
alter table public.participants enable row level security;

-- Remove only policies created by this setup, so rerunning is safe.
drop policy if exists "Public can submit oath participants" on public.participants;
drop policy if exists "Oath admin can view participants" on public.participants;
drop policy if exists "Oath admin can delete participants" on public.participants;

-- Anyone can submit a pledge. Public visitors cannot read or delete records.
create policy "Public can submit oath participants"
on public.participants for insert to anon, authenticated
with check (
  length(trim(coalesce("Full name", ''))) between 1 and 100
  and length(trim(coalesce(email, ''))) between 3 and 160
  and "signature path" is not null
  and "consent given" = 'yes'
);

-- Only the designated administrator can view/delete participant records.
create policy "Oath admin can view participants"
on public.participants for select to authenticated
using ((auth.jwt() ->> 'email') = 'richardramond010@gmail.com');

create policy "Oath admin can delete participants"
on public.participants for delete to authenticated
using ((auth.jwt() ->> 'email') = 'richardramond010@gmail.com');

-- Private signature bucket; keep existing objects intact.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('oath-signatures', 'oath-signatures', false, 2097152, array['image/png'])
on conflict (id) do update set
  public = false,
  file_size_limit = 2097152,
  allowed_mime_types = array['image/png'];

-- Storage policies: public can upload only; admin can read/delete.
drop policy if exists "Public can upload oath signatures" on storage.objects;
drop policy if exists "Admin can read oath signatures" on storage.objects;
drop policy if exists "Admin can delete oath signatures" on storage.objects;
drop policy if exists "Oath public signature upload" on storage.objects;
drop policy if exists "Oath admin signature read" on storage.objects;
drop policy if exists "Oath admin signature delete" on storage.objects;

create policy "Oath public signature upload"
on storage.objects for insert to anon, authenticated
with check (bucket_id = 'oath-signatures');

create policy "Oath admin signature read"
on storage.objects for select to authenticated
using (bucket_id = 'oath-signatures' and (auth.jwt() ->> 'email') = 'richardramond010@gmail.com');

create policy "Oath admin signature delete"
on storage.objects for delete to authenticated
using (bucket_id = 'oath-signatures' and (auth.jwt() ->> 'email') = 'richardramond010@gmail.com');

-- Enforce one successful oath per email address (case-insensitive).
-- Existing participant rows and signatures are preserved. If an email already
-- exists in the table, any further attempt with that email is rejected.
create or replace function public.prevent_duplicate_oath_email()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  normalized_email text;
begin
  normalized_email := lower(trim(coalesce(new.email, '')));
  if normalized_email = '' then
    raise exception 'An email address is required.' using errcode = '23502';
  end if;

  -- Serialize simultaneous submissions using the same normalized email.
  perform pg_advisory_xact_lock(hashtextextended(normalized_email, 0));

  if exists (
    select 1
    from public.participants p
    where lower(trim(coalesce(p.email, ''))) = normalized_email
  ) then
    raise exception 'This email address has already taken the Five Elements Oath.'
      using errcode = '23505';
  end if;

  new.email := normalized_email;
  return new;
end;
$$;

revoke all on function public.prevent_duplicate_oath_email() from public;

drop trigger if exists prevent_duplicate_oath_email on public.participants;
create trigger prevent_duplicate_oath_email
before insert on public.participants
for each row execute function public.prevent_duplicate_oath_email();
