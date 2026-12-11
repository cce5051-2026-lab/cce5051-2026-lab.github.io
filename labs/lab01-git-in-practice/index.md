# Lab 01 · Git in practice

In lessons [02](https://cce5051-2026-lab.github.io/cdc-5001/lessons/02.git-basics-commit-hooks.html), [03](https://cce5051-2026-lab.github.io/cdc-5001/lessons/03.git-branching-pull-requests.html) and [04](https://cce5051-2026-lab.github.io/cdc-5001/lessons/04.git-workflows.html) you practised Git on a small `git-hooks-practice` folder. In this lab you use
the same skills the way a team does, on a fresh project in your own GitHub repository. You will:

- set Git up properly on a lab machine, and sign in to GitHub safely
- make commits with clear Conventional Commits messages
- share a `commit-msg` and a `pre-commit` hook with the whole team through `core.hooksPath`
- deal with a teammate who pushed first: a **rejected push**, then a **merge conflict** from `git pull`
- get a change reviewed and merged through a **pull request**
- mark a **release** with a tag, and decide which workflow fits a team

The project is a tiny Python script, `events.py`, that prints this week's campus events. From
Lab 02 on you switch to the course's notes app.

## Plan for the session

| Step | Page | Time |
|---|---|---|
| 0 | [Setup](00-setup.md): your repository, a token, Git settings | 20 min |
| 1 | [Commits that tell a story](01-commits.md) | 15 min |
| 2 | [A commit hook the whole team shares](02-shared-hooks.md) | 25 min |
| 3 | [A teammate pushes first](03-teammate-pushes-first.md) | 25 min |
| 4 | [A pull request](04-pull-request.md) | 25 min |
| 5 | [A release, and choosing a workflow](05-release-and-workflow.md) | 10 min |
| 6 | [Check, submit and clean up](06-submit-and-clean-up.md) | 10 min |
| — | [If you finish early](07-if-you-finish-early.md): protect `main`, undo with `git revert` | 30 min |
| | **Total** | **about 3 h** |

Fill in `LAB01-SUMMARY.md` **as you go**, and commit it with the rest of your work. If you leave it
to the end, you will run out of time.

## How each page works

- **Why**: the idea behind the step, in a few lines.
- **Do it**: the commands, and the output you should see. Read the output: Git usually tells you
  what to do next.
- **Check**: a box to tick, and often `./scripts/check.sh stepN`, which prints `PASS` or `FAIL`
  for each part. It only helps you; it gives no marks.
- **Record**: what to write in `LAB01-SUMMARY.md`.

## Ground rules

- Type the commands yourself in a terminal. You learn far more from typing a command and reading its output than from clicking a button.
- Run `git status` whenever you are unsure where you are. It is always safe.
- Output in your summary must be real output from your terminal. Explanations must be in your own
  words. AI tools are allowed if you say in the summary what you used them for.
