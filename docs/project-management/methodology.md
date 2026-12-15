# Project Management Methodology

TrainingBench is developed story-driven: every change —
feature, bug fix, documentation edit, scope correction —
is attached to a *story* file that captures why it
happened, what it did, and how to tell whether it worked.

This doc is for readers who keep seeing references like
`TB-US-109` in commit messages or "see TB-US-XYZ" in
other docs and want to know what that means and how the
system works.

---

## Why story-driven

Code answers *what* changed. `git log` answers *when* and
*who*. Neither answers *why*. In a product where design
decisions, scope negotiations, and corrections accumulate
over months, the *why* is the hardest thing to
reconstruct — and the most valuable thing to preserve.

TrainingBench answers *why* by filing a story alongside
every change. The story is permanent; it's the historical
record of the decision, not a project-management
artifact that gets closed and forgotten.

> **README puts it as**: "TrainingBench's development is
> story-driven — see `docs/project-management/user-stories/` for the stories
> that shaped the current state."

This methodology doc is the companion to that one-liner.

---

## Story mechanics

### Where stories live

```
docs/project-management/user-stories/tb-us-NNN.md
```

Each story is a markdown file. Numbering is sequential
across the project — `tb-us-001.md`, `tb-us-002.md`, …
Numbers are never reused.

### Standard structure

Every story file follows the same shape so a reader can
skim consistently. From top to bottom:

```markdown
# TB-US-NNN: Short imperative title

**Status**: Backlog | In Progress | Completed | Retired
**Created**: YYYY-MM-DD
**Completed**: YYYY-MM-DD (when applicable)
**Author**: <name>
**Commit hash(es)**: <filled on completion>

**Source**: Where this story came from — operator
decision, bug report, dependency change, upstream issue.
Often includes a verbatim quote.

## Story
One paragraph: as <role>, I want <capability> so <value>.

## Background
Context the reader needs. What's true today, what's
broken or incomplete, what changed upstream.

## Scope
- **R1**: First concrete requirement.
- **R2**: Second …
Numbered so later discussion can reference them.

## Acceptance criteria
- **AC1**: First verifiable outcome.
- **AC2**: Second …
How you'd prove the story is done.

## Not in scope
What this story deliberately doesn't do. Keeps scope
honest; reduces scope-creep debates.

## Design notes
Any decisions that need to be remembered. Why one
approach was picked over alternatives.

## Related
Links to other stories, commits, external issues.
```

Not every story uses every section. Short fixes may skip
*Design notes*. Documentation stories may skip *Scope*
numbering. The headers above are the template, not a
contract.

### Numbering

`TB-US-` is the prefix. Numbers increment by one per
filed story. If a story is retired or abandoned, the
number stays — the file transitions status rather than
being deleted (see *Status lifecycle* below).

---

## Status lifecycle

Every story is in exactly one of four states:

| Status | Meaning |
|---|---|
| **Backlog** | Filed but not yet being worked on. |
| **In Progress** | Active work. Expected to complete. |
| **Completed** | Work done; acceptance criteria met; commit hashes recorded. |
| **Retired** | Filed but superseded, obsolete, or decided against. Content preserved. |

Transitions typically go left to right: Backlog → In
Progress → Completed. Retired is a terminal state
reached from any of the others when the story is no
longer applicable.

**The vocabulary is strict.** Older stories may use
legacy labels like "Proposed," "Deferred," or
"Withdrawn"; those are grandfathered aliases for
Backlog (Proposed, Deferred) and Retired (Withdrawn).
New stories use the four canonical values.

### Amendments: walking back without rewriting history

A Completed story sometimes needs correcting — the
initial fix was wrong, scope expanded on second look,
or operator feedback revealed a miss. The pattern:

- **Status stays Completed.** Don't flip back to
  In Progress.
- **Add an `## Amendment (YYYY-MM-DD)` section** right
  after the frontmatter, before the original Resolution.
  Explain what was wrong, what was changed, and why.
- **The original Resolution stays.** Both the initial
  attempt and its correction remain visible, so future
  readers see the full decision thread.

Example from this repo: TB-US-111's initial logout fix
had a bug (misread a backend status code). The
correction is captured as an Amendment on the same
story file, not a new story.

### Why stories are permanent

- `git log` tells you code history; it doesn't tell you
  rejected alternatives or walked-back decisions.
- A retired story is more valuable than a deleted one —
  "we tried X and it didn't work" is a real finding.
- Filename-stable references (`TB-US-056`) in code
  comments or other stories stay valid.

Lifecycle = status transitions. Not deletions.

---

## Story shapes beyond the simple case

Most stories are self-contained: one scope, one
resolution, one closing commit. Three shapes handle the
cases where that's not enough.

### Umbrella stories

A story kept **In Progress** as a catch-all for a
cluster of related tweaks. Useful when a theme (e.g.,
"nav-drawer polish") would otherwise spawn eight tiny
stories whose individual scope is too small to justify
a file.

Rule of thumb: if the next tweak feels like a natural
continuation of a story that's already in flight,
extend the umbrella's scope rather than filing a new
one. Close the umbrella when the theme is addressed.

### Phase-split stories

When an initiative has distinct phases with their own
deliverables and a go/no-go decision between them,
split into one story per phase. Each phase's story has
its own scope and acceptance criteria; subsequent
phases reference the prior as *Related*.

Example pattern: a research arc with "Phase A: build
measurement infrastructure" → "Phase B: run the
experiments" → "Phase C: interpret and act." Each
phase ships independently; the gate between phases
is a real decision point.

Umbrella vs phase-split: use umbrella when the
subparts are small and unordered; use phase-split
when each subpart is a substantial, ordered deliverable.

### Coordinator stories

For arcs that span multiple deliverables that each
warrant their own story, the parent is a **coordinator
story**. It names the arc, lists the sub-stories, and
tracks which are done. The coordinator itself may be
Completed when every sub-story is Completed.

Important: coordinators are regular stories; they are
**not** a new artifact type. This repo deliberately
has no "epics" level. If an arc is big enough to need
a coordinator, it's also small enough for the
coordinator to be a story file like any other.

---

## Relationship to code

### Commit messages

Reference the story in the subject line:

```
TB-US-NNN: short imperative subject

Body explaining the why (the story has the fuller
context). Code details go here.

Co-Authored-By: ...
```

Amendment commits add `(amendment)` to the subject:
`TB-US-NNN (amendment): what changed and why`.

The story file's **Commit hash(es)** frontmatter field
records the SHA(s). On close, update the field; on
amendment, append. This makes `grep "<sha>"
docs/project-management/user-stories/` work for tracing a commit back to
its story.

### Version bumps

Pre-launch, every committed change to runtime code
bumps the patch version in `backend/version.py`. Doc-
only commits don't bump. The convention is documented
inline in `version.py` and was established by TB-US-122.

### Code comments

`TB-US-NNN` references in code comments are useful when
a maintainer reading the file benefits from knowing the
decision context. Overuse clutters the code; underuse
makes maintenance harder. Reserve them for non-obvious
choices (why a particular workaround, why a specific
constant, why a function is shaped a certain way).

---

## Related conventions

### Pre-publish scrub cycle

Before publishing the repo to a new public remote, run:

```
./scripts/publish-redacted.sh --dry-run
```

The script checks tracked files against regex patterns
in `.scrub-targets` (operator identifiers, prior-
engagement names, private paths). The dry-run must pass
clean before a real publish. New stories that happen to
quote operator-specific context get caught by this
pre-flight, which is the point.

See TB-US-108 (publish tooling) and TB-US-124 (scrub
coverage) for the cycle in action.

### Operator-local `projmgmt/`

The operator maintains a separate repo (`projmgmt/`)
for PM artifacts that don't belong in the public TB
repo: test-phase operator notes, cross-project
dashboards, launch-readiness execution logs.

Public TB stories can reference operator-local docs
when useful (`projmgmt/docs/launch-readiness/…`), but
the operator-local files are not part of what ships
with TB. Readers outside the operator's environment
can safely ignore those references.

---

## Why this way: honest tradeoffs

### Why no epics / sprints / iterations

Single-maintainer development with an AI pair; the
overhead of higher-level planning artifacts outweighs
their value at this scale. The story is the atomic
unit and the planning unit at the same time.

### Why permanent stories, not a ticket tracker

Tickets get closed and forgotten. Stories stay in the
repo, indexed by filename, grep-able, referenceable
from code and other docs. The versioned filesystem is
simpler and more durable than any external tracker at
this project's scale.

### Why strict status vocabulary

Four values, 1:1 mapping, no fuzzy intermediate states.
Reduces the "is this one really In Progress or
Backlog?" overhead. If a story's status is ambiguous,
the story needs decomposition, not a new status.

### Why amendments instead of superseding stories

Walking back a Completed story with an Amendment keeps
the narrative in one place. If a reader follows a
reference from a code comment or commit message, they
land on the story and see both the initial attempt
and the correction, in order. Filing a replacement
story would scatter the context across two files.

### Why no formal RFC template

Stories carry that weight. The *Design notes* section
is where RFC-shaped rationale goes. If a decision is
big enough to warrant extensive discussion, that
discussion lives in the story's Design notes rather
than in a separate RFC doc that could drift.

---

## Finding your way around

- **See every story by status**: `ls
  docs/project-management/user-stories/` and open any file to read its
  frontmatter.
- **Follow a commit back to its story**: `git log
  --oneline | grep TB-US-` finds the story reference,
  then open `docs/project-management/user-stories/tb-us-NNN.md`.
- **Find a story by topic**: `grep -r <keyword>
  docs/project-management/user-stories/`. The Story and Background
  sections usually name the topic clearly.
- **Trace amendments**: `grep "Amendment" docs/project-management/user-stories/`
  surfaces stories that were walked back.

That's the system. Stories are the medium; this doc
describes the grammar.
