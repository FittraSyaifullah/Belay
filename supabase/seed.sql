-- Belay — seed reference data (safe to run on a fresh database).
-- Pathways are the career prerequisite matrix (PRD Module 2: Route Card).
-- Values are illustrative drafts pending the official OAE certification matrix.

insert into pathways (target_activity, required_certs, required_hours, required_hour_activity_types, description)
values
  (
    'sea_kayaking',
    array['kayak_3_star', 'standard_first_aid']::cert_type[],
    100,
    array['sea_kayaking', 'flatwater_kayaking']::activity_type[],
    'Lead Facilitator — Sea Kayaking'
  ),
  (
    'abseiling',
    array['abseil_level_2', 'standard_first_aid']::cert_type[],
    60,
    array['abseiling']::activity_type[],
    'Lead Facilitator — Abseiling'
  ),
  (
    'high_ropes',
    array['high_ropes_facilitator', 'standard_first_aid']::cert_type[],
    50,
    array['high_ropes']::activity_type[],
    'Lead Facilitator — High Ropes'
  ),
  (
    'rock_climbing_top_rope',
    array['climbing_level_2', 'standard_first_aid']::cert_type[],
    80,
    array['rock_climbing_top_rope']::activity_type[],
    'Lead Facilitator — Rock Climbing (Top Rope)'
  )
on conflict do nothing;
