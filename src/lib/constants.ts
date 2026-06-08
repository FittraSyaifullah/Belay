/**
 * Shared domain constants for Belay.
 * Mirrors the enum values defined in the database schema
 * (supabase/migrations/0001_init.sql). Keep these in sync.
 */

export const USER_ROLES = ["facilitator", "provider", "admin"] as const;
export type UserRole = (typeof USER_ROLES)[number];

export const PROFILE_VISIBILITY = ["public", "connections", "private"] as const;
export type ProfileVisibility = (typeof PROFILE_VISIBILITY)[number];

export const VERIFICATION_STATUS = ["pending", "verified", "rejected"] as const;
export type VerificationStatus = (typeof VERIFICATION_STATUS)[number];

// Activity types — draft list from PRD Appendix A (pending official matrix).
export const ACTIVITY_TYPES = [
  "abseiling",
  "high_ropes",
  "sea_kayaking",
  "flatwater_kayaking",
  "rock_climbing_top_rope",
  "trekking",
  "camping",
  "orienteering",
] as const;
export type ActivityType = (typeof ACTIVITY_TYPES)[number];

// Certification types — draft list from PRD Appendix B.
export const CERT_TYPES = [
  "standard_first_aid",
  "wilderness_first_aid",
  "kayak_1_star",
  "kayak_2_star",
  "kayak_3_star",
  "abseil_level_1",
  "abseil_level_2",
  "climbing_level_1",
  "climbing_level_2",
  "high_ropes_facilitator",
  "lifeguard",
  "activity_leadership_assessment",
] as const;
export type CertType = (typeof CERT_TYPES)[number];

export const ELIGIBILITY_STATUS = ["authorized", "pending", "blocked"] as const;
export type EligibilityStatus = (typeof ELIGIBILITY_STATUS)[number];

export const JOB_STATUS = [
  "draft",
  "open",
  "filled",
  "cancelled",
  "completed",
] as const;
export type JobStatus = (typeof JOB_STATUS)[number];

export const APPLICATION_STATUS = [
  "applied",
  "accepted",
  "declined",
  "withdrawn",
] as const;
export type ApplicationStatus = (typeof APPLICATION_STATUS)[number];

export const CAMP_STATUS = [
  "planning",
  "active",
  "completed",
  "cancelled",
] as const;
export type CampStatus = (typeof CAMP_STATUS)[number];
