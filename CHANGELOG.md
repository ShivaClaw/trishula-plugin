# Changelog

## 1.0.0 — 2026-10-31

Initial release.

- `trishula_guard` tool / `guard_write.py`: atomic guarded artifact writes
  (write → no-op on existing artifact → BLOCKER on missing upstream).
- `trishula-cycle` skill: full nine-phase weekly cognitive-cycle protocol.
- `doubt_lifecycle.sql`: adversarial doubt lifecycle — flag / defend / condemn /
  execute, silence guard (one 7-day extension on zero evidence), protected-row
  escalation, lossless deprecation.
- No schedules, no model picks, no feeds shipped. Bring your own.
