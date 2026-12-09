/*
# Add missing profile settings columns

1. Context
- The settings page ("Ajustes") and chat read/write profile fields that were
  never created in this database: `user_persona` and the local-AI fields
  (`local_enabled`, `local_base_url`, `local_model`, `local_api_key`).
- Without them, opening Settings fails (the SELECT of unknown columns errors)
  and the page crashes into the "Esta página não carregou" screen.

2. Modified Tables
- `profiles`: adds nullable columns with safe defaults:
  - `user_persona` (text) — the user's own persona used in roleplay scenes.
  - `local_enabled` (boolean, default false) — toggle for the user's own local model.
  - `local_base_url` (text) — local API base URL (Ollama / LM Studio).
  - `local_model` (text) — local model name.
  - `local_api_key` (text) — optional local API key.

3. Security
- No RLS changes; existing owner-scoped policies on `profiles` still apply.
- No new grants needed; existing table-level grants cover the new columns.

4. Notes
- Idempotent: uses `ADD COLUMN IF NOT EXISTS`, safe to re-run.
- Additive only; no data is touched or removed.
*/

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS user_persona text,
  ADD COLUMN IF NOT EXISTS local_enabled boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS local_base_url text,
  ADD COLUMN IF NOT EXISTS local_model text,
  ADD COLUMN IF NOT EXISTS local_api_key text;
