-- ╔══════════════════════════════════════════════════════════╗
-- ║  LIGHTHOUSE AI — Supabase PostgreSQL Schema             ║
-- ║  Track 2: Campus Intelligence                           ║
-- ╚══════════════════════════════════════════════════════════╝

-- Enable pgvector for semantic scholarship matching
create extension if not exists vector;

-- ─── Profiles ─────────────────────────────────────────────────────────────────
create table profiles (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid references auth.users not null unique,
  full_name       text,
  first_gen       boolean default true,
  income_bracket  text check (income_bracket in ('under-30k','30k-60k','60k-100k','over-100k')),
  zip_code        text,
  career_goal     text,
  year_in_school  text check (year_in_school in ('Freshman','Sophomore','Junior','Senior')),
  monthly_aid     numeric(10,2) default 0,
  hourly_wage     numeric(6,2) default 0,
  work_hours_week integer default 0,
  xp              integer default 0,
  level           integer default 1,
  earned_badges   text[] default '{}',
  created_at      timestamptz default now(),
  updated_at      timestamptz default now()
);

-- Enable RLS
alter table profiles enable row level security;
create policy "Users can manage own profile"
  on profiles for all using (auth.uid() = user_id);

-- ─── Roadmap Steps ────────────────────────────────────────────────────────────
create table roadmap_steps (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid references auth.users not null,
  title        text not null,
  description  text,
  deadline     text,
  category     text check (category in ('Financial','Academic','Networking')),
  is_completed boolean default false,
  is_hidden    boolean default false,  -- "hidden curriculum" steps
  career_goal  text,
  sort_order   integer default 0,
  ai_generated boolean default false,
  created_at   timestamptz default now()
);

alter table roadmap_steps enable row level security;
create policy "Users can manage own steps"
  on roadmap_steps for all using (auth.uid() = user_id);

create index idx_roadmap_user on roadmap_steps(user_id);
create index idx_roadmap_goal on roadmap_steps(career_goal);

-- ─── Wellness Logs ────────────────────────────────────────────────────────────
create table wellness_logs (
  id                  uuid primary key default gen_random_uuid(),
  user_id             uuid references auth.users not null,
  sleep_hours         numeric(4,1),
  stress_level        integer check (stress_level between 1 and 10),
  ate_today           boolean,
  social_connection   boolean,
  wellness_score      integer check (wellness_score between 0 and 100),
  ai_insight          text,
  created_at          timestamptz default now()
);

alter table wellness_logs enable row level security;
create policy "Users can manage own wellness logs"
  on wellness_logs for all using (auth.uid() = user_id);

-- ─── Generated Letters ────────────────────────────────────────────────────────
create table generated_letters (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid references auth.users not null,
  letter_type text not null check (letter_type in ('financial','housing','grade','deans','extension','scholarship')),
  context     text,
  content     text not null,
  word_count  integer generated always as (array_length(string_to_array(trim(content), ' '), 1)) stored,
  created_at  timestamptz default now()
);

alter table generated_letters enable row level security;
create policy "Users can manage own letters"
  on generated_letters for all using (auth.uid() = user_id);

-- ─── Scholarship Matches ──────────────────────────────────────────────────────
-- For future pgvector semantic matching
create table scholarships (
  id           uuid primary key default gen_random_uuid(),
  name         text not null,
  amount       text,
  amount_value numeric(12,2),
  eligibility  jsonb,  -- {first_gen: bool, income_max: int, gpa_min: float, ...}
  deadline     text,
  url          text,
  category     text,
  embedding    vector(1536),  -- for semantic matching via pgvector
  created_at   timestamptz default now()
);

-- Semantic similarity search function
create or replace function match_scholarships (
  query_embedding vector(1536),
  match_threshold float default 0.7,
  match_count int default 10
)
returns table (
  id uuid,
  name text,
  amount text,
  similarity float
)
language sql stable
as $$
  select id, name, amount,
    1 - (embedding <=> query_embedding) as similarity
  from scholarships
  where 1 - (embedding <=> query_embedding) > match_threshold
  order by embedding <=> query_embedding
  limit match_count;
$$;

-- ─── Outreach Emails ─────────────────────────────────────────────────────────
create table outreach_emails (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid references auth.users not null,
  outreach_type text check (outreach_type in ('professor','alumni','recruiter','scholarship')),
  target_name   text,
  context       text,
  content       text not null,
  created_at    timestamptz default now()
);

alter table outreach_emails enable row level security;
create policy "Users can manage own outreach"
  on outreach_emails for all using (auth.uid() = user_id);

-- ─── Document Status ─────────────────────────────────────────────────────────
create table document_vault (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid references auth.users not null unique,
  fafsa        boolean default false,
  transcripts  boolean default false,
  lor_1        boolean default false,
  lor_2        boolean default false,
  resume       boolean default false,
  personal_stmt boolean default false,
  fee_waivers  boolean default false,
  govt_id      boolean default false,
  updated_at   timestamptz default now()
);

alter table document_vault enable row level security;
create policy "Users can manage own vault"
  on document_vault for all using (auth.uid() = user_id);

-- ─── XP Events Audit Log ─────────────────────────────────────────────────────
create table xp_events (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid references auth.users not null,
  points     integer not null,
  reason     text,
  badge_id   text,
  created_at timestamptz default now()
);

alter table xp_events enable row level security;
create policy "Users can view own XP events"
  on xp_events for select using (auth.uid() = user_id);

-- ─── Functions ────────────────────────────────────────────────────────────────
-- Auto-update updated_at
create or replace function update_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_updated_at
  before update on profiles
  for each row execute function update_updated_at();

create trigger vault_updated_at
  before update on document_vault
  for each row execute function update_updated_at();
