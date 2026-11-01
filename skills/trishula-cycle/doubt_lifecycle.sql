-- TRISHULA doubt lifecycle — apply to an existing SQLite memory DB.
-- Prereq: tables facts/events/lessons/projects/threads/beliefs with columns
--   doubt_status TEXT DEFAULT 'none'   -- 'none' | 'open' | (cleared back to 'none')
--   doubt_deadline TEXT                -- YYYY-MM-DD
--   doubt_reason TEXT
--   doubt_evidence TEXT
--   prune_log TEXT                     -- append-only audit trail
--   status TEXT DEFAULT 'active'       -- 'active' | 'deprecated'

-- 1. Open a doubt on a row
-- UPDATE <table> SET doubt_status='open',
--   doubt_deadline=date('now','localtime','+7 days'),
--   doubt_reason=? WHERE id=?;

-- 2. Silence guard: zero-evidence doubts get ONE 7-day extension.
--    The second silent expiry executes. Evidence-backed expiry executes immediately.
-- UPDATE <table> SET doubt_deadline=date('now','localtime','+7 days'),
--   doubt_evidence=coalesce(doubt_evidence,'') || 'silence-guard: extended once; next silent expiry executes'
-- WHERE doubt_status='open' AND doubt_deadline <= date('now','localtime')
--   AND coalesce(doubt_evidence,'')='' AND <id> NOT IN (protected set);

-- 3. Execute a kill (irreversible only in spirit — deprecation is lossless):
-- UPDATE <table> SET status='deprecated',
--   doubt_status='executed',
--   prune_log=coalesce(prune_log,'') || 'executed <date>: ' || coalesce(doubt_reason,'no reason')
-- WHERE doubt_status='open' AND doubt_deadline <= date('now','localtime')
--   AND coalesce(doubt_evidence,'') != '';

-- 4. Protected rows escalate instead of executing. Never auto-execute:
--    - importance = 5 AND source = a human principal
--    - the self table (identity)
--    - the beliefs table (the belief ledger)
-- For protected rows, insert an escalation event for the owner instead of the UPDATE above.

-- 5. Defense clears a doubt:
-- UPDATE <table> SET doubt_status='none', doubt_deadline=NULL,
--   doubt_evidence=coalesce(doubt_evidence,'') || 'defended: <citation>'
-- WHERE id=?;

-- Reference: the execution audit lives in prune_log; every flag/defend/condemn/clear/execute
-- action appends one line. Nothing is ever hard-deleted.
