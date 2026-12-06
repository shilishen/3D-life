-- 3D life · 云数据库表结构
-- 通过 WorkBuddy Cloud Service 的 migrate 模式执行，每次一条语句

CREATE TABLE life_saves (
  id           BIGINT      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  owner_id     TEXT        NOT NULL DEFAULT auth.uid(),
  owner_name   TEXT,
  title        TEXT        NOT NULL,
  seed         BIGINT      NOT NULL,
  state_json   JSONB       NOT NULL,
  age          INTEGER     NOT NULL DEFAULT 22,
  net_equity   NUMERIC     NOT NULL DEFAULT 0,
  phase        TEXT        NOT NULL DEFAULT 'rat',
  origin       TEXT,
  mode         TEXT,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE life_saves IS '3D life 人生账本玩家云存档：每个玩家只能读写自己的存档';

ALTER TABLE life_saves ENABLE ROW LEVEL SECURITY;

GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.life_saves TO authenticated, anon;

CREATE POLICY life_saves_select_own ON life_saves
  FOR SELECT TO authenticated, anon
  USING (owner_id = auth.uid());

CREATE POLICY life_saves_insert_own ON life_saves
  FOR INSERT TO authenticated, anon
  WITH CHECK (owner_id = auth.uid());

CREATE POLICY life_saves_update_own ON life_saves
  FOR UPDATE TO authenticated, anon
  USING (owner_id = auth.uid())
  WITH CHECK (owner_id = auth.uid());

CREATE POLICY life_saves_delete_own ON life_saves
  FOR DELETE TO authenticated, anon
  USING (owner_id = auth.uid());

CREATE INDEX life_saves_owner_updated_idx ON life_saves (owner_id, updated_at DESC);
