-- Community owners and moderators can customize their community poster and banner.
alter table public.communities
  add column if not exists poster_url text,
  add column if not exists banner_url text;

drop policy if exists "community owners and moderators update branding" on public.communities;
create policy "community owners and moderators update branding"
on public.communities
for update
to authenticated
using (
  created_by = (select auth.uid())
  or exists (
    select 1
    from public.community_members cm
    where cm.community_id = communities.id
      and cm.user_id = (select auth.uid())
      and cm.role in ('owner', 'moderator')
  )
)
with check (
  created_by = (select auth.uid())
  or exists (
    select 1
    from public.community_members cm
    where cm.community_id = communities.id
      and cm.user_id = (select auth.uid())
      and cm.role in ('owner', 'moderator')
  )
);
