-- Run this in Supabase SQL Editor.
-- Creates a PRIVATE bucket for participant signatures.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('oath-signatures', 'oath-signatures', false, 2097152, array['image/png'])
on conflict (id) do update
set public = false, file_size_limit = 2097152, allowed_mime_types = array['image/png'];

-- Public visitors may upload signature images, but cannot list, read or delete them.
create policy "Public can upload oath signatures"
on storage.objects for insert
to anon, authenticated
with check (bucket_id = 'oath-signatures');

-- Only the designated administrator may read signature images.
create policy "Admin can read oath signatures"
on storage.objects for select
to authenticated
using (
  bucket_id = 'oath-signatures'
  and (auth.jwt() ->> 'email') = 'richardramond010@gmail.com'
);

-- Only the designated administrator may delete signature images.
create policy "Admin can delete oath signatures"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'oath-signatures'
  and (auth.jwt() ->> 'email') = 'richardramond010@gmail.com'
);
