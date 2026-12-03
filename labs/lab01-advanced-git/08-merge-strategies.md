# 8 · Merge vs rebase strategies

**Time:** 10 min · **Sandbox:** `$SB/ex08-strategies` · **Check:** `./scripts/check.sh ex08`

## Concepts

There are three common ways to land a feature branch on `main`, and three matching buttons on
GitHub's pull-request page:

| Strategy | Command | GitHub button | History |
|---|---|---|---|
| **Merge commit** | `git merge --no-ff feature` | *Create a merge commit* | keeps every commit, plus a merge commit that records "this was a feature" |
| **Rebase + fast-forward** | `git rebase main` on the feature, then `git merge --ff-only` | *Rebase and merge* | linear, and every commit is kept |
| **Squash** | `git merge --squash feature && git commit` | *Squash and merge* | linear, with one commit per feature and the individual commits lost |

```mermaid
gitGraph
  commit id: "Initial"
  branch feature
  commit id: "email"
  commit id: "sms"
  checkout main
  commit id: "license"
  merge feature id: "Merge (no-ff)"
```

None of these is "correct". Each trades **history fidelity** against **readability**.

## Do it

Land the **same** branch three times, on three throwaway branches, so you can compare:

```bash
cd $SB/ex08-strategies
git lg

# 1. merge commit
git switch -c try-noff main
git merge --no-ff feature/notifications

# 2. squash
git switch -c try-squash main
git merge --squash feature/notifications
git commit -m "Add email and SMS notifications"

# 3. rebase + fast-forward (rebase a copy, so feature/notifications itself stays put)
git switch -c tmp-rebased feature/notifications
git rebase main
git switch -c try-ff main
git merge --ff-only tmp-rebased
git branch -D tmp-rebased

git switch main
git lg
```

Compare all three:

```bash
git diff try-noff try-squash         # empty: identical code
git diff try-noff try-ff             # empty
git log --oneline main..try-noff
git log --oneline main..try-ff
git log --oneline main..try-squash
git log --oneline --first-parent try-noff     # the "one line per feature" view of a merge history
```

??? question "Think: which history helps `git bisect` and `git revert` most?"
    - **Squash** gives one commit per feature, so you can revert a feature with one command, but
      bisect can only point at the whole feature.
    - **Rebase + ff** keeps small commits, so bisect is precise. Reverting a feature means
      reverting several commits.
    - **Merge commit** lets you `git revert -m 1 <merge>` to undo a whole feature *and* keeps the
      small commits for bisect. The cost is a busier graph.

## Check

```bash
cd $LAB && ./scripts/check.sh ex08
```

!!! abstract "Record in LAB01-SUMMARY.md"
    - The `git lg` graph showing all three branches.
    - A short table of your own: one row per strategy, columns *history shape*, *keeps individual
      commits?*, *easy to revert a whole feature?*.
    - **Your recommendation** for a team of 6 developers working on a service with frequent
      releases, and why. This answer is also one of the discussion questions.
