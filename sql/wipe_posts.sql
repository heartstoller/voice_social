-- Wipe all posts and metadata, reset counts
-- Storage files in the 'recordings' bucket must be deleted manually from Supabase Dashboard

delete from public.recordings;  -- cascades to likes, comments, retapes, and notifications with post_id
delete from public.notifications;  -- remaining notifications (follows, etc.)

update public.users set
  "postCount" = 0,
  "followerCount" = 0,
  "followingCount" = 0;
