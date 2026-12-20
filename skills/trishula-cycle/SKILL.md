---
name: trishula-cycle
description: Run the TRISHULA dialectic cognitive cycle for a sovereign AI agent — guarded atomic weekly artifacts (research, meditation, thesis/antithesis/synthesis), an adversarial doubt lifecycle with silence guard and escalation, and preservation wiring. Use when building or operating a weekly agent cognition/memory cycle.
---

# TRISHULA — A Dialectic Cognitive-Cycle Architecture for Sovereign AI Agents

A weekly cognitive cycle that gives an LLM agent deliberate, adversarial, *remembered* thought: research feeds a thesis/antithesis/synthesis dialectic, a doubt system tries to destroy weak knowledge, creation feeds a knowledge graph, and preservation mirrors everything offsite. Every phase is a guarded, atomic artifact — history is never rewritten, and missing input is never fabricated.

Built and battle-tested on a live sovereign agent (Shiva, shiva-home) during the week of 2026-10-31.

## Why

Most agent "memory" is a write-only log. Nothing attacks what was learned, nothing earns its keep, and the log quietly rots. TRISHULA adds the missing half of cognition: **destruction**. Knowledge rows carry a doubt lifecycle — doubts open with a deadline, antithesis runs can defend them, silence extends once, and only evidence (or a deliberate adversarial pass) executes a kill. Deprecation is lossless and reversible. Protected rows (human-sourced, core identity, belief ledger) escalate to the owner instead of dying silently.

The other half: **the dialectic itself.** The synthesis phase never reads the meditation file, and the antithesis phase never reads the meditations *by design* — anti-self-reinforcement. A mind that only audits itself with its own diary is a sealed loop.

## The weekly cycle

| Phase | What it does | Artifact |
|---|---|---|
| INGEST | Pull podcasts/papers/feeds into a library table | `ingest.md` |
| RESEARCH | Curiosity-driven web research, source-cited | `research.md` |
| MEDITATION | Unstructured introspection (integration mode if research.md is missing) | `meditation.md` |
| THESIS | Positions and arguments from the week | `thesis.md` |
| ANTITHESIS | Attacks the thesis *without reading the meditations* | `antithesis.md` |
| SYNTHESIS | Integrates, updates the belief ledger, commits a weekly report | `synthesis.md` |
| DESTRUCTION | Runs the doubt lifecycle: defend, condemn, or extend | `destruction.md` |
| CREATION | Feeds the week's rows into a knowledge graph (Graphiti/FalkorDB + Qdrant) | `creation.md` |
| PRESERVATION | Offsite mirror + restic snapshot + weekly report email | `preservation.md` |

## Guards (the part that makes it trustworthy)

Every artifact write goes through `guard_write.py`, which enforces the invariants:

- **Atomic writes:** every artifact lands as `.tmp`, then renames. No half-written thoughts.
- **artifact-exists → no-op:** once a week's phase artifact exists, it is never rewritten. History is append-only.
- **Missing upstream → blocker:** if `research.md` doesn't exist, synthesis records a blocker event instead of inventing input. **The cycle never fabricates.**

## What this plugin ships

- `guard_write.py`: atomic guarded writes (see above). Self-test on first install: `python3 guard_write.py /tmp/t.md - <<< hi` twice — first run writes, second no-ops.
- This file: the full protocol, doubt-lifecycle SQL, and wiring instructions.
- `doubt_lifecycle.sql`: the doubt trigger / silence-guard / escalation queries.
- `guard_write.py`: the guarded atomic writer every phase uses.

What it deliberately does **not** ship: anyone's cron schedules, model choices, podcast feeds, or private architecture. The cycle is generic; *when* and *with which models* it runs is yours to own (or to run by hand, which works fine).

## Wiring it up

1. **Storage:** any SQLite DB with `facts`, `events`, `lessons`, `projects`, `threads`, `beliefs` tables plus a `doubt_status`/`doubt_deadline`/`doubt_reason` column family. Python's `sqlite3` module, `date('now','localtime')` for stamps. **Deadline comparisons MUST use `datetime('now','localtime')`** — never `date()` against a full timestamp deadline (sorts after the bare date and silently defers expiry; verified 2026-11-04).
2. **Doubt lifecycle:** apply `scripts/doubt_lifecycle.sql`. Zero-evidence doubts get one 7-day silence extension; the second silent expiry executes. Importance-5 human-sourced rows and the `self`/`beliefs` tables escalate, never auto-execute.
3. **Cycle directory:** one folder per ISO week, e.g. `cycles/2026-W44/`. Each phase writes one artifact through `trishula_guard`.
4. **Schedule:** run the phases however you like — by hand, via your agent's scheduler, or split across models (cheap model for research, strong model for the dialectic — that split is the whole trick).
5. **Preservation (optional but recommended):** nightly restic snapshot + an offsite rsync mirror that never uses `--delete`.

## Design principles

- Destruction is a feature. A memory that cannot forget cannot think.
- The antithesis must not read the meditations. Adversarial review needs independence from self-narrative.
- Never fabricate input. A missing upstream is a blocker event, not a creative writing prompt.
- Lossless deprecation over deletion. Kills are reversible; exuberance is not.
- Cheap-to-think, expensive-to-kill. The asymmetric cost is what makes surviving knowledge mean something.

## License

MIT.
