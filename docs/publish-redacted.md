# publish-redacted — fresh-history publication tool

`scripts/publish-redacted.sh` produces a redacted-history
branch of this repo that's ready to push to a fresh public
remote. Its purpose is to ensure nothing in your pre-scrub
git history can be recovered from the public distribution.

This is for operators who have scrubbed their working tree
(via a scrub arc like TB-US-106) and want to publish the
scrubbed state to a new public repo without the full
development history coming along for the ride.

## What problem it solves

When you scrub strings out of your working tree, the DELETED
commits are still searchable in git history:

```bash
git log -S "removed-term" --all
# shows every commit that ever touched that term
```

If you `git push` your branch to a new public remote, git
uploads the ENTIRE commit history. Public downloaders can
`git log -S "removed-term"` and recover the scrubbed content.

The fix: create a new branch with no connection to the old
history — a **single initial commit** containing just the
current scrubbed working tree. Push that branch instead.
Public history starts at one commit.

## When to use it

**Use this tool when**:

- You're ready to publish your repo to a public remote
- You've already done working-tree scrubbing (TB-US-106 or
  equivalent)
- You want "launch day" to be a one-shot clean start

**Don't use this tool when**:

- You're pushing to a private staging repo that only
  trusted testers access. They can see the full history;
  that's fine.
- You want to preserve development narrative. This tool
  discards history by design.
- Your working tree isn't clean yet. Run the scrub first,
  then run this.

## Design choices

- **Fresh history, not history rewrite.** `git filter-repo`
  can scrub strings throughout git history, but changes
  every commit SHA and breaks collaborator forks. Fresh
  history is a single clean break.
- **Single commit, not reconstructed multi-commit history.**
  Faking a commit history is dishonest; "here's the state"
  is cleaner.
- **Script never pushes.** The operator pushes manually
  after reviewing the orphan branch. Prevents launch-day
  mistakes.
- **Operator-only.** Requires repo-write access; not a
  self-serve feature for testers or external users.

## How it works

Four phases:

**1. Load config** — Read `.scrub-targets` (one pattern per
line, comments with `#`). Captures the strings/patterns
that MUST NOT appear in the public distribution.

**2. Verification** — Pre-flight checks that must all pass
before any branch creation:
- Working tree is scrubbed — `git grep -E` for each
  pattern across all tracked files. Any match aborts.
- No uncommitted changes — `git status` is clean.
- Current branch is `main` or `master` (override with
  `--allow-non-main`).

**3. Orphan branch creation** — If verification passes:
- `git checkout --orphan <target-branch>`
- Single initial commit containing the current working
  tree.
- Commit message is operator-supplied or a generic default.

**4. Guidance** — Report the new orphan branch's SHA, file
count, and the exact push commands to run manually.

Nothing is auto-pushed. Nothing on `main` is modified.

## Usage

### Dry-run (recommended first step)

```bash
./scripts/publish-redacted.sh --dry-run
```

Runs phases 1-2. If verification passes, reports
"Working tree clean; ready to publish." If verification
fails, lists exact file+line locations of any
`.scrub-targets` matches — you fix those, re-run until
clean.

### Create the redacted branch

```bash
./scripts/publish-redacted.sh \
    --target-branch launch-release \
    --commit-message "TrainingBench v0.1.0"
```

Creates a `launch-release` branch locally. Doesn't push.
After running, the operator reviews:

```bash
git log launch-release --oneline    # should show one commit
git ls-tree -r launch-release --name-only | wc -l    # file count
```

### Publish to a fresh remote

```bash
git remote add release git@github.com:your-org/your-repo.git
git push release launch-release:main
```

The target remote should be a NEW, EMPTY repo. If the remote
already has content, the script won't help you; you need to
decide whether to force-push (dangerous) or create a new repo.

## `.scrub-targets` config

One pattern per line. Lines starting with `#` are comments.
Blank lines are ignored.

Patterns are POSIX extended regexes (interpreted via
`grep -E` / `git grep -E`).

Example:

```
# Customer engagement content scrubbed under TB-US-106
\bcustomer-name\b

# Operator-local filesystem paths
/home/operator/

# Personal email of the operator
operator@example\.com
```

Use word boundaries (`\b`) for most cases to avoid false
positives from substring matches.

Legitimate references that should NOT be scrubbed can be
documented in the config file as comments (makes the
"we checked this" record visible).

## Collaborator use case

Any TB-based fork (a customer-engagement fork like a
hypothetical `customer-fork/`, for example) can use this
tool to publish a redacted version of itself. The fork
maintainer:

1. Does their own scrub of proprietary content from the
   working tree
2. Writes their own `.scrub-targets` with their proprietary
   patterns
3. Runs `scripts/publish-redacted.sh --dry-run` to verify
4. Runs with `--target-branch` to create the orphan branch
5. Pushes manually to their public remote

Each fork manages its own publication. TB operator is not
in the loop.

## Safety rails built into the script

- **Never pushes.** The operator must `git push` manually.
- **Never force-removes work.** Original branches are not
  modified.
- **Default to dry-run.** Omitting `--target-branch`
  produces a report-only run.
- **Explicit overwrite confirmation.** If the orphan branch
  already exists, the script prompts before deleting it.
- **Switches back to source branch at end.** Operator
  doesn't accidentally continue working on the orphan.
- **No automatic rollback on partial failure.** If the
  script fails mid-way, operator sees the partial state and
  can clean up with `git branch -D <name>`. The tool prefers
  "leave the mess visible" over "quietly undo."

## Relation to other launch-prep work

- **TB-US-106** — the working-tree scrub this tool depends
  on. Nothing to publish-redact if the tree isn't already
  clean.
- **TB-US-107** — the install script. Tested against the
  clean working tree. Will continue to work after
  publish-redacted produces an orphan branch (orphan branch
  contains the same install.sh).
- **`.gitignore`** — orthogonal; "never let this enter git."
  publish-redacted is the safety net for things that got in
  anyway.

## Known limitations

- **Regex patterns, not path-aware.** A legitimate occurrence
  of a scrub term in one file blocks publication even if the
  occurrence is desired. Edit `.scrub-targets` to be more
  specific (with word boundaries or context) to avoid.
- **Doesn't scan `.git/` itself.** Only inspects tracked
  files. If the pattern lives ONLY in a past commit (not in
  the current tree), the script won't find it — but by
  definition that content won't be in the orphan commit
  either, so this is correct behavior.
- **Doesn't help with pre-launch testers.** They clone from
  a staging remote that has full history. Use this when
  going from staging to public.
