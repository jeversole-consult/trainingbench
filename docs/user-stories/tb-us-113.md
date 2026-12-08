# TB-US-113: Chat input placeholder should read "Ask a question"

**Status**: Backlog (drafted; not yet in flight)
**Created**: 2026-12-08
**Author**: Jesse Eversole
**Commit hash(es)**: <filled in on completion>

**Source**: Finding during step 1a execution of the pre-launch
test plan (`projmgmt/docs/launch-readiness/1a-execution-findings.md`,
2026-12-08 UI-2 entry).

## Story

As a new TB user in chat mode, I want the chat input
placeholder to simply say "Ask a question" so I know
immediately what to do, rather than being told to "start
a training session above to begin entering prompts" —
language that assumes a workflow context I do not have
as a chat user.

## Background

Step 1a execution on 2026-12-08: operator logged in as
`tbench` (training-tier), navigated to the chat surface,
and found the chat input placeholder reads:

> "Start a training session above to begin entering prompts..."

**Location**: `static/index.html:420`

```html
<input type="text" id="question-input" placeholder="Start a training session above to begin entering prompts..."
```

This placeholder makes sense in a training-mode workflow
where the user must select a training run before chatting —
but as a default, and especially for chat-role users, it's
confusing. The product is marketed/used as a chat agent at
baseline; the placeholder should match.

## Scope

- **R1**: Change the placeholder on
  `static/index.html:420` to `"Ask a question"`.
- **R2**: Verify no other logic in `static/script.js` or
  elsewhere dynamically overwrites the placeholder with
  the old string. If yes, remove / update those sites too.

## Acceptance criteria

- **AC1**: A fresh TB install, logged in as any role,
  shows "Ask a question" as the placeholder in the chat
  input on first page load.
- **AC2**: No regression if the training-mode workflow
  requires a different prompt once a training session is
  active — the dynamic replacement, if any, still works.

## Not in scope

- Full UX rewording of the chat surface. This is a single
  placeholder change.
- Removing / rewording the "start a training session"
  guidance that appears elsewhere in training mode.

## Design notes

### Why this matters at launch

First impression of an AI product is "what do I do in this
text box." A friendly, conventional "Ask a question" wins
over product-jargon copy. Trivial fix; high clarity return.

## Related

- Finding reference: `projmgmt/docs/launch-readiness/1a-execution-findings.md`
  (2026-12-08 UI-2 entry)
- Composes with TB-US-114 ("AI Chat Agent" → "Agent Builder"
  product label change)
