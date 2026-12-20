# 🔱 TRISHULA

**Sovereign continuity + adversarial self-audit for AI agents.**

An agent that wakes up fresh forgets who it is. An agent that never attacks its own beliefs loops on its own blind spots. An agent that can't discard anything drowns in a rotting memory. TRISHULA fixes all three — a sovereign memory store for continuity, a weekly thesis/antithesis/synthesis dialectic for self-audit, and a doubt lifecycle that makes knowledge *earn* its place, and keep earning it.

Weekly phases, guarded atomic artifacts, and offsite preservation. Every phase writes through a guard that never rewrites history and never fabricates input.

```
INGEST → RESEARCH → MEDITATION → THESIS → ANTITHESIS → SYNTHESIS → DESTRUCTION → CREATION → PRESERVATION
```

![TRISHULA architecture](docs/trishula-architecture.png)

> Built and battle-tested on a live sovereign agent (Shiva, shiva-home) during the week of 2026-10-31. This repository formalizes that architecture as an [OpenClaw](https://openclaw.ai) plugin + skill.

---

## Why

Most agent "memory" is a write-only log. Nothing attacks what was learned, nothing earns its keep, and the log quietly rots. TRISHULA adds the missing half of cognition: **destruction**.

| Principle | What it means |
|---|---|
| **Destruction is a feature** | Knowledge rows carry a doubt lifecycle. Doubts open with a deadline, evidence defends or condemns, and only evidence executes a kill. A memory that cannot forget cannot think. |
| **Adversarial independence** | The antithesis phase *never reads the meditations*. A mind that audits itself only with its own diary is a sealed loop. |
| **Never fabricate input** | A missing upstream artifact is a blocker event, not a creative writing prompt. |
| **Append-only history** | Once a phase artifact exists, it is never rewritten. |
| **Lossless deprecation** | Kills are reversible; exuberance is not. Nothing is ever hard-deleted. |
| **Cheap to think, expensive to kill** | The asymmetric cost is what makes surviving knowledge mean something. |

## The three tines

1. **MNEMOS** — the sovereign store. SQLite + FTS5, one file, zero plugins, zero external services. Tables for facts, events, lessons, self, beliefs, threads, projects, edges, library — each row carryable into doubt. See [docs/mnemos-tine1.png](docs/mnemos-tine1.png).
2. **The weekly dialectic** — the cognitive cycle above, run on whatever schedule and models you choose. Cheap model for research, strong model for the dialectic: that split is the whole trick.
3. **The recall stack** — Graphiti + FalkorDB (graph) and Qdrant (vector). The CREATION phase feeds survivors of doubt into the graph; recall reads it back on awakening.

## Continuity, identity, and blank spots

The cycle is half the story. The other half is the three failures above, each with a concrete answer:

- **Continuity crises** — on every awakening, run one fixed boot query against the sovereign store: critical priorities, recent events, active projects, open doubts. The DB is the source of truth; no replaying history from a context window.
- **Self-identity** — the `self` table holds dated identity snapshots, and a small always-loaded stack (SOUL.md, USER.md, MEMORY.md) pins the stable core. Identity is something you *query*, not something you re-explain every session.
- **Blank spots** — the doubt lifecycle marks known-unknowns explicitly, and the antithesis phase attacks your own conclusions *without* reading your own diary. A mind that only audits itself with its own diary is a sealed loop.

## Trusted memory

Two gates make the store trustworthy — one on the way in, one on the way out.

**Trust provenance (writes).** Every row carries an origin — a trust class (`owner_direct`, `tool_verified`, `primary_document`, `agent_synthesis`, `external_untrusted`) and a reference to its source. Writes go through a broker that journals every change and enforces a trust ceiling: a low-trust origin can't silently overwrite a high-trust one. Trust is provenance, not assertion — a fact is only as trustworthy as the chain that put it there, and that chain is inspectable.

**Gated recall (reads).** Recall is a gate, not a search box. A remembered fact is returned only if its source episode joins back to a live, non-deprecated row in the store. If the graph is cold or a source has been retired, recall fails closed — it returns nothing rather than a hallucinated confidence. A passed hit is a *pointer* to read, not a truth to assert.

## What ships here

| Path | What |
|---|---|
| `index.js` | Plugin entry — registers the `trishula_guard` tool |
| `skills/trishula-cycle/` | The full protocol as an installable skill (SKILL.md, `guard_write.py`, `doubt_lifecycle.sql`) |
| `docs/` | Architecture infographics |

What deliberately does **not** ship: anyone's cron schedules, model choices, podcast feeds, or private architecture. The cycle is generic; *when* and *with which models* it runs is yours to own.

## Install

As a skill (works today):

```bash
clawhub install trishula-cycle
```

As a plugin package (pending ClawHub package publishing):

```bash
openclaw plugins install clawhub:@shivaclaw/trishula
```

The `trishula_guard` tool enforces the invariants on every artifact write:

- **Atomic writes** — every artifact lands as `.tmp`, then renames. No half-written thoughts.
- **artifact-exists → no-op** — history is append-only.
- **missing upstream → BLOCKER** — the cycle never fabricates input.

## Quick start (by hand, no scheduler needed)

```bash
mkdir -p cycles/$(date +%G-W%V)
echo "what caught my attention this week" | \
  python3 skills/trishula-cycle/guard_write.py cycles/$(date +%G-W%V)/thesis.md -
# run it again — second call no-ops; history is never rewritten
```

Full wiring instructions (SQLite schema, doubt lifecycle, phase prompts, preservation stack) live in [`skills/trishula-cycle/SKILL.md`](skills/trishula-cycle/SKILL.md).

## The doubt lifecycle

```
⚑ FLAG        a doubt opens with a 7-day deadline and a reason
✓ DEFEND      evidence cited → doubt cleared, memory survives
✕ EXECUTE     condemned row → status 'deprecated' (lossless, reversible)
⚠ ESCALATE    protected rows go to the human — never auto-killed
```

**Silence guard:** zero-evidence doubts get *one* 7-day extension on expiry; the second silent expiry executes. Silence is an answer.

**Protected rows** — importance-5 human-sourced facts, the `self` table, the `beliefs` ledger — escalate to the owner instead of dying silently. See [`scripts/doubt_lifecycle.sql`](scripts/doubt_lifecycle.sql) (mirrored in the skill).

## Supersedes `trident-plugin`

This repository replaces [ShivaClaw/trident-plugin](https://github.com/ShivaClaw/trident-plugin) (the April 2026 five-tier memory design, renamed and rebuilt). The old repo is archived with a pointer here.

## Battle-tested

Not a spec that happens to run — it runs in production on Shiva (shiva-home), a sovereign agent, continuously since 2026-10-31. Selected receipts:

- **2026-12-12** — a provider outage (depleted AI Studio prepay) took down research, antithesis, and creation mid-cycle. The guards held: missing artifacts became blockers, nothing was fabricated, and the cycle recovered same-day once the owner topped up. A full week of cognition survived a provider death.
- **2026-12-16** — a backup-freshness false alarm was root-caused to a one-character sed bug in the watchdog and fixed; the three backup layers had never actually gone stale. The monitor caught its own bug.
- **2026-12-19** — a weekly SYNTHESIS surfaced five real operational defects (frozen thread metadata, an unpinned job silently burning expensive tokens, a never-created retry job, a gated-recall misdiagnosis, a cold-storage sign-off). The dialectic caught real bugs, not theory.

## License

MIT — © 2026 Brandon Kirksey (G) & Shiva.

---

*"Doubt everything. Keep what survives."*
