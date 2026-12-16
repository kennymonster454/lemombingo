-- Only the kenny account may publish with the LemonBingo Official label.
create or replace function public.enforce_lemonbingo_official_author()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  if new.author_label = 'LemonBingo Official' then
    if new.user_id is distinct from auth.uid()
       or not exists (
         select 1
         from public.profiles p
         where p.id = new.user_id
           and lower(p.username) = 'kenny'
       ) then
      new.author_label := null;
    end if;
  else
    -- Do not allow other custom author labels to impersonate accounts.
    new.author_label := null;
  end if;
  return new;
end;
$$;

drop trigger if exists enforce_lemonbingo_official_author on public.posts;
create trigger enforce_lemonbingo_official_author
before insert or update of author_label, user_id on public.posts
for each row execute function public.enforce_lemonbingo_official_author();

-- Remove old official labels from posts not owned by kenny.
update public.posts p
set author_label = null
where p.author_label = 'LemonBingo Official'
  and not exists (
    select 1 from public.profiles pr
    where pr.id = p.user_id and lower(pr.username) = 'kenny'
  );
