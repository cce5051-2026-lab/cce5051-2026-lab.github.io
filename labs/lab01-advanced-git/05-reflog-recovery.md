# 5 · Disaster recovery with reflog

**Time:** 10 min · **Sandbox:** `$SB/ex05-disaster` · **Check:** `./scripts/check.sh ex05`

## Concepts

Branches are just pointers. When a pointer moves (commit, reset, rebase, checkout, merge), Git
writes the old and new positions to a **reflog**, a private, local diary of where `HEAD` and each
branch have been.

```bash
git reflog                    # where HEAD has been
git reflog show main          # where main has been
git show HEAD@{3}             # "where HEAD was 3 moves ago"
git show main@{1}             # "where main was before its last move"
```

A commit you can no longer see in `git log` is usually **not deleted**. It is just unreferenced.
As long as it appears in a reflog (entries expire after 90 days by default), you can point a
branch at it again.

`ORIG_HEAD` is a shortcut: `reset`, `rebase` and `merge` save the previous `HEAD` there before
they do something drastic.

!!! warning "What reflog cannot save"
    Changes that were **never committed**. `git reset --hard` and `git checkout -- <file>` wipe
    uncommitted edits with no record. The reflog is also **local**: it isn't pushed and isn't
    in anyone else's clone.

## Do it: cause the disaster

```bash
cd $SB/ex05-disaster
git lg                          # note the experiment branch and the 4 commits on main
```

Now run these two commands. **Yes, really.**

```bash
git branch -D experiment        # delete an unmerged branch
git reset --hard HEAD~3         # throw away three commits on main
git lg                          # gone?
```

## Do it: recover, using only the reflog

1. Bring `main` back to *Add export tests*.
2. Re-create the `experiment` branch at *Experiment: benchmark notes*.

```bash
git reflog
```

??? tip "Hint 1: main"
    The entry just below `reset: moving to HEAD~3` is where main was before the disaster.
    `git reset --hard HEAD@{1}`, or `ORIG_HEAD`, or the hash.

??? tip "Hint 2: experiment"
    Deleting a branch also deletes *its* reflog, but `HEAD`'s reflog still remembers
    `commit: Experiment: benchmark notes`. `git branch experiment <sha>`.

```bash
git lg                          # everything is back
```

## Check

```bash
cd $LAB && ./scripts/check.sh ex05
```

!!! abstract "Record in LAB01-SUMMARY.md"
    - The `git reflog` output you used, with the two lines you relied on highlighted (bold or a comment).
    - The exact recovery commands.
    - Why the branch could be recovered even though its own reflog was deleted.
    - One kind of loss the reflog **cannot** recover from.
