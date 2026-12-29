-- ════════════════════════════════════════════════════════
-- Agent access (Hermes via MCP) — run once in Supabase SQL Editor
-- ════════════════════════════════════════════════════════
CREATE TABLE IF NOT EXISTS agent_keys (
  id           BIGSERIAL PRIMARY KEY,
  user_id      UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  key_hash     TEXT UNIQUE NOT NULL,
  label        TEXT DEFAULT 'Hermes',
  created_at   TIMESTAMPTZ DEFAULT NOW(),
  last_used_at TIMESTAMPTZ
);
ALTER TABLE agent_keys ENABLE ROW LEVEL SECURITY;
-- The app only reads its own rows (to show status); keys are created by the server
CREATE POLICY "agent_keys_select_own" ON agent_keys FOR SELECT USING (auth.uid() = user_id);

-- One key per agent (Hermes / Claude / Muse) + activity log of changes made by agents
CREATE TABLE IF NOT EXISTS agent_activity (
  id         BIGSERIAL PRIMARY KEY,
  user_id    UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  agent      TEXT NOT NULL,
  tool       TEXT NOT NULL,
  args       JSONB DEFAULT '{}'::jsonb,
  result     TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS agent_activity_user_time ON agent_activity (user_id, created_at DESC);
ALTER TABLE agent_activity ENABLE ROW LEVEL SECURITY;
CREATE POLICY "agent_activity_select_own" ON agent_activity FOR SELECT USING (auth.uid() = user_id);
