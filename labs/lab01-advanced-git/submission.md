# Evidence, summary & submission

**Time:** 25 min (plus the notes you took as you went)

Your submission is your **GitHub repository** `cce5051-lab01-<your-id>`. It must contain:

1. a completed **`LAB01-SUMMARY.md`**
2. **evidence in the repository's own history** that you can resolve a conflict and land a pull
   request with a deliberate strategy

The summary shows you understood the material. The commit graph shows you did the work.

## Evidence task E1: a real conflict in your own repo (10 min)

Work in your submission repo, **not** the sandbox:

```bash
cd $LAB
git switch main && git pull
cat evidence/conflict.md
```

1. Create a branch `evidence/conflict-demo` and change the `Preferred integration strategy:` line
   to one value. Commit.
2. Switch back to `main` and change **the same line** to a different value. Commit.
3. `git merge evidence/conflict-demo`, resolve the conflict by writing a line that combines both
   (e.g. `rebase + ff for features, merge commits for releases`), and commit the merge.
4. `git push origin main`.

## Evidence task E2: a pull request with a strategy you chose (5 min)

1. `git switch -c evidence/pr-demo`
2. Create `evidence/strategy.md` and write 3–5 lines: which of *merge commit*, *squash* or
   *rebase and merge* you will use for this PR, and why.
3. Commit it (two small commits are fine), then `git push -u origin evidence/pr-demo`.
4. On GitHub, open a pull request **into `main` of your own repository**, then merge it with the
   button that matches your choice.
5. Back in the terminal: `git switch main && git pull`.

```bash
./scripts/check.sh evidence
```

## Complete the summary (10 min)

Fill in every `TODO` in `LAB01-SUMMARY.md`, including the **discussion questions** at the end
and the **AI-assistance declaration**. Then:

```bash
./scripts/check.sh all | tail -1          # paste the full output into the summary
./scripts/check.sh summary
git add -A && git commit -m "Complete lab 01 summary" && git push
git log -1 --format=%H                    # record this hash in the summary header, commit, push
```

## Submit

Submit your repository URL, `https://github.com/<your-github-username>/cce5051-lab01-<your-id>`,
**through the channel your instructor specifies**. Make sure the repository is **public**.

## Grading (20 marks)

| Component | Marks | What earns full marks |
|---|---|---|
| Exercise records in the summary | 8 | Every exercise has real commands, real output, and a correct "what happened and why" in your own words |
| Discussion answers | 5 | Clear, correct and specific: they reference what you saw in the lab, not generic definitions |
| Repository history evidence | 5 | E1's resolved conflict and E2's PR merge are visible in `git log --graph`, and the strategy you used matches the one you explained |
| Capstone | 2 | Final `main` of the agents hub is clean, and the integration strategy is justified |

Passing every automated check is **not** the same as full marks. The checks confirm the end
state. Your explanations show the understanding.

## Clean up the lab machine (2 min)

!!! danger "Do this before you log out"
    ```bash
    git credential-cache exit                         # forget the cached token
    git config --global --unset credential.helper
    git config --global --unset user.name
    git config --global --unset user.email
    rm -rf ~/cce5051-lab01-sandbox
    rm -rf ~/cce5051-lab01-<your-id>                  # only after you have pushed!
    ```
    Then, on GitHub: **Settings → Developer settings → Fine-grained tokens → delete** the lab token.
