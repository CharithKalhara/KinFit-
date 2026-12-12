-- Run once in Supabase Dashboard > SQL Editor.
-- Keep this bucket private. Uploaded medical documents are only accessible to
-- reviewers through the Supabase dashboard; the app gets upload-only access.

insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values (
  'kinfit-ncd',
  'kinfit-ncd',
  false,
  10485760,
  array['application/pdf', 'image/jpeg', 'image/png']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "KinFit NCD users upload own documents" on storage.objects;
create policy "KinFit NCD users upload own documents"
on storage.objects
for insert
to anon, authenticated
with check (
  bucket_id = 'kinfit-ncd'
  and coalesce(auth.jwt()->>'sub', '') <> ''
  and auth.jwt()->>'iss' = 'https://securetoken.google.com/kinfit-c9066'
  and auth.jwt()->>'aud' = 'kinfit-c9066'
  and (storage.foldername(name))[1] = auth.jwt()->>'sub'
  and (storage.foldername(name))[2] in ('approval-letter', 'prescription')
  and storage.filename(name) ~ '^[0-9]+_[0-9a-f]{8}\.(pdf|jpg|jpeg|png)$'
);
