-- 093_price_hi_lead_ask.sql — 5.18.109 (root docs/81 §C.2, §G): Part H's record of a priced turn and Part N's mark on a
-- conversation. One table, wa_price_hi, written only by Uganda's reply worker and the "Hi" pass (cron/price_hi.php),
-- and one column, wa_conversations.lead_ask_at, the UTC time Part N asked a phone for its name and email.
--
-- Additive and dark: no UPDATE, no DELETE, no backfill. It runs on every install, South Sudan included; an empty table
-- and an empty column change nothing, and South Sudan never writes either. Created as 089 to 092 are:
--   - every file is marked applied whatever happened, so the last statement verifies the file itself, and the
--     verdict is the _schema_checks row, never the log line;
--   - the self-check INSERT contains neither of the two words the runner swallows errors for, in any case;
--   - every trigger body is exactly SELECT RAISE(ABORT, '...'); and no other word in a body ends in the three letters
--     the trigger splitter ends a body at.
-- The column notes below are stripped before the split (MigrationRunner::stripComments), so they change nothing.

CREATE TABLE IF NOT EXISTS wa_price_hi (
    id                 INTEGER PRIMARY KEY AUTOINCREMENT,
    conversation_id    INTEGER NOT NULL,                -- wa_conversations.id of the priced turn
    channel            TEXT    NOT NULL,                -- the line the reply went out on
    phone              TEXT,                            -- international digits; NULL once erased (tools/sales_followup.php)
    inbound_message_id INTEGER NOT NULL,                -- the priced turn's own inbound row
    anchor_message_id  INTEGER NOT NULL,                -- the reply row that gave prices; one row per reply
    anchor_at          TEXT    NOT NULL,                -- UTC, the reply row's time
    due_at             TEXT    NOT NULL,                -- UTC, anchor_at + price_hi_minutes
    claim_token        TEXT,
    claimed_at         TEXT,
    send_started_at    TEXT,
    outcome            TEXT,                            -- NULL pending | claimed | sent | skipped | failed | uncertain
    reason             TEXT,                            -- a fixed code, never message text
    wa_message_id      TEXT,                            -- the "Hi" that was sent, when it was
    created_at         TEXT    NOT NULL DEFAULT (datetime('now')),
    settled_at         TEXT,
    CHECK (conversation_id > 0 AND inbound_message_id > 0 AND anchor_message_id > 0),
    CHECK (length(trim(channel)) >= 1),
    CHECK (phone IS NULL OR (length(phone) BETWEEN 10 AND 15 AND phone GLOB '[1-9]*' AND phone NOT GLOB '*[^0-9]*')),
    CHECK (due_at >= anchor_at),
    CHECK (outcome IS NULL OR outcome IN ('claimed', 'sent', 'skipped', 'failed', 'uncertain')),
    CHECK (reason IS NULL OR (length(reason) BETWEEN 1 AND 40 AND reason NOT GLOB '*[^a-z0-9_:]*'))
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_wph_anchor ON wa_price_hi(anchor_message_id);
CREATE INDEX IF NOT EXISTS idx_wph_due ON wa_price_hi(outcome, due_at);
CREATE INDEX IF NOT EXISTS idx_wph_conv ON wa_price_hi(conversation_id, outcome);

CREATE TRIGGER IF NOT EXISTS wph_phone_erase_only BEFORE UPDATE OF phone ON wa_price_hi WHEN NEW.phone IS NOT NULL
BEGIN SELECT RAISE(ABORT, 'wa_price_hi: a phone may only be erased'); END;

ALTER TABLE wa_conversations ADD COLUMN lead_ask_at TEXT;

-- The self-check, into _schema_checks, the one table 089 to 093 share. The CREATE below is 089's statement byte for
-- byte, so 093 verifies itself even where 089's statement failed. Its CHECK (found = expected) refuses a short count, and
-- that refusal is not swallowed, so migration.log says PARTIAL for 093 and the deploy refuses.
CREATE TABLE IF NOT EXISTS _schema_checks (
  migration  TEXT PRIMARY KEY,
  expected   INTEGER NOT NULL,
  found      INTEGER NOT NULL,
  checked_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (found = expected));
INSERT INTO _schema_checks (migration, expected, found)
SELECT '093_price_hi_lead_ask.sql', 6,
   (SELECT count(*) FROM sqlite_master
     WHERE name IN ('wa_price_hi', 'idx_wph_anchor', 'idx_wph_due', 'idx_wph_conv', 'wph_phone_erase_only'))
 + (SELECT count(*) FROM pragma_table_info('wa_conversations') WHERE name = 'lead_ask_at');
