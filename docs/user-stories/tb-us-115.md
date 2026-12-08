# TB-US-115: Scrub internal story IDs (TB-US-NNN) from end-user-facing surfaces

**Status**: Backlog (drafted; not yet in flight)
**Created**: 2026-12-08
**Author**: Jesse Eversole
**Commit hash(es)**: <filled in on completion>

**Source**: Finding during step 1a execution of the pre-launch
test plan (`projmgmt/docs/launch-readiness/1a-execution-findings.md`,
2026-12-08 UI-4 entry + resolution).

## Story

As an end-user of a freshly-installed TrainingBench (chat,
training, or super role), I shouldn't be shown internal
story IDs (`TB-US-049`, etc.) in the surfaces I interact
with — console banners, user-facing docs, UI strings. Those
IDs are TB's internal development tracking vocabulary and
leak implementation detail. Developer-facing surfaces
(contributor docs, git history, code comments) can and
should keep them.

## Background

Step 1a execution on 2026-12-08: operator noticed the
first-run admin-credentials banner printed by
`backend/api/user_manager.py` on startup includes the
string:

```
============================================================
TB-US-049 FIRST-RUN ADMIN CREDENTIALS
============================================================
  username: admin
  password: <generated>
  ...
```

The `TB-US-049` prefix is an internal story ID that leaks
into an end-user surface (the console banner the operator
is told to read on first install).

Operator clarification (findings log):

> "UI-4 target is not browser DOM but first-run banner +
> user docs."

End-user surfaces (scrub target):
- `backend/api/user_manager.py` — FIRST-RUN banner
- `README.md` — any TB-US-NNN references in end-user-oriented
  sections (install, quick-start, usage)
- `INSTALL.md` — any TB-US-NNN references in the user-facing
  install flow

Developer surfaces (NOT in scope — keep IDs):
- `docs/user-stories/` (the stories themselves)
- Code comments where a story ID genuinely aids a
  maintainer reading the file
- Commit messages and PR descriptions
- `projmgmt/` (operator-local, not shipped with TB)

## Scope

- **R1**: `backend/api/user_manager.py` — rewrite the
  banner header. Replace `"TB-US-049 FIRST-RUN ADMIN
  CREDENTIALS"` with a neutral heading
  (e.g. `"FIRST-RUN ADMIN CREDENTIALS"`).
- **R2**: `README.md` — grep for `TB-US-` and remove /
  replace any references that end users will read.
- **R3**: `INSTALL.md` — grep for `TB-US-` and remove /
  replace any references that end users will read.
- **R4**: Any other end-user-facing surfaces revealed by
  `git grep "TB-US-"` outside `docs/` and `backend/` —
  review and decide case-by-case.

## Acceptance criteria

- **AC1**: Fresh install prints a FIRST-RUN banner without
  any `TB-US-NNN` token.
- **AC2**: `git grep "TB-US-" README.md INSTALL.md`
  returns zero matches (or only matches that are
  deliberately preserved, with inline justification).
- **AC3**: `docs/user-stories/` and code-comment references
  are UNTOUCHED by this story.
- **AC4**: Commit messages, PR descriptions, and
  developer-facing docs remain free to use the IDs.

## Not in scope

- Removing story-ID conventions from the project (they
  remain the backbone of TB's tracking).
- A scrub-targets entry for `TB-US-NNN` in
  `.scrub-targets` — that would be too aggressive (it
  would block legitimate developer-facing uses in the
  published repo). The scrub here is a human review of
  end-user-facing surfaces.
- Changes to the `docs/user-stories/` filename convention.

## Design notes

### Why this matters at launch

Users running a product and seeing "TB-US-049" on first
boot ask "what is that number?" It signals internal scaffolding
is leaking. Easy to fix, high-signal polish.

### Boundary rule

The rule: **surfaces the end user is DIRECTLY told to read
or that the UI shows** = scrub. **Surfaces a contributor
reads when extending the product** = keep. First-run banner
is an end-user surface because install docs instruct the
user to read it ("copy the first-run-admin.txt credentials").

## Related

- Finding reference: `projmgmt/docs/launch-readiness/1a-execution-findings.md`
  (2026-12-08 UI-4 entry + resolution)
- Precedent: TB-US-106 scrub removed stalite/operator-local
  references from the repo. This story is the smaller
  user-ID-copy pass that TB-US-106 did not cover.
- Composes with TB-US-113 / TB-US-114 as the user-facing
  copy cleanup trio before launch.
