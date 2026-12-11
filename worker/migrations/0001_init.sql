-- 챗봇 이용자(이름·이메일·동의 시각)와 대화 기록
CREATE TABLE IF NOT EXISTS visitors (
  id           TEXT PRIMARY KEY,          -- 세션 ID (무작위 토큰)
  name         TEXT NOT NULL,
  email        TEXT NOT NULL,
  consented_at TEXT NOT NULL,             -- 개인정보 수집·이용 동의 시각 (UTC ISO 8601)
  created_at   TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_visitors_created ON visitors (created_at);
CREATE INDEX IF NOT EXISTS idx_visitors_email ON visitors (email);

CREATE TABLE IF NOT EXISTS messages (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id  TEXT NOT NULL REFERENCES visitors (id) ON DELETE CASCADE,
  role        TEXT NOT NULL CHECK (role IN ('user', 'assistant')),
  content     TEXT NOT NULL,
  created_at  TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_messages_session ON messages (session_id, id);
