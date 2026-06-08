-- Belay — initial schema
-- Core entities from the Belay PRD (Section 6: Data Model).
-- Target: Supabase Postgres (Singapore region, ap-southeast-1).
--
-- Conventions:
--   * public.users.id is 1:1 with auth.users.id (Supabase Auth).
--   * All tables enable Row Level Security (RLS). Baseline policies are
--     provided below; tighten per-module before production launch.

-- ---------------------------------------------------------------------------
-- Extensions
-- ---------------------------------------------------------------------------
create extension if not exists "pgcrypto"; -- gen_random_uuid()

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------
create type user_role as enum ('facilitator', 'provider', 'admin');
create type profile_visibility as enum ('public', 'connections', 'private');
create type verification_status as enum ('pending', 'verified', 'rejected');
create type hours_verification_status as enum ('self_reported', 'provider_confirmed');
create type eligibility_status as enum ('authorized', 'pending', 'blocked');
create type job_status as enum ('draft', 'open', 'filled', 'cancelled', 'completed');
create type application_status as enum ('applied', 'accepted', 'declined', 'withdrawn');
create type review_role as enum ('facilitator_reviewing_provider', 'provider_reviewing_facilitator');
create type camp_status as enum ('planning', 'active', 'completed', 'cancelled');
create type consent_status as enum ('pending', 'granted', 'declined');
create type swimming_ability as enum ('none', 'beginner', 'confident');
create type audit_action as enum ('insert', 'update', 'delete');

-- Activity types — draft list from PRD Appendix A (pending official matrix).
create type activity_type as enum (
  'abseiling',
  'high_ropes',
  'sea_kayaking',
  'flatwater_kayaking',
  'rock_climbing_top_rope',
  'trekking',
  'camping',
  'orienteering'
);

-- Certification types — draft list from PRD Appendix B.
create type cert_type as enum (
  'standard_first_aid',
  'wilderness_first_aid',
  'kayak_1_star',
  'kayak_2_star',
  'kayak_3_star',
  'abseil_level_1',
  'abseil_level_2',
  'climbing_level_1',
  'climbing_level_2',
  'high_ropes_facilitator',
  'lifeguard',
  'activity_leadership_assessment'
);

-- ---------------------------------------------------------------------------
-- Shared helper: keep updated_at fresh
-- ---------------------------------------------------------------------------
create or replace function set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- users
-- ---------------------------------------------------------------------------
create table users (
  id uuid primary key references auth.users (id) on delete cascade,
  email text unique not null,
  role user_role not null default 'facilitator',
  full_name text,
  phone text,
  singpass_verified boolean not null default false,
  profile_visibility profile_visibility not null default 'public',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger users_set_updated_at
  before update on users
  for each row execute function set_updated_at();

-- ---------------------------------------------------------------------------
-- certs
-- ---------------------------------------------------------------------------
create table certs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id) on delete cascade,
  cert_type cert_type not null,
  issuer text,
  issue_date date,
  expiry_date date,
  document_url text,
  verified_status verification_status not null default 'pending',
  verified_by uuid references users (id),
  rejection_reason text,
  audit_trail jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

create index certs_user_id_idx on certs (user_id);
create index certs_expiry_date_idx on certs (expiry_date);

-- ---------------------------------------------------------------------------
-- jobs (referenced by hours, so created before hours)
-- ---------------------------------------------------------------------------
create table jobs (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references users (id) on delete cascade,
  activity_type activity_type not null,
  required_certs cert_type[] not null default '{}',
  date_start date,
  date_end date,
  location text,
  rate numeric(10, 2),
  slots integer not null default 1,
  status job_status not null default 'draft',
  booked_user_id uuid references users (id),
  created_at timestamptz not null default now()
);

create index jobs_provider_id_idx on jobs (provider_id);
create index jobs_status_idx on jobs (status);
create index jobs_activity_type_idx on jobs (activity_type);

-- ---------------------------------------------------------------------------
-- hours
-- ---------------------------------------------------------------------------
create table hours (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id) on delete cascade,
  activity_type activity_type not null,
  hours numeric(6, 2) not null,
  date date not null,
  provider_id uuid references users (id),
  job_id uuid references jobs (id),
  verification_status hours_verification_status not null default 'self_reported',
  notes text,
  created_at timestamptz not null default now()
);

create index hours_user_id_idx on hours (user_id);

-- ---------------------------------------------------------------------------
-- pathways (career prerequisite matrix)
-- ---------------------------------------------------------------------------
create table pathways (
  id uuid primary key default gen_random_uuid(),
  target_activity activity_type not null,
  required_certs cert_type[] not null default '{}',
  required_hours integer not null default 0,
  required_hour_activity_types activity_type[] not null default '{}',
  description text
);

-- ---------------------------------------------------------------------------
-- eligibility (computed authorization per user per activity)
-- ---------------------------------------------------------------------------
create table eligibility (
  user_id uuid not null references users (id) on delete cascade,
  activity_type activity_type not null,
  status eligibility_status not null default 'pending',
  reason text,
  computed_at timestamptz not null default now(),
  primary key (user_id, activity_type)
);

-- ---------------------------------------------------------------------------
-- applications
-- ---------------------------------------------------------------------------
create table applications (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references jobs (id) on delete cascade,
  facilitator_id uuid not null references users (id) on delete cascade,
  status application_status not null default 'applied',
  applied_at timestamptz not null default now(),
  unique (job_id, facilitator_id)
);

create index applications_job_id_idx on applications (job_id);
create index applications_facilitator_id_idx on applications (facilitator_id);

-- ---------------------------------------------------------------------------
-- reviews
-- ---------------------------------------------------------------------------
create table reviews (
  id uuid primary key default gen_random_uuid(),
  reviewer_id uuid not null references users (id) on delete cascade,
  reviewee_id uuid not null references users (id) on delete cascade,
  role review_role not null,
  rating integer not null check (rating between 1 and 5),
  categories jsonb not null default '{}'::jsonb,
  text text,
  created_at timestamptz not null default now()
);

create index reviews_reviewee_id_idx on reviews (reviewee_id);

-- ---------------------------------------------------------------------------
-- camps
-- ---------------------------------------------------------------------------
create table camps (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references users (id) on delete cascade,
  name text not null,
  date_start date,
  date_end date,
  location text,
  status camp_status not null default 'planning',
  created_at timestamptz not null default now()
);

create index camps_provider_id_idx on camps (provider_id);

-- ---------------------------------------------------------------------------
-- camp_schedules
-- ---------------------------------------------------------------------------
create table camp_schedules (
  id uuid primary key default gen_random_uuid(),
  camp_id uuid not null references camps (id) on delete cascade,
  activity_type activity_type not null,
  group_name text,
  time_slot_start timestamptz,
  time_slot_end timestamptz,
  venue text,
  facilitator_id uuid references users (id),
  created_at timestamptz not null default now()
);

create index camp_schedules_camp_id_idx on camp_schedules (camp_id);

-- ---------------------------------------------------------------------------
-- participants
-- ---------------------------------------------------------------------------
create table participants (
  id uuid primary key default gen_random_uuid(),
  camp_id uuid not null references camps (id) on delete cascade,
  full_name text not null,
  school_id text,
  group_name text,
  medical_notes text,
  dietary_notes text,
  emergency_contact text,
  consent_status consent_status not null default 'pending',
  swimming_ability swimming_ability,
  created_at timestamptz not null default now()
);

create index participants_camp_id_idx on participants (camp_id);

-- ---------------------------------------------------------------------------
-- audit_logs (immutable; PDPA requirement NF5)
-- ---------------------------------------------------------------------------
create table audit_logs (
  id bigserial primary key,
  table_name text not null,
  record_id uuid,
  action audit_action not null,
  old_data jsonb,
  new_data jsonb,
  actor_id uuid references users (id),
  "timestamp" timestamptz not null default now()
);

create index audit_logs_table_record_idx on audit_logs (table_name, record_id);

-- Generic audit trigger. Attach to tables whose changes must be logged.
create or replace function record_audit_log()
returns trigger
language plpgsql
security definer
as $$
declare
  rec_id uuid;
begin
  if (tg_op = 'DELETE') then
    rec_id := (old.id)::uuid;
    insert into audit_logs (table_name, record_id, action, old_data, actor_id)
    values (tg_table_name, rec_id, 'delete', to_jsonb(old), auth.uid());
    return old;
  elsif (tg_op = 'UPDATE') then
    rec_id := (new.id)::uuid;
    insert into audit_logs (table_name, record_id, action, old_data, new_data, actor_id)
    values (tg_table_name, rec_id, 'update', to_jsonb(old), to_jsonb(new), auth.uid());
    return new;
  else
    rec_id := (new.id)::uuid;
    insert into audit_logs (table_name, record_id, action, new_data, actor_id)
    values (tg_table_name, rec_id, 'insert', to_jsonb(new), auth.uid());
    return new;
  end if;
end;
$$;

create trigger certs_audit
  after insert or update or delete on certs
  for each row execute function record_audit_log();

create trigger jobs_audit
  after insert or update or delete on jobs
  for each row execute function record_audit_log();

create trigger applications_audit
  after insert or update or delete on applications
  for each row execute function record_audit_log();

-- ---------------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------------
-- Baseline policies for the scaffold. These cover "owners manage their own
-- rows" plus public read of public profiles. Marketplace/camp visibility
-- rules (PRD B2, B8, L7, R5) should be expanded per module before launch.

alter table users enable row level security;
alter table certs enable row level security;
alter table hours enable row level security;
alter table pathways enable row level security;
alter table eligibility enable row level security;
alter table jobs enable row level security;
alter table applications enable row level security;
alter table reviews enable row level security;
alter table camps enable row level security;
alter table camp_schedules enable row level security;
alter table participants enable row level security;
alter table audit_logs enable row level security;

-- users: read own row + public profiles; update own row.
create policy users_select_self_or_public on users
  for select using (auth.uid() = id or profile_visibility = 'public');
create policy users_insert_self on users
  for insert with check (auth.uid() = id);
create policy users_update_self on users
  for update using (auth.uid() = id);

-- certs / hours / eligibility: owner-scoped.
create policy certs_owner on certs
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy hours_owner on hours
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy eligibility_owner on eligibility
  for select using (auth.uid() = user_id);

-- pathways: readable by all authenticated users (reference data).
create policy pathways_read on pathways
  for select using (auth.role() = 'authenticated');

-- jobs: providers manage their own; open jobs readable by all authenticated.
create policy jobs_provider_manage on jobs
  for all using (auth.uid() = provider_id) with check (auth.uid() = provider_id);
create policy jobs_read_open on jobs
  for select using (status = 'open' or auth.uid() = provider_id);

-- applications: facilitator who applied, or provider who owns the job.
create policy applications_facilitator on applications
  for all using (auth.uid() = facilitator_id) with check (auth.uid() = facilitator_id);
create policy applications_provider_read on applications
  for select using (
    exists (select 1 from jobs j where j.id = applications.job_id and j.provider_id = auth.uid())
  );

-- reviews: anyone authenticated can read; reviewer manages their own.
create policy reviews_read on reviews
  for select using (auth.role() = 'authenticated');
create policy reviews_owner_write on reviews
  for all using (auth.uid() = reviewer_id) with check (auth.uid() = reviewer_id);

-- camps / schedules / participants: scoped to the owning provider.
create policy camps_provider on camps
  for all using (auth.uid() = provider_id) with check (auth.uid() = provider_id);
create policy camp_schedules_provider on camp_schedules
  for all using (
    exists (select 1 from camps c where c.id = camp_schedules.camp_id and c.provider_id = auth.uid())
  ) with check (
    exists (select 1 from camps c where c.id = camp_schedules.camp_id and c.provider_id = auth.uid())
  );
create policy participants_provider on participants
  for all using (
    exists (select 1 from camps c where c.id = participants.camp_id and c.provider_id = auth.uid())
  ) with check (
    exists (select 1 from camps c where c.id = participants.camp_id and c.provider_id = auth.uid())
  );

-- audit_logs: no client writes (only the security-definer trigger). No select
-- policy is defined, so the table is effectively admin/service-role only.
