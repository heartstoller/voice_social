## Supabase Schema Setup

Run this SQL in **Supabase → SQL Editor**:

```sql
-- ============================================
-- DROP ALL EXISTING TABLES (fresh start)
-- ============================================
drop table if exists public.notifications cascade;
drop table if exists public.follows cascade;
drop table if exists public.retapes cascade;
drop table if exists public.likes cascade;
drop table if exists public.comments cascade;
drop table if exists public.recordings cascade;
drop table if exists public.users cascade;

-- ============================================
-- USERS TABLE
-- ============================================
create table public.users (
  id text primary key,
  email text not null,
  "displayName" text,
  "username" text,
  "photoUrl" text,
  "createdAt" timestamp with time zone,
  "lastLoginAt" timestamp with time zone,
  "postCount" integer default 0,
  "followerCount" integer default 0,
  "followingCount" integer default 0,
  bio text,
  followers text[] default '{}',
  following text[] default '{}'
);

-- ============================================
-- RECORDINGS (Posts)
-- Each recording is a post with social metadata
-- ============================================
create table public.recordings (
  id uuid default gen_random_uuid() primary key,
  user_id text not null references public.users(id) on delete cascade,
  storage_path text not null,
  download_url text not null,
  duration_seconds integer not null,
  caption text,
  file_name text,
  fingerprint text,
  watermarked_path text,
  like_count integer default 0,
  comment_count integer default 0,
  retape_count integer default 0,
  created_at timestamp with time zone default now()
);

-- ============================================
-- VOICE COMMENTS
-- ============================================
create table public.comments (
  id uuid default gen_random_uuid() primary key,
  post_id uuid not null references public.recordings(id) on delete cascade,
  user_id text not null references public.users(id) on delete cascade,
  storage_path text not null,
  download_url text not null,
  duration_seconds integer not null,
  created_at timestamp with time zone default now()
);

-- ============================================
-- LIKES
-- ============================================
create table public.likes (
  id uuid default gen_random_uuid() primary key,
  post_id uuid not null references public.recordings(id) on delete cascade,
  user_id text not null references public.users(id) on delete cascade,
  created_at timestamp with time zone default now(),
  unique(post_id, user_id)
);

-- ============================================
-- RETAPES (Reposts)
-- ============================================
create table public.retapes (
  id uuid default gen_random_uuid() primary key,
  post_id uuid not null references public.recordings(id) on delete cascade,
  user_id text not null references public.users(id) on delete cascade,
  created_at timestamp with time zone default now(),
  unique(post_id, user_id)
);

-- ============================================
-- FOLLOWS
-- ============================================
create table public.follows (
  id uuid default gen_random_uuid() primary key,
  follower_id text not null references public.users(id) on delete cascade,
  following_id text not null references public.users(id) on delete cascade,
  created_at timestamp with time zone default now(),
  unique(follower_id, following_id)
);

-- ============================================
-- NOTIFICATIONS
-- ============================================
create table public.notifications (
  id uuid default gen_random_uuid() primary key,
  user_id text not null references public.users(id) on delete cascade,
  actor_id text not null references public.users(id) on delete cascade,
  type text not null check (type in ('like', 'comment', 'retape', 'follow')),
  post_id uuid references public.recordings(id) on delete cascade,
  read boolean default false,
  created_at timestamp with time zone default now()
);

-- ============================================
-- INDEXES
-- ============================================
create index idx_recordings_user_id on public.recordings(user_id);
create index idx_recordings_created_at on public.recordings(created_at desc);
create index idx_comments_post_id on public.comments(post_id);
create index idx_likes_post_id on public.likes(post_id);
create index idx_likes_user_id on public.likes(user_id);
create index idx_retapes_post_id on public.retapes(post_id);
create index idx_follows_follower on public.follows(follower_id);
create index idx_follows_following on public.follows(following_id);
create index idx_notifications_user on public.notifications(user_id);
create index idx_notifications_unread on public.notifications(user_id, read);

-- ============================================
-- ROW LEVEL SECURITY (permissive for dev)
-- ============================================
alter table public.users enable row level security;
alter table public.recordings enable row level security;
alter table public.comments enable row level security;
alter table public.likes enable row level security;
alter table public.retapes enable row level security;
alter table public.follows enable row level security;
alter table public.notifications enable row level security;

create policy "Allow all for authenticated"
  on public.users for all to authenticated
  using (true) with check (true);

create policy "Allow all for authenticated"
  on public.recordings for all to authenticated
  using (true) with check (true);

create policy "Allow all for authenticated"
  on public.comments for all to authenticated
  using (true) with check (true);

create policy "Allow all for authenticated"
  on public.likes for all to authenticated
  using (true) with check (true);

create policy "Allow all for authenticated"
  on public.retapes for all to authenticated
  using (true) with check (true);

create policy "Allow all for authenticated"
  on public.follows for all to authenticated
  using (true) with check (true);

create policy "Allow all for authenticated"
  on public.notifications for all to authenticated
  using (true) with check (true);

-- ============================================
-- ENABLE REALTIME (for live feed)
-- ============================================
alter publication supabase_realtime add table public.recordings;
alter publication supabase_realtime add table public.comments;
alter publication supabase_realtime add table public.likes;
alter publication supabase_realtime add table public.retapes;
alter publication supabase_realtime add table public.notifications;
```

### Storage Buckets

Create in **Supabase → Storage**:

1. **Bucket: `recordings`** — Public bucket, for audio posts and voice comments
2. **Bucket: `avatars`** — Public bucket, for profile pictures
