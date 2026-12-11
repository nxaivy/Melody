-- Melody-only social tables. Existing Carbyne tables are intentionally untouched.

create table if not exists public.melody_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  display_name text not null default '',
  bio text not null default '',
  avatar_path text,
  banner_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint melody_profiles_username_length check (username is null or char_length(username) between 3 and 24),
  constraint melody_profiles_username_format check (username is null or username ~ '^[a-zA-Z0-9_]+$'),
  constraint melody_profiles_display_name_length check (char_length(display_name) <= 40),
  constraint melody_profiles_bio_length check (char_length(bio) <= 160)
);

create table if not exists public.melody_follows (
  follower_id uuid not null references auth.users(id) on delete cascade,
  following_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (follower_id, following_id),
  constraint melody_follows_no_self_follow check (follower_id <> following_id)
);

create table if not exists public.melody_posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references auth.users(id) on delete cascade,
  media_path text not null,
  media_type text not null check (media_type in ('image','video')),
  caption text not null default '',
  created_at timestamptz not null default now(),
  constraint melody_posts_caption_length check (char_length(caption) <= 500)
);

create table if not exists public.melody_post_likes (
  post_id uuid not null references public.melody_posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create index if not exists melody_follows_following_idx on public.melody_follows(following_id);
create index if not exists melody_posts_author_created_idx on public.melody_posts(author_id, created_at desc);
create index if not exists melody_post_likes_user_idx on public.melody_post_likes(user_id);

alter table public.melody_profiles enable row level security;
alter table public.melody_follows enable row level security;
alter table public.melody_posts enable row level security;
alter table public.melody_post_likes enable row level security;

grant select, insert, update on public.melody_profiles to authenticated;
grant select, insert, delete on public.melody_follows to authenticated;
grant select, insert, update, delete on public.melody_posts to authenticated;
grant select, insert, delete on public.melody_post_likes to authenticated;

create policy "Melody profiles visible to signed-in users"
on public.melody_profiles for select to authenticated using (true);
create policy "Users create their own Melody profile"
on public.melody_profiles for insert to authenticated
with check ((select auth.uid()) = id);
create policy "Users update their own Melody profile"
on public.melody_profiles for update to authenticated
using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

create policy "Signed-in users can view Melody follows"
on public.melody_follows for select to authenticated using (true);
create policy "Users follow from their own account"
on public.melody_follows for insert to authenticated
with check ((select auth.uid()) = follower_id and follower_id <> following_id);
create policy "Users unfollow from their own account"
on public.melody_follows for delete to authenticated
using ((select auth.uid()) = follower_id);

create policy "Signed-in users can view Melody posts"
on public.melody_posts for select to authenticated using (true);
create policy "Users create their own Melody posts"
on public.melody_posts for insert to authenticated
with check ((select auth.uid()) = author_id);
create policy "Users update their own Melody posts"
on public.melody_posts for update to authenticated
using ((select auth.uid()) = author_id)
with check ((select auth.uid()) = author_id);
create policy "Users delete their own Melody posts"
on public.melody_posts for delete to authenticated
using ((select auth.uid()) = author_id);

create policy "Signed-in users can view Melody post likes"
on public.melody_post_likes for select to authenticated using (true);
create policy "Users like posts as themselves"
on public.melody_post_likes for insert to authenticated
with check ((select auth.uid()) = user_id);
create policy "Users remove their own Melody likes"
on public.melody_post_likes for delete to authenticated
using ((select auth.uid()) = user_id);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('melody-media', 'melody-media', false, 52428800, array['image/jpeg','image/png','image/webp','video/mp4','video/quicktime'])
on conflict (id) do nothing;

create policy "Signed-in users can read Melody media"
on storage.objects for select to authenticated
using (bucket_id = 'melody-media');
create policy "Users upload to their own Melody folder"
on storage.objects for insert to authenticated
with check (bucket_id = 'melody-media' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "Users update their own Melody media"
on storage.objects for update to authenticated
using (bucket_id = 'melody-media' and (storage.foldername(name))[1] = (select auth.uid())::text)
with check (bucket_id = 'melody-media' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "Users delete their own Melody media"
on storage.objects for delete to authenticated
using (bucket_id = 'melody-media' and (storage.foldername(name))[1] = (select auth.uid())::text);
