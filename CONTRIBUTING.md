# Contributing to TrainingBench

TrainingBench is **story-driven**: every change — from a one-line
tweak to a multi-week spike — starts as a story in `docs/project-management/user-stories/`
and gets tracked in [BACKLOG.md](BACKLOG.md). Those story files ARE
the project's development history; `git log` complements but doesn't
replace them.

## Project state

- **v0.1** is in active development as of 2026-10.
- The maintainer is Eversole Learning, LLC.
- The platform ships under [Apache 2.0](LICENSE).

## Understand the system first

Before your first contribution, read
[`docs/design/system-architecture.md`](docs/design/system-architecture.md)
— a short orientation doc covering TB's components (web UI,
backend server, training subprocesses, databases, auth model)
and how they fit together. Everything else assumes you know
this shape.

## How work actually happens here

Full methodology lives in
**[`docs/project-management/methodology.md`](docs/project-management/methodology.md)** —
story structure, status lifecycle, amendment pattern, and the
umbrella / phase-split / coordinator shapes. Short version:

1. A need surfaces (operator ask, bug, design spike, polish idea).
2. A user story file is created at `docs/project-management/user-stories/tb-us-NNN.md`.
   Status starts as **Backlog**.
3. When execution starts, status flips to **In Progress**.
4. When shipped, status flips to **Completed**. The story file stays —
   it becomes permanent documentation; corrections land as
   *Amendment* sections rather than status rollbacks.
5. Umbrella stories collect small related tweaks; coordinator
   stories organize multi-sub-story arcs. No "epics" artifact.

Read `docs/project-management/methodology.md` before filing your first story.

### Operational workflow docs

Two go-to docs capture the patterns for shipping work:

- **[Maintenance Fix Workflow](docs/training/maintenance-fix-workflow.md)**
  — how to ship a bug fix (9 phases: observe → draft → fire →
  fix → commit → push → downstream verify → close → review-doc
  update). Worked examples: TB-US-071, TB-US-074.
- **[Upgrade Publishing Workflow](docs/training/upgrade-publishing-workflow.md)**
  — how to cut a feature release (private rehearsal pattern,
  tagging conventions, public cut sequence). Worked example:
  TB-US-068.

Read these before shipping a fix or cutting a release.

## For external contributors

**TrainingBench is not accepting external PRs at v0.1.** The platform
is being built out by its original maintainer; the architecture is
still shifting rapidly between stories, and merging drive-by
contributions would be disruptive.

If you want to engage:

- **Report issues** in the GitHub issue tracker (once v0.1 ships
  publicly). Flag which story is affected if you can.
- **Suggest stories** by filing an issue titled `[story proposal]
  ...`. Maintainer evaluates against the current arc and either drafts
  a story or defers.
- **Fork and build on it.** The Apache 2.0 license allows forking.
  Please attribute Eversole Learning in any downstream project.

Post-v0.1, this policy will be reviewed. If you want to track that
decision, follow the launch coordinator story at
[`docs/project-management/user-stories/tb-us-015.md`](docs/project-management/user-stories/tb-us-015.md).

## For the maintainer (process notes)

- Memory files captured in `~/.claude/projects/.../memory/` encode
  durable preferences about story structure, UI patterns, and the
  "experiments are design-gated" rule. These persist across Claude
  Code sessions.
- `backend/db/.secrets` and `logs/first-run-admin.txt` are deliberately
  gitignored. Never commit them.
- Backups: a periodic snapshot via `tar --exclude='.cache' --exclude='*/venv'`
  of your TrainingBench install home + a sidecar of
  `/etc/{default,systemd,cloudflared,ssh}` is the current
  cold-restore story.
