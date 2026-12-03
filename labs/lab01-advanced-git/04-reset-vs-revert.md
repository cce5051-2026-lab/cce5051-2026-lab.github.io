# 4 · Reset vs revert

**Time:** 10 min · **Sandbox:** `$SB/ex04-undo` (+ `ex04-origin.git`) · **Check:** `./scripts/check.sh ex04`

## Concepts

`git reset <commit>` moves the **current branch** to `<commit>`. The mode decides what happens to
the staging area (index) and your files (working tree):

| Mode | Branch pointer | Index | Working tree | Typical use |
|---|---|---|---|---|
| `--soft` | moved | kept | kept | squash the last N commits into one |
| `--mixed` *(default)* | moved | reset | kept | un-commit, but keep the changes as unstaged edits |
| `--hard` | moved | reset | **reset** | throw the changes away (dangerous) |

`git revert <commit>` doesn't move anything. It adds a **new** commit that applies the inverse
of `<commit>`. History only grows.

!!! danger "The rule"
    **Never reset past a commit that others already have** (anything you have pushed to a shared
    branch). Rewriting it makes everyone else's history diverge from yours. For shared commits, use
    **revert**.

## The scenario

```bash
cd $SB/ex04-undo
git lg
git status -sb               # how far ahead of origin/main are you?
```

The first four commits are **pushed** (`origin/main`). A teammate's *"Introduce shouting bug"* is
among them. On top of that you have three **local, unpushed** commits:

1. *Add config loader (part 1)*
2. *Add config loader (part 2)*
3. *Tmp: debug logging*. This was never supposed to be committed.

## Do it

**a. Un-commit the debug commit but keep the file, to see what `--mixed` does:**

```bash
git reset --mixed HEAD~1     # or just: git reset HEAD~1
git status                   # debug_hooks.py is now untracked
git lg
rm debug_hooks.py
```

**b. Combine part 1 and part 2 into one commit with `--soft`:**

```bash
git reset --soft HEAD~2
git status                   # config_loader.py is staged, holding part 2's content
git commit -m "Add config loader"
```

**c. Fix the shouting bug.** It is already pushed. Decide which tool to use, then use it, and push.
Your push must succeed **without** `--force`.

??? tip "Hint"
    `git log --oneline --grep=shouting` finds the commit. Then `git revert <sha>`, and
    `git push`.

```bash
python3 -c 'from greet import greet; print(greet("Ada"))'     # Hello, Ada!
git lg
```

??? question "Think: what would `git reset --hard HEAD~3` have done at the start?"
    It would have thrown away all three local commits *and* the working-tree changes. That's
    recoverable through the reflog (next exercise) but only for committed work. Uncommitted
    changes thrown away by `--hard` are gone for good.

## Check

```bash
cd $LAB && ./scripts/check.sh ex04
```

!!! abstract "Record in LAB01-SUMMARY.md"
    - In one line each, what `--soft`, `--mixed` and `--hard` did in this exercise.
    - Why the bug fix had to be a `revert` and not a `reset`, with reference to what is on `origin`.
    - Final `git lg` output.
