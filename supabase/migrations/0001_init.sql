-- yfmp_0001_init: tables for YFMP sync (spec 06 §4). Generated from
-- lib/data/db/database.dart; column names match the local SQLite tables.

create sequence if not exists yfmp_seq;

create table if not exists yfmp_meta (key text primary key, value text not null);
insert into yfmp_meta(key, value) values ('schema_version', '1')
  on conflict (key) do update set value = excluded.value;
alter table yfmp_meta enable row level security;
drop policy if exists yfmp_meta_read on yfmp_meta;
create policy yfmp_meta_read on yfmp_meta for select to authenticated using (true);

create or replace function yfmp_lww() returns trigger language plpgsql as $$
begin
  if tg_op = 'UPDATE' and new.hlc <= old.hlc then
    return null;
  end if;
  new.server_seq := nextval('yfmp_seq');
  new.user_id := auth.uid();
  return new;
end $$;

create table if not exists yfmp_tracks (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  source text not null,
  title text not null,
  artists_json text not null default '[]',
  album_id text,
  album_title text,
  duration_ms bigint,
  artwork_url text,
  explicit boolean not null default false,
  year bigint,
  track_no bigint,
  disc_no bigint,
  loudness_db double precision,
  local_device_id text,
  local_rel_path text,
  codec text,
  bitrate bigint,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, id)
);
create index if not exists yfmp_tracks_seq on yfmp_tracks (user_id, server_seq);
drop trigger if exists yfmp_tracks_lww on yfmp_tracks;
create trigger yfmp_tracks_lww before insert or update on yfmp_tracks for each row execute function yfmp_lww();
alter table yfmp_tracks enable row level security;
drop policy if exists yfmp_own on yfmp_tracks;
create policy yfmp_own on yfmp_tracks for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_albums (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  title text not null,
  artists_json text not null default '[]',
  year bigint,
  type text not null default 'album',
  artwork_url text,
  track_count bigint,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, id)
);
create index if not exists yfmp_albums_seq on yfmp_albums (user_id, server_seq);
drop trigger if exists yfmp_albums_lww on yfmp_albums;
create trigger yfmp_albums_lww before insert or update on yfmp_albums for each row execute function yfmp_lww();
alter table yfmp_albums enable row level security;
drop policy if exists yfmp_own on yfmp_albums;
create policy yfmp_own on yfmp_albums for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_artists (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  name text not null,
  thumbnail_url text,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, id)
);
create index if not exists yfmp_artists_seq on yfmp_artists (user_id, server_seq);
drop trigger if exists yfmp_artists_lww on yfmp_artists;
create trigger yfmp_artists_lww before insert or update on yfmp_artists for each row execute function yfmp_lww();
alter table yfmp_artists enable row level security;
drop policy if exists yfmp_own on yfmp_artists;
create policy yfmp_own on yfmp_artists for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_likes (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  track_id text not null,
  liked_at bigint not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, track_id)
);
create index if not exists yfmp_likes_seq on yfmp_likes (user_id, server_seq);
drop trigger if exists yfmp_likes_lww on yfmp_likes;
create trigger yfmp_likes_lww before insert or update on yfmp_likes for each row execute function yfmp_lww();
alter table yfmp_likes enable row level security;
drop policy if exists yfmp_own on yfmp_likes;
create policy yfmp_own on yfmp_likes for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_saved_tracks (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  track_id text not null,
  saved_at bigint not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, track_id)
);
create index if not exists yfmp_saved_tracks_seq on yfmp_saved_tracks (user_id, server_seq);
drop trigger if exists yfmp_saved_tracks_lww on yfmp_saved_tracks;
create trigger yfmp_saved_tracks_lww before insert or update on yfmp_saved_tracks for each row execute function yfmp_lww();
alter table yfmp_saved_tracks enable row level security;
drop policy if exists yfmp_own on yfmp_saved_tracks;
create policy yfmp_own on yfmp_saved_tracks for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_saved_albums (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  album_id text not null,
  saved_at bigint not null,
  pinned_at bigint,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, album_id)
);
create index if not exists yfmp_saved_albums_seq on yfmp_saved_albums (user_id, server_seq);
drop trigger if exists yfmp_saved_albums_lww on yfmp_saved_albums;
create trigger yfmp_saved_albums_lww before insert or update on yfmp_saved_albums for each row execute function yfmp_lww();
alter table yfmp_saved_albums enable row level security;
drop policy if exists yfmp_own on yfmp_saved_albums;
create policy yfmp_own on yfmp_saved_albums for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_followed_artists (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  artist_id text not null,
  followed_at bigint not null,
  pinned_at bigint,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, artist_id)
);
create index if not exists yfmp_followed_artists_seq on yfmp_followed_artists (user_id, server_seq);
drop trigger if exists yfmp_followed_artists_lww on yfmp_followed_artists;
create trigger yfmp_followed_artists_lww before insert or update on yfmp_followed_artists for each row execute function yfmp_lww();
alter table yfmp_followed_artists enable row level security;
drop policy if exists yfmp_own on yfmp_followed_artists;
create policy yfmp_own on yfmp_followed_artists for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_playlists (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  name text not null,
  description text,
  cover_mode text not null default 'auto',
  cover_object text,
  source_ref text,
  source_synced_at bigint,
  pinned_at bigint,
  created_at bigint not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, id)
);
create index if not exists yfmp_playlists_seq on yfmp_playlists (user_id, server_seq);
drop trigger if exists yfmp_playlists_lww on yfmp_playlists;
create trigger yfmp_playlists_lww before insert or update on yfmp_playlists for each row execute function yfmp_lww();
alter table yfmp_playlists enable row level security;
drop policy if exists yfmp_own on yfmp_playlists;
create policy yfmp_own on yfmp_playlists for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_playlist_items (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  playlist_id text not null,
  track_id text not null,
  position text not null,
  added_at bigint not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, id)
);
create index if not exists yfmp_playlist_items_seq on yfmp_playlist_items (user_id, server_seq);
drop trigger if exists yfmp_playlist_items_lww on yfmp_playlist_items;
create trigger yfmp_playlist_items_lww before insert or update on yfmp_playlist_items for each row execute function yfmp_lww();
alter table yfmp_playlist_items enable row level security;
drop policy if exists yfmp_own on yfmp_playlist_items;
create policy yfmp_own on yfmp_playlist_items for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_history (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  track_id text not null,
  started_at bigint not null,
  ms_played bigint not null default 0,
  counted boolean not null default false,
  context_type text,
  context_id text,
  device_id text not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, id)
);
create index if not exists yfmp_history_seq on yfmp_history (user_id, server_seq);
drop trigger if exists yfmp_history_lww on yfmp_history;
create trigger yfmp_history_lww before insert or update on yfmp_history for each row execute function yfmp_lww();
alter table yfmp_history enable row level security;
drop policy if exists yfmp_own on yfmp_history;
create policy yfmp_own on yfmp_history for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_lyrics_edits (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  track_id text not null,
  kind text not null,
  text text not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, track_id)
);
create index if not exists yfmp_lyrics_edits_seq on yfmp_lyrics_edits (user_id, server_seq);
drop trigger if exists yfmp_lyrics_edits_lww on yfmp_lyrics_edits;
create trigger yfmp_lyrics_edits_lww before insert or update on yfmp_lyrics_edits for each row execute function yfmp_lww();
alter table yfmp_lyrics_edits enable row level security;
drop policy if exists yfmp_own on yfmp_lyrics_edits;
create policy yfmp_own on yfmp_lyrics_edits for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_bookmarks (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  track_id text not null,
  position_ms bigint not null,
  label text,
  created_at bigint not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, id)
);
create index if not exists yfmp_bookmarks_seq on yfmp_bookmarks (user_id, server_seq);
drop trigger if exists yfmp_bookmarks_lww on yfmp_bookmarks;
create trigger yfmp_bookmarks_lww before insert or update on yfmp_bookmarks for each row execute function yfmp_lww();
alter table yfmp_bookmarks enable row level security;
drop policy if exists yfmp_own on yfmp_bookmarks;
create policy yfmp_own on yfmp_bookmarks for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_eq_presets (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  name text not null,
  gains_json text not null,
  preamp_db double precision not null default 0,
  created_at bigint not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, id)
);
create index if not exists yfmp_eq_presets_seq on yfmp_eq_presets (user_id, server_seq);
drop trigger if exists yfmp_eq_presets_lww on yfmp_eq_presets;
create trigger yfmp_eq_presets_lww before insert or update on yfmp_eq_presets for each row execute function yfmp_lww();
alter table yfmp_eq_presets enable row level security;
drop policy if exists yfmp_own on yfmp_eq_presets;
create policy yfmp_own on yfmp_eq_presets for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_saved_queues (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  name text not null,
  track_ids_json text not null,
  created_at bigint not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, id)
);
create index if not exists yfmp_saved_queues_seq on yfmp_saved_queues (user_id, server_seq);
drop trigger if exists yfmp_saved_queues_lww on yfmp_saved_queues;
create trigger yfmp_saved_queues_lww before insert or update on yfmp_saved_queues for each row execute function yfmp_lww();
alter table yfmp_saved_queues enable row level security;
drop policy if exists yfmp_own on yfmp_saved_queues;
create policy yfmp_own on yfmp_saved_queues for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_search_history (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  kind text not null,
  value text not null,
  label text not null,
  at bigint not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, id)
);
create index if not exists yfmp_search_history_seq on yfmp_search_history (user_id, server_seq);
drop trigger if exists yfmp_search_history_lww on yfmp_search_history;
create trigger yfmp_search_history_lww before insert or update on yfmp_search_history for each row execute function yfmp_lww();
alter table yfmp_search_history enable row level security;
drop policy if exists yfmp_own on yfmp_search_history;
create policy yfmp_own on yfmp_search_history for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_taste_seeds (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  artist_id text not null,
  name text not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, artist_id)
);
create index if not exists yfmp_taste_seeds_seq on yfmp_taste_seeds (user_id, server_seq);
drop trigger if exists yfmp_taste_seeds_lww on yfmp_taste_seeds;
create trigger yfmp_taste_seeds_lww before insert or update on yfmp_taste_seeds for each row execute function yfmp_lww();
alter table yfmp_taste_seeds enable row level security;
drop policy if exists yfmp_own on yfmp_taste_seeds;
create policy yfmp_own on yfmp_taste_seeds for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_settings_synced (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  key text not null,
  value_json text not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, key)
);
create index if not exists yfmp_settings_synced_seq on yfmp_settings_synced (user_id, server_seq);
drop trigger if exists yfmp_settings_synced_lww on yfmp_settings_synced;
create trigger yfmp_settings_synced_lww before insert or update on yfmp_settings_synced for each row execute function yfmp_lww();
alter table yfmp_settings_synced enable row level security;
drop policy if exists yfmp_own on yfmp_settings_synced;
create policy yfmp_own on yfmp_settings_synced for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_devices (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  name text not null,
  platform text not null,
  app_version text not null,
  last_seen_at bigint not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, id)
);
create index if not exists yfmp_devices_seq on yfmp_devices (user_id, server_seq);
drop trigger if exists yfmp_devices_lww on yfmp_devices;
create trigger yfmp_devices_lww before insert or update on yfmp_devices for each row execute function yfmp_lww();
alter table yfmp_devices enable row level security;
drop policy if exists yfmp_own on yfmp_devices;
create policy yfmp_own on yfmp_devices for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists yfmp_playback_snapshots (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  device_id text not null,
  track_id text,
  position_ms bigint not null default 0,
  queue_json text not null default '{}',
  shuffle boolean not null default false,
  repeat text not null default 'off',
  at bigint not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null default '',
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, device_id)
);
create index if not exists yfmp_playback_snapshots_seq on yfmp_playback_snapshots (user_id, server_seq);
drop trigger if exists yfmp_playback_snapshots_lww on yfmp_playback_snapshots;
create trigger yfmp_playback_snapshots_lww before insert or update on yfmp_playback_snapshots for each row execute function yfmp_lww();
alter table yfmp_playback_snapshots enable row level security;
drop policy if exists yfmp_own on yfmp_playback_snapshots;
create policy yfmp_own on yfmp_playback_snapshots for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Realtime authorization for the private Connect channel yfmp:<user id>.
drop policy if exists yfmp_connect_read on realtime.messages;
create policy yfmp_connect_read on realtime.messages for select to authenticated
  using (realtime.topic() = 'yfmp:' || auth.uid()::text);
drop policy if exists yfmp_connect_write on realtime.messages;
create policy yfmp_connect_write on realtime.messages for insert to authenticated
  with check (realtime.topic() = 'yfmp:' || auth.uid()::text);

-- Custom playlist covers, one folder per user.
insert into storage.buckets (id, name, public) values ('yfmp-covers', 'yfmp-covers', false)
  on conflict (id) do nothing;
drop policy if exists yfmp_covers on storage.objects;
create policy yfmp_covers on storage.objects for all to authenticated
  using (bucket_id = 'yfmp-covers' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'yfmp-covers' and (storage.foldername(name))[1] = auth.uid()::text);
