create table if not exists public.test_contributions (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references auth.users(id) on delete cascade,
  type text not null check (type in ('letter','question_response','photo')),
  title text,
  content text,
  photo_path text,
  created_at timestamptz not null default now(),
  constraint test_contribution_payload check (
    (type = 'photo' and photo_path is not null)
    or (type <> 'photo' and photo_path is null and nullif(btrim(content),'') is not null)
  )
);
alter table public.test_contributions enable row level security;
revoke all on public.test_contributions from anon, authenticated;
grant select, insert, delete on public.test_contributions to authenticated;
create policy "Capsule admins manage test contributions"
on public.test_contributions for all to authenticated
using (private.is_capsule_admin())
with check (private.is_capsule_admin());

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('capsule-test-photos','capsule-test-photos',false,10485760,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=false,file_size_limit=10485760,allowed_mime_types=array['image/jpeg','image/png','image/webp'];

create policy "Capsule admins manage test photos"
on storage.objects for all to authenticated
using (bucket_id='capsule-test-photos' and private.is_capsule_admin())
with check (bucket_id='capsule-test-photos' and private.is_capsule_admin());
