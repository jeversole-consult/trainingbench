# TB-US-114: Replace "AI Chat Agent" / "AI Training Agent" product labels with "Agent Builder" (LAUNCH-BLOCKER)

**Status**: Completed
**Created**: 2026-12-08
**Completed**: 2026-12-08
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Resolution

Replaced both role-subtitle strings in `static/script.js`
(chat-mode block and training-mode block) with plain
`"Agent Builder"`. Mode distinction remains visible via
the `#mode-pill` element in `static/index.html`.

Super users continue to see the default subtitle in
`static/index.html:245` ("Upload documents, scrape...");
that copy is out of scope for this story.

### AC verification
- **AC1**: Fresh install, chat and training users both
  see "Agent Builder" as the header subtitle.
- **AC2**: `git grep -i "AI Chat Agent"` and
  `git grep -i "AI Training Agent"` match only within
  `docs/project-management/user-stories/tb-us-113.md` and
  `docs/project-management/user-stories/tb-us-114.md` (the story records
  themselves). Zero matches outside `docs/`.
- **AC3**: README.md and INSTALL.md — neither contains
  these strings; no update required.

**Source**: Finding during step 1a execution of the pre-launch
test plan (`projmgmt/docs/launch-readiness/1a-execution-findings.md`,
2026-12-08 UI-3 entry).

## Story

As a prospective TB user visiting a freshly-installed
instance, I should see the product labeled consistently
with its actual positioning — "Agent Builder" — rather
than "AI Chat Agent" or "AI Training Agent," which both
misname the product and lean on generic AI-industry copy
that doesn't describe what TrainingBench is.

## Background

Step 1a execution on 2026-12-08: operator observed the
product header / subtitle in the UI showing one of
"AI Chat Agent" or "AI Training Agent" depending on the
current mode. These labels are set in
`static/script.js` lines 128 and 137.

Operator direction (recorded in findings log):

> "TrainingBench is not defined as an AI Chat Agent... for
> now use 'Agent Builder'."

"Agent Builder" is the interim product label pending any
future branding decision (branding decisions are deferred
per memory `feedback_branding_deferred`).

**Locations**:
- `static/script.js:128` — "AI Chat Agent" subtitle label
- `static/script.js:137` — "AI Training Agent" subtitle label

## Scope

- **R1**: Replace both strings in `static/script.js` with
  `"Agent Builder"`.
- **R2**: Grep for any other occurrences of "AI Chat
  Agent" or "AI Training Agent" across the repo (JS, HTML,
  templates, backend response strings, docs) and update
  consistently.
- **R3**: Decide whether the chat/training MODE distinction
  should remain visible. If yes, consider "Agent Builder —
  Chat" and "Agent Builder — Training" as the dynamic
  subtitle pattern. If the mode is already indicated
  elsewhere in the UI, drop the suffix.

## Acceptance criteria

- **AC1**: On a fresh TB install, the product subtitle
  reads "Agent Builder" (or "Agent Builder — Chat/Training"
  if R3 keeps the mode indicator) in both chat and training
  modes.
- **AC2**: `git grep -i "AI Chat Agent"` and
  `git grep -i "AI Training Agent"` return zero matches
  across the repo.
- **AC3**: README.md and INSTALL.md (and any other
  user-facing docs) consistent with the new label.

## Not in scope

- A full branding decision (logo, tagline, LLC-suffix
  visibility, etc.). Those are deferred to a dedicated
  branding phase per memory `feedback_branding_deferred`.
- Changes to `#tb-nav-admin-group` footer or role model.
- Rewording the "TrainingBench" app name itself.

## Design notes

### Why this is a launch-blocker

Product label visible on every page of a fresh install
cannot be wrong at launch. Downstream customer forks will
rebrand anyway, but TB mainline needs to ship with a label
the operator stands behind, not a placeholder. Trivial code
change; non-negotiable before cutting the first public
publication.

### Why "Agent Builder" specifically

Operator's interim choice. Branding is deferred, but a
placeholder was explicitly named so we stop shipping the
current labels. If a later branding decision supersedes
"Agent Builder," that's a separate story.

## Related

- Finding reference: `projmgmt/docs/launch-readiness/1a-execution-findings.md`
  (2026-12-08 UI-3 entry)
- Memory precedent: `feedback_branding_deferred` — branding
  decisions are deferred; "Agent Builder" is an interim
  placeholder.
- Composes with TB-US-113 (chat input placeholder) and
  TB-US-115 (TB-US-NNN scrub from end-user surfaces) as
  part of pre-launch user-facing-copy cleanup.
