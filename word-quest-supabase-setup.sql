-- WORD QUEST: run this whole script once in Supabase > SQL Editor > New query
create table if not exists public.player_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  nickname text not null check (char_length(nickname) between 2 and 24),
  created_at timestamptz not null default now()
);

create table if not exists public.game_scores (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  nickname text not null check (char_length(nickname) between 2 and 24),
  game text not null check (game in ('spell','detective','synonym')),
  score integer not null default 0 check (score >= 0),
  correct_count integer not null default 0 check (correct_count >= 0),
  total_count integer not null default 0 check (total_count >= 0),
  created_at timestamptz not null default now()
);

alter table public.player_profiles enable row level security;
alter table public.game_scores enable row level security;

drop policy if exists "Players can read own profile" on public.player_profiles;
create policy "Players can read own profile" on public.player_profiles
for select to authenticated using (auth.uid() = user_id);

drop policy if exists "Players can insert own profile" on public.player_profiles;
create policy "Players can insert own profile" on public.player_profiles
for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "Players can update own profile" on public.player_profiles;
create policy "Players can update own profile" on public.player_profiles
for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Anyone can read leaderboard scores" on public.game_scores;
create policy "Anyone can read leaderboard scores" on public.game_scores
for select to anon, authenticated using (true);

drop policy if exists "Players can insert own scores" on public.game_scores;
create policy "Players can insert own scores" on public.game_scores
for insert to authenticated with check (auth.uid() = user_id);

create index if not exists game_scores_game_score_idx
on public.game_scores (game, score desc);
create index if not exists game_scores_user_created_idx
on public.game_scores (user_id, created_at desc);
