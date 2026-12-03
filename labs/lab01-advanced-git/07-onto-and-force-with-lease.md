# 7 · `rebase --onto` & `--force-with-lease`

**Time:** 15 min · **Sandbox:** `$SB/ex07-onto` (+ `ex07-origin.git`, `ex07-colleague-push.sh`) · **Check:** `./scripts/check.sh ex07`

## Concepts

### `rebase --onto`

```text
git rebase --onto <new-base> <old-base> <branch>
```

This takes the commits **after `<old-base>` up to `<branch>`** and replays them onto `<new-base>`.
Use it when a branch was cut from the wrong place:

```mermaid
gitGraph
  commit id: "Initial app"
  branch feature/legacy-ui
  commit id: "Legacy: theme"
  commit id: "Legacy: layout"
  branch feature/payments
  commit id: "Payment model"
  commit id: "Payment API"
  checkout main
  commit id: "Add logging"
```

`feature/payments` should have been branched from `main`. A plain `git rebase main` would drag
both *Legacy UI* commits along. `--onto` cuts them off:

```bash
git rebase --onto main feature/legacy-ui feature/payments
```

### Force pushing, safely

After a rebase, your branch and `origin`'s have **diverged**, so a normal push is rejected.

| Command | Overwrites the remote… |
|---|---|
| `git push --force` | **unconditionally**: whatever a colleague pushed in the meantime is lost |
| `git push --force-with-lease` | only if the remote is still where *your* `origin/<branch>` says it is |

!!! danger "The golden rule of rebasing"
    Don't rewrite commits that other people have based work on. If you must (e.g. a shared feature
    branch), agree on it with the team, and **always** use `--force-with-lease`, never `--force`.

## Do it

```bash
cd $SB/ex07-onto
git lg
```

**a. Fix the base.**

```bash
git rebase --onto main feature/legacy-ui feature/payments
git lg                              # payments now sits on main, with no legacy commits
```

**b. A colleague pushes to the same branch while you are working.** Simulate it:

```bash
$SB/ex07-colleague-push.sh
```

**c. Try to publish your rewritten branch:**

```bash
git push --force-with-lease origin feature/payments      # rejected: "stale info"
```

Your `origin/feature/payments` no longer matches the real remote, so the lease protected your
colleague's commit. A plain `--force` would have deleted it silently. **Don't run it.**

**d. Bring in the colleague's work and try again.**

```bash
git fetch origin
git log --oneline origin/feature/payments@{1}..origin/feature/payments    # what did they add?
```

The colleague's commit sits on the *old*, legacy-based branch. Move just that commit onto your
fixed branch, again with `--onto`:

```bash
git rebase --onto feature/payments origin/feature/payments@{1} origin/feature/payments
git switch -C feature/payments          # point your branch at the result
git lg
git push --force-with-lease origin feature/payments
```

??? question "Why `origin/feature/payments@{1}`?"
    Remote-tracking branches have reflogs too. `@{1}` is where `origin/feature/payments` was
    **before your fetch**, the old tip your colleague built on. Everything after it is new work
    to move across.

??? warning "A trap: `--force-with-lease` after a blind `git fetch`"
    The lease compares against your remote-tracking branch. If an IDE or script runs `git fetch`
    in the background, the lease is refreshed and a later `--force-with-lease` will overwrite work
    you have never seen. `git push --force-with-lease --force-if-includes` (Git 2.30+) adds a
    check that the remote tip is actually included in what you are pushing.

## Check

```bash
cd $LAB && ./scripts/check.sh ex07
```

!!! abstract "Record in LAB01-SUMMARY.md"
    - `git lg` before and after the `--onto` rebase.
    - The exact rejection message from `--force-with-lease`, and what `--force` would have destroyed.
    - The golden rule in your own words, with an example of when breaking it is acceptable.
