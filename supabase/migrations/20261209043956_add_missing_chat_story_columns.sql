/*
# Add missing chat/story columns (alternatives and soft-delete)

1. Context
- The chat page writes `chat_messages.alternatives` (regeneration variants)
  and reads `chats.deleted_at` / `stories.deleted_at` (trash feature). None of
  these columns existed in this database, which would crash those pages the
  same way Settings crashed.

2. Modified Tables
- `chat_messages`: adds `alternatives` (jsonb, not null, default `[]`).
- `chats`: adds `deleted_at` (timestamptz, nullable) plus an index the app's
  trash listing uses.
- `stories`: adds `deleted_at` (timestamptz, nullable).

3. Security
- No RLS changes; existing owner-scoped policies still apply.

4. Notes
- Idempotent: `ADD COLUMN IF NOT EXISTS` / `CREATE INDEX IF NOT EXISTS`.
- Additive only; no data is touched or removed.
*/

ALTER TABLE public.chat_messages ADD COLUMN IF NOT EXISTS alternatives jsonb NOT NULL DEFAULT '[]'::jsonb;

ALTER TABLE public.chats ADD COLUMN IF NOT EXISTS deleted_at timestamptz;
CREATE INDEX IF NOT EXISTS chats_user_trash_updated_idx ON public.chats (user_id, deleted_at, updated_at DESC);

ALTER TABLE public.stories ADD COLUMN IF NOT EXISTS deleted_at timestamptz;
