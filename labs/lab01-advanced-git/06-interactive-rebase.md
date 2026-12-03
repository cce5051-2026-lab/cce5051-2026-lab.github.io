# 6 · Interactive rebase

**Time:** 20 min · **Sandbox:** `$SB/ex06-interactive` · **Check:** `./scripts/check.sh ex06`

## Concepts

`git rebase -i <base>` opens a **todo list** with one line per commit after `<base>`, oldest first.
You edit the list and Git replays it top to bottom:

| Command | Effect |
|---|---|
| `pick` | keep the commit as is |
| `reword` | keep it, but edit the message |
| `squash` | meld into the previous commit and **combine** both messages |
| `fixup` | meld into the previous commit and **discard** this message |
| `fixup -C` | meld into the previous commit and use **this** commit's message instead |
| `drop` (or delete the line) | remove the commit |
| *reorder lines* | reorder commits |
| `exec <cmd>` | run a shell command at that point (e.g. run the tests) |

**`--autosquash`**: if you commit with `git commit --fixup=<sha>`, the message becomes
`fixup! <subject of sha>`. `git rebase -i --autosquash` then moves that commit under its target
and marks it `fixup` for you.

## Part A: turn a messy branch into a clean story

```bash
cd $SB/ex06-interactive
git switch feature/search
git log --oneline main..
```

```text
b7b02a2 add tests
952f825 fixup! Add search index
f268358 Remove debug print
89cd116 Add query parser
5885252 WIP debug print
79a79bb fix typo in index
83ed699 wip
d5ca5ab Add search index
```

Your reviewer wants exactly **three** commits, in this order:

1. **Add search index**: the index, with the typo already fixed and the docstring included
2. **Add query parser**: the finished parser, with no trace of the debug print
3. **Add search tests**

The **final code must not change**. Only the history changes. Save the current tree id first so
you can prove it:

```bash
git rev-parse HEAD^{tree}           # note this down
git rebase -i --autosquash main
```

Notice that the `fixup!` line has already moved under *Add search index*. Arrange the rest yourself.

!!! warning "Autosquash isn't magic"
    The `fixup!` commit was written **after** the typo was fixed, so its patch mentions
    `build_index`. Autosquash puts it straight under *Add search index*, where the function is still
    called `bulid_index`, and that replay **conflicts**. Commits that depend on each other have to
    stay in dependency order. Move *fix typo in index* up so it comes before the `fixup!` line.
    If you already hit the conflict, `git rebase --abort` and start again.

??? tip "Hint: one working todo list"
    ```text
    pick   d5ca5ab Add search index
    fixup  79a79bb fix typo in index
    fixup  952f825 fixup! Add search index
    reword 83ed699 wip                    ← new message: Add query parser
    fixup  5885252 WIP debug print
    fixup  89cd116 Add query parser
    fixup  f268358 Remove debug print
    reword b7b02a2 add tests              ← new message: Add search tests
    ```
    The hashes in your sandbox match these, because the scenario is built with fixed dates and authors.

Verify:

```bash
git log --oneline main..            # 3 commits
git rev-parse HEAD^{tree}           # identical to before
python3 test_search.py
```

!!! tip "If you get lost mid-rebase"
    `git rebase --abort` returns to the messy branch. After a *finished* rebase, the old tip is
    in `ORIG_HEAD` and `git reflog`.

## Part B: undo a teammate's botched interactive rebase

A teammate "cleaned up" `feature/export` and broke it.

```bash
git switch feature/export
git log --oneline main..
git show --stat HEAD
```

The branch should have four commits: *exporter base*, *CSV*, *JSON*, *XML*. After the botched rebase,
the JSON exporter is **gone** and XML has been squashed into the CSV commit.

**Restore the branch to exactly how it was before the bad rebase**, using the branch's reflog.

??? tip "Hint"
    `git reflog feature/export`: the entry right below `rebase (finish)` is the old tip.
    `git reset --hard feature/export@{1}`.

## Check

```bash
cd $LAB && ./scripts/check.sh ex06
```

!!! abstract "Record in LAB01-SUMMARY.md"
    - The todo list you actually used in Part A.
    - Before/after `git log --oneline main..` and the two tree ids. Why does it matter that they are equal?
    - Part B: the reflog line you used and the command.
    - When you would choose `squash` over `fixup`.
