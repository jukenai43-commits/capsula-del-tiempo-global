-- Cápsula del Tiempo Global: moderation-first submissions and private photo storage
-- Applied to project igbcfduwrqjfuatevski on 2026-12-15.
begin;
create or replace function private.publish_capsule_contribution_on_insert()
returns trigger language plpgsql set search_path = '' as $function$
begin
  if not coalesce(new.publication_consent, false)
     or new.consent_at is null
     or nullif(btrim(new.consent_version), '') is null then
    raise exception 'Publication consent is required';
  end if;
  new.status := 'pending';
  new.reviewed_at := null;
  return new;
end;
$function$;
drop policy if exists "Public can submit published contributions during collection" on public.contributions;
create policy "Public can submit contributions for review during collection"
on public.contributions for insert to anon
with check (
 status='pending' and publication_consent=true and consent_at is not null
 and nullif(btrim(consent_version),'') is not null and reviewed_at is null
 and private.capsule_collection_open()
 and exists(select 1 from public.editions e where e.id=contributions.edition_id
   and e.status='collecting' and now()>=e.starts_at and now()<e.closes_at)
 and ((type='photo' and photo_path is not null and private.capsule_photo_exists(photo_path))
   or (type<>'photo' and photo_path is null))
 and (type<>'question_response' or exists(select 1 from public.questions q
   where q.id=contributions.question_id and q.edition_id=contributions.edition_id and q.is_published=true))
);
update storage.buckets set public=false where id='capsule-photos';
drop policy if exists "Public can view approved capsule photos" on storage.objects;
create policy "Public can view approved capsule photos" on storage.objects
for select to anon, authenticated using (
 bucket_id='capsule-photos' and exists(
  select 1 from public.contributions c join public.editions e on e.id=c.edition_id
  where c.photo_path=storage.objects.name and c.status='approved'
    and e.status in ('collecting','opened')
 )
);
commit;
