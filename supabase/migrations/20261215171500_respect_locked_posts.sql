-- Prevent new comments on locked posts at the database policy layer.
drop policy if exists "signed-in users create their own comments" on public.comments;
create policy "signed-in users create their own comments" on public.comments
for insert to authenticated
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.posts p
    where p.id = post_id and p.is_locked = false
  )
);
