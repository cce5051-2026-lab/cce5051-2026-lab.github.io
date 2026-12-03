# 9 · Capstone: worktrees & parallel agents

**Time:** 35 min · **Sandbox:** `$SB/ex09-agents-hub` · **Check:** `./scripts/check.sh ex09`

## Concepts

A normal clone has **one** working directory, so you can only have one branch checked out at a
time. Switching branches means stashing or committing half-done work.

`git worktree` attaches **extra working directories** to the same repository. Each one has its
own checked-out branch, index and files, and they all share one `.git` object store and one set of
branches.

```bash
git worktree add ../wt-auth agent/auth     # new directory with agent/auth checked out
git worktree list
git worktree remove ../wt-auth             # delete the directory (refuses if it has uncommitted changes)
git worktree prune                         # forget worktrees whose directories were deleted by hand
```

| | Second `git clone` | `git worktree add` |
|---|---|---|
| disk | full copy of all objects | shares objects, so only the checked-out files are duplicated |
| branches | separate set, synced by push/fetch | **same** branches, so a commit in one worktree is visible in all of them at once |
| safety | can check out the same branch twice | refuses to check out a branch that is already checked out elsewhere |

!!! info "Why this matters now: AI coding agents"
    Tools that run several AI coding agents in parallel (Claude Code, Codex, Cursor's background
    agents and others) commonly give **each agent its own worktree on its own branch**. The agents
    can then edit, build and test at the same time without touching each other's files. A human,
    the **integrator**, reviews each branch, cleans it up and lands it.

    That's the role you play now. The agents here worked in parallel and left typical problems
    behind: a conflict with `main`, a messy WIP history, and a branch cut from the wrong base.

## The scenario

```bash
cd $SB/ex09-agents-hub
git lg
```

Three agent branches came off the same `main`:

| Branch | Agent's work | Problem |
|---|---|---|
| `agent/auth` | session TTL setting + auth module | **conflicts** with `main`, which raised `TIMEOUT_SECONDS` to 30 |
| `agent/search` | search module | **messy history**: `wip search`, `tmp debug`, `search works??`, `fixup! …` |
| `agent/billing` | invoice/billing module | **wrong base**: branched from `agent/auth` instead of `main` |

## Do it

### 1. A worktree per agent (5 min)

```bash
git worktree add ../ex09-wt-auth    agent/auth
git worktree add ../ex09-wt-search  agent/search
git worktree add ../ex09-wt-billing agent/billing
git worktree list
ls ..
```

Try to check out an agent's branch in the main worktree:

```bash
git switch agent/auth            # fatal: 'agent/auth' is already used by worktree at ...
```

All worktrees share one set of branches. After step 2 below, confirm that a commit you make in
`../ex09-wt-auth` is visible from the main worktree **immediately**, with no push or fetch:

```bash
git log --oneline -1 agent/auth      # run from $SB/ex09-agents-hub
```

### 2. Your own commit in each worktree (5 min)

In **each** of the three worktrees, add one line under `## Unreleased` in `CHANGELOG.md`
describing that agent's change, e.g. `- auth: session TTL setting and auth module`, and commit it.
These are hand-written commits by you, the integrator.

Each agent branch touches the same spot in the same file, so expect conflicts later.

### 3. Clean up and integrate (20 min)

**Goal:** `main` contains all three features, `python3 tests.py` passes, and the history is clean:

- no `wip` / `tmp` / `fixup!` / `??` commit subjects on `main`
- the auth commits appear **once** (billing's wrong base must be fixed)
- `config.py` keeps `TIMEOUT_SECONDS = 30` **and** gains `SESSION_TTL_MINUTES = 15`
- the `CHANGELOG.md` *Unreleased* section has all three entries

**You choose the strategy**: rebase + fast-forward, `--no-ff` merges, or squash, using what you
learnt in exercise 8. Do each branch's cleanup **inside its own worktree**, and land it from the
main worktree.

??? tip "Hint 1: order matters for billing"
    `git rebase --onto main agent/auth` (run inside the billing worktree) uses `agent/auth` as the
    old base. Fix billing's base **before** you rebase `agent/auth`. Once auth has been rebased,
    that name points at the *new* commits and `--onto` will cut in the wrong place. If you've
    already rebased auth, use the old hash: `git reflog agent/auth`.

??? tip "Hint 2: search cleanup"
    Inside `../ex09-wt-search`:
    `git rebase -i main`, then `pick` the first commit and `fixup` the other agent commits under
    it, reword it to `Add search module`, and keep your CHANGELOG commit as a separate `pick`.

??? tip "Hint 3: one possible flow (rebase + fast-forward)"
    ```text
    billing worktree: git rebase --onto main agent/auth
    auth worktree:    git rebase main           → resolve config.py
    main worktree:    git merge --ff-only agent/auth
    search worktree:  git rebase -i main        → squash WIP; resolve CHANGELOG
    main worktree:    git merge --ff-only agent/search
    billing worktree: git rebase main           → resolve CHANGELOG
    main worktree:    git merge --ff-only agent/billing
    ```

### 4. Tear down (5 min)

```bash
cd $SB/ex09-agents-hub
python3 tests.py                    # OK - modules checked: auth, search, billing
git worktree remove ../ex09-wt-auth
git worktree remove ../ex09-wt-search
git worktree remove ../ex09-wt-billing
git worktree prune
git branch -d agent/auth agent/search agent/billing   # -D if you squashed
git worktree list                   # only the main worktree
git lg
```

Notice that `git branch -d` refuses while a branch is still checked out in a worktree.

## Check

```bash
cd $LAB && ./scripts/check.sh ex09
```

!!! abstract "Record in LAB01-SUMMARY.md"
    - `git worktree list` with all four worktrees, and the "already used by worktree" error.
    - The strategy you chose to integrate the agents' work and **why**: refer back to exercise 8.
    - What went wrong (or would have) with billing's wrong base, and how you fixed it.
    - Final `git lg` of `main`.
    - Two advantages of worktrees over separate clones for running parallel AI agents, and one risk.
