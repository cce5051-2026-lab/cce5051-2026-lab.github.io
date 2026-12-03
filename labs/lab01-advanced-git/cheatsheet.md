# Cheat sheet

## Look before you leap

| Command | Shows |
|---|---|
| `git log --oneline --graph --all --decorate` (`git lg`) | the whole commit graph |
| `git status -sb` | branch, ahead/behind, and short status |
| `git diff A...B` | what B changed since it branched from A |
| `git log A..B` | commits in B that are not in A |
| `git merge-base A B` | the common ancestor |
| `git reflog` / `git reflog <branch>` | where HEAD / a branch has been |

## Conflicts

| Command | Does |
|---|---|
| `git config --global merge.conflictStyle diff3` | show the base in conflict markers |
| `git diff --name-only --diff-filter=U` | list conflicted files |
| `git show :1:f` / `:2:f` / `:3:f` | base / ours / theirs version of `f` |
| `git checkout --ours f` / `--theirs f` | take one side wholesale (**swapped during a rebase!**) |
| `git log --merge` | commits involved in the conflict |
| `git merge --abort` · `git rebase --abort` | back to before the operation |

## Undo

| Situation | Command |
|---|---|
| Un-commit, keep changes staged | `git reset --soft HEAD~1` |
| Un-commit, keep changes unstaged | `git reset HEAD~1` |
| Throw away the last commit **and** its changes | `git reset --hard HEAD~1` |
| Undo a **pushed** commit | `git revert <sha>` |
| Undo a pushed merge | `git revert -m 1 <merge-sha>` |
| "I just reset/rebased by mistake" | `git reset --hard ORIG_HEAD` |
| Find a lost commit | `git reflog`, then `git branch rescue <sha>` |
| Restore a branch to before its last move | `git reset --hard <branch>@{1}` |

## Rewrite history (local / unshared only)

| Goal | Command |
|---|---|
| Edit the last commit | `git commit --amend` |
| Make a fix-up for an older commit | `git commit --fixup=<sha>` |
| Clean up a branch | `git rebase -i --autosquash <base>` |
| Move a branch to a new base | `git rebase --onto <new> <old> <branch>` |
| Compare before/after a rewrite | `git range-diff <base> ORIG_HEAD HEAD` |
| Publish rewritten history | `git push --force-with-lease` (never plain `--force`) |

## Landing a branch

| Strategy | Command |
|---|---|
| Merge commit | `git merge --no-ff feature` |
| Linear | `git rebase main` (on feature), then `git merge --ff-only feature` (on main) |
| Squash | `git merge --squash feature && git commit` |

## Worktrees

| Command | Does |
|---|---|
| `git worktree add ../dir <branch>` | check out an existing branch in a new directory |
| `git worktree add -b new ../dir main` | create a new branch from main in a new directory |
| `git worktree list` | all worktrees and their branches |
| `git worktree remove ../dir` | delete a worktree (clean ones only, unless `--force`) |
| `git worktree prune` | forget worktrees whose directory is gone |
