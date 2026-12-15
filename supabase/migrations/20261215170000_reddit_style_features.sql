-- LemonBingo Reddit-style feature expansion
alter table public.posts drop constraint if exists posts_post_type_check;
alter table public.posts add constraint posts_post_type_check
  check (post_type = any (array['text','video','short','image','poll','link','gallery']::text[]));
alter table public.posts add column if not exists flair text not null default '';

create table if not exists public.post_media (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  media_url text not null check (char_length(media_url) <= 2048),
  position integer not null default 0,
  created_at timestamptz not null default now()
);
alter table public.post_media enable row level security;
drop policy if exists "post media are publicly readable" on public.post_media;
create policy "post media are publicly readable" on public.post_media
  for select to anon, authenticated using (true);
drop policy if exists "authors add media to own posts" on public.post_media;
create policy "authors add media to own posts" on public.post_media
  for insert to authenticated
  with check (user_id = (select auth.uid()) and exists (
    select 1 from public.posts p where p.id = post_id and p.user_id = (select auth.uid())
  ));
drop policy if exists "authors delete media from own posts" on public.post_media;
create policy "authors delete media from own posts" on public.post_media
  for delete to authenticated
  using (user_id = (select auth.uid()) and exists (
    select 1 from public.posts p where p.id = post_id and p.user_id = (select auth.uid())
  ));

create table if not exists public.post_awards (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  award_type text not null check (award_type in ('lemon','star','helpful')),
  created_at timestamptz not null default now(),
  unique(post_id,user_id,award_type)
);
alter table public.post_awards enable row level security;
drop policy if exists "post awards are publicly readable" on public.post_awards;
create policy "post awards are publicly readable" on public.post_awards
  for select to anon, authenticated using (true);
drop policy if exists "users give their own awards" on public.post_awards;
create policy "users give their own awards" on public.post_awards
  for insert to authenticated with check (user_id = (select auth.uid()));
drop policy if exists "users remove their own awards" on public.post_awards;
create policy "users remove their own awards" on public.post_awards
  for delete to authenticated using (user_id = (select auth.uid()));
