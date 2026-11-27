-- 092_wa_no_ai.sql — 5.18.107 (root docs/76 §X.1): the numbers the assistant never answers. One table, written only
-- by Uganda's staff screens (Engage → WhatsApp → AI setup, and the Inbox toggle) and read by Uganda's automatic senders.
--
-- Additive and dark: no UPDATE, no DELETE, no backfill. It runs on every install, South Sudan included; an empty list
-- changes nothing. A row is never deleted, only lifted, so the history stays. Created as 089, 090 and 091 are:
--   - every file is marked applied whatever happened, so the last statement verifies the file itself, and the
--     verdict is the _schema_checks row, never the log line;
--   - the self-check INSERT contains neither of the two words the runner swallows errors for, in any case;
--   - every trigger body is exactly SELECT RAISE(ABORT, '...'); and no other word in a body ends in the three letters
--     the trigger splitter ends a body at.
-- The column notes below are stripped before the split (MigrationRunner::stripComments), so they change nothing.

CREATE TABLE IF NOT EXISTS wa_no_ai (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    phone      TEXT    NOT NULL,                    -- international digits, no '+', by NoAiList::convert (the trunk 0 dropped)
    reason     TEXT,                                -- optional, at most 200 characters, for staff only
    added_by   TEXT    NOT NULL,                    -- the staff user's name, as the screens record it
    added_at   TEXT    NOT NULL DEFAULT (datetime('now')),
    active     INTEGER NOT NULL DEFAULT 1,
    lifted_by  TEXT,
    lifted_at  TEXT,
    CHECK (active IN (0, 1)),
    CHECK (length(phone) BETWEEN 10 AND 15 AND phone GLOB '[1-9]*' AND phone NOT GLOB '*[^0-9]*'),
    CHECK (reason IS NULL OR length(reason) <= 200),
    CHECK (length(trim(added_by)) >= 1),
    CHECK ((active = 1 AND lifted_at IS NULL AND lifted_by IS NULL)
        OR (active = 0 AND lifted_at IS NOT NULL AND length(trim(lifted_by)) >= 1))
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_wna_active ON wa_no_ai(phone) WHERE active = 1;

CREATE TRIGGER IF NOT EXISTS wna_never_deleted BEFORE DELETE ON wa_no_ai
BEGIN SELECT RAISE(ABORT, 'wa_no_ai: a row is lifted, never deleted'); END;
CREATE TRIGGER IF NOT EXISTS wna_identity_fixed BEFORE UPDATE OF id, phone, reason, added_by, added_at ON wa_no_ai
BEGIN SELECT RAISE(ABORT, 'wa_no_ai: what was added is fixed'); END;
CREATE TRIGGER IF NOT EXISTS wna_lift_once BEFORE UPDATE OF active, lifted_by, lifted_at ON wa_no_ai
WHEN OLD.active = 0 OR NEW.active <> 0
BEGIN SELECT RAISE(ABORT, 'wa_no_ai: a row is lifted once, and a lifted row stays lifted'); END;

-- The self-check, into _schema_checks, the one table 089, 090, 091 and 092 share. The CREATE below is 089's statement
-- byte for byte, so 092 verifies itself even where 089's statement failed. Its CHECK (found = expected) refuses a short
-- count, and that refusal is not swallowed, so migration.log says PARTIAL for 092 and the deploy refuses.
CREATE TABLE IF NOT EXISTS _schema_checks (
  migration  TEXT PRIMARY KEY,
  expected   INTEGER NOT NULL,
  found      INTEGER NOT NULL,
  checked_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (found = expected));
INSERT INTO _schema_checks (migration, expected, found)
SELECT '092_wa_no_ai.sql', 5, count(*) FROM sqlite_master
 WHERE name IN ('wa_no_ai', 'idx_wna_active', 'wna_never_deleted', 'wna_identity_fixed', 'wna_lift_once');
