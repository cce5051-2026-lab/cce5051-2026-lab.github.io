# Lab 01 · Advanced Git

> *"Git makes it very hard to lose work, but very easy to **think** you have lost it."*

You already know `clone`, `add`, `commit`, `push`, `pull` and `branch`. This lab is about
what happens when things go wrong, and about the history your team reads afterwards.
In about three hours you will:

- read and resolve **conflicts** that are more than "pick a side", during both merges and rebases
- **undo** work safely: `reset` (soft / mixed / hard) for local history, `revert` for shared history
- **recover** commits that look lost, using `reflog` and `ORIG_HEAD`
- rewrite a messy branch into a clean story with **interactive rebase** and `--autosquash`
- move a branch that was cut from the wrong base with **`rebase --onto`**, and push rewritten
  history safely with **`--force-with-lease`**
- compare **merge, fast-forward and squash** strategies and argue which one your team should use
- run several lines of work in parallel with **`git worktree`**, the mechanism AI coding agents use
  to work on many branches at once, then integrate their work cleanly

## Plan for the session

| # | Exercise | Suggested time |
|---|---|---|
| 0 | [Setup](00-setup.md): your repo, credentials, the practice sandbox | 10 min |
| 1 | [Anatomy of a conflict](01-anatomy-of-a-conflict.md) | 10 min |
| 2 | [Multi-file conflicts](02-multi-file-conflicts.md) | 15 min |
| 3 | [Rebase with repeated conflicts](03-rebase-conflicts.md) | 15 min |
| 4 | [Reset vs revert](04-reset-vs-revert.md) | 10 min |
| 5 | [Disaster recovery with reflog](05-reflog-recovery.md) | 10 min |
| 6 | [Interactive rebase](06-interactive-rebase.md) | 20 min |
| 7 | [`rebase --onto` & `--force-with-lease`](07-onto-and-force-with-lease.md) | 15 min |
| 8 | [Merge vs rebase strategies](08-merge-strategies.md) | 10 min |
| 9 | [Capstone: worktrees & parallel agents](09-capstone-worktrees.md) | 35 min |
| — | [Evidence tasks, summary & submission](submission.md) | 25 min |
| | **Total** | **≈ 3 h** |

Fill in your summary **as you go**. If you leave it all to the end, you will run out of time.

## How each exercise page is laid out

Every exercise follows the same layout:

- **Concepts**: the minimum theory you need.
- **Do it**: steps to follow. Early exercises give every command. Later ones give you the goal
  and let you choose the commands, with hints you can expand.
- **Check**: run `./scripts/check.sh exNN` from your repo. It prints `PASS`/`FAIL` for each
  requirement. A pass is a sanity check, **not** a grade.
- **Record**: what to put in your `LAB01-SUMMARY.md` for that exercise.

!!! tip "Made a mess? That's part of the lab."
    Every practice scenario can be rebuilt from scratch in a second:

    ```bash
    ./scripts/setup-scenarios.sh ex06     # rebuild only exercise 6
    ```

    Before you rebuild, though, try to get out of the mess with what you have learnt.
    That's the most valuable practice in this lab.

## Ground rules

- Use a terminal. GUI clients and IDE buttons hide exactly what you are here to learn.
- Read Git's messages. They usually tell you the next command.
- Before any history-rewriting command, run `git log --oneline --graph --all` and know where you
  are. Run it again afterwards.
- AI assistants are allowed **if you declare them** in your summary. Command output in the
  summary must be real output from *your* terminal, and explanations must be in your own words.
