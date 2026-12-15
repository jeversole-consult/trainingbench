# TrainingBench Backlog

Stories tracked for upcoming and recently-shipped work. Each
story file lives at `docs/project-management/user-stories/tb-us-NNN.md`; each
sprint file lives at `docs/sprints/tb-sprint-NNN.md`. This
file is a current-state index: what's in flight, what's
queued, and what has shipped.

For the story format, see `docs/project-management/user-stories/template.md`.
For a worked story example, see `docs/project-management/user-stories/example.md`.
For the sprint format, see `docs/sprints/template.md`.

## Active sprint

**Current**: none — the public-launch arc is tracked via the
[TB-US-015 coordinator](docs/project-management/user-stories/tb-us-015.md)
rather than a formal sprint. Sprints may be re-introduced
post-v0.1.

## In Progress

The public-launch arc. See
[TB-US-015](docs/project-management/user-stories/tb-us-015.md) for phase-gate
structure and dependencies.

| ID | Title |
|---|---|
| [TB-US-015](docs/project-management/user-stories/tb-us-015.md) | Public launch — coordinator story |
| [TB-US-045](docs/project-management/user-stories/tb-us-045.md) | Reactive UI tweaks — rolling umbrella |

## Queued

Stories drafted but not yet in flight. Promoted to **In Progress**
when work begins.

| ID | Title |
|---|---|
| [TB-US-004](docs/project-management/user-stories/tb-us-004.md) | Training quickstart in README |
| [TB-US-005](docs/project-management/user-stories/tb-us-005.md) | Cut v0.1 release |
| [TB-US-089](docs/project-management/user-stories/tb-us-089.md) | Math-example retrospective |

## Shipped

Recently completed stories. Older shipped work is preserved in
the story files under `docs/project-management/user-stories/` with
`**Status**: Completed`.

| ID | Title | Completed |
|---|---|---|
| [TB-US-105](docs/project-management/user-stories/tb-us-105.md) | Stop shipping GSM8K-derived JSONL; operator regenerates locally | 2026-11-26 |
| [TB-US-104](docs/project-management/user-stories/tb-us-104.md) | First-run seeder creates `tbench` chat user | 2026-11-24 |
| [TB-US-092](docs/project-management/user-stories/tb-us-092.md) | Harness fairness + published-benchmark re-baseline | 2026-11-06 |
| [TB-US-091](docs/project-management/user-stories/tb-us-091.md) | Accuracy backfill from first harness experiment | 2026-11-06 |
| [TB-US-087](docs/project-management/user-stories/tb-us-087.md) | Version lifecycle UI (6 component types) | 2026-11-05 |
| [TB-US-088](docs/project-management/user-stories/tb-us-088.md) | Spreadsheet calculator surface | 2026-11-05 |
| [TB-US-070](docs/project-management/user-stories/tb-us-070.md) | Experiments UI (full) | 2026-11-05 |
| [TB-US-068](docs/project-management/user-stories/tb-us-068.md) | Math-example demo arc | 2026-11-06 |
| [TB-US-063](docs/project-management/user-stories/tb-us-063.md) | Adapter promotion UI | 2026-10-30 |
| [TB-US-062](docs/project-management/user-stories/tb-us-062.md) | Admin tier drawer-footer group | 2026-10-28 |
| [TB-US-057](docs/project-management/user-stories/tb-us-057.md) | First-run seeder for math-example agent | 2026-10-22 |
| [TB-US-050](docs/project-management/user-stories/tb-us-050.md) | SECRET_KEY + PASSWORD_SALT auto-generation | 2026-10-21 |
| [TB-US-049](docs/project-management/user-stories/tb-us-049.md) | First-run admin credentials flow | 2026-10-21 |
| [TB-US-044](docs/project-management/user-stories/tb-us-044.md) | Spike — Agent architecture + versioned-component management | 2026-10-20 |
| [TB-US-043](docs/project-management/user-stories/tb-us-043.md) | Spike — Sweet Spot architecture | 2026-10-20 |
| [TB-US-042](docs/project-management/user-stories/tb-us-042.md) | Redesign TB UI — white-theme refresh (Phase 2 of 2) | 2026-10-15 |
| [TB-US-041](docs/project-management/user-stories/tb-us-041.md) | User management v2 — frontend (modal extensions) | 2026-10-15 |
| [TB-US-018](docs/project-management/user-stories/tb-us-018.md) | Redesign TB UI — collapsible left-nav (Phase 1 of 2) | 2026-10-15 |
| [TB-US-017](docs/project-management/user-stories/tb-us-017.md) | User management v2 — backend (API + audit log) | 2026-10-15 |
| [TB-US-010](docs/project-management/user-stories/tb-us-010.md) | Add in-app user management UI for super users | 2026-07-21 |
| [TB-US-009](docs/project-management/user-stories/tb-us-009.md) | License TrainingBench under Apache-2.0 | 2026-07-09 |
| [TB-US-008](docs/project-management/user-stories/tb-us-008.md) | Move Database Statistics to per-database controls | 2026-07-21 |
| [TB-US-007](docs/project-management/user-stories/tb-us-007.md) | Prune unused dependencies from requirements.txt | 2026-10-14 |

Legend for the Status field inside each story file:

- **In Progress** — actively being worked on
- **Completed** — shipped, verified, closed
- **Queued** / **Proposed** — drafted, waiting to start
- **Deferred** — scoped but not scheduled (conditional on future context)
- **Retired** — no longer applicable

Lifecycle transitions and the reasoning for each are recorded
inside the individual story files, which are the system of record
for the per-story history.
