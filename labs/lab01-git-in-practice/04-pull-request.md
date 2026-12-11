# 4 · A pull request

**Time:** 25 min · **Goal:** a change goes into `main` only after someone has read it: a branch, a
pull request, a review, a fix, and a merge.

## Why

In step 3 your commit went straight into `main`, and nobody read it first. Teams usually agree that
every change reaches `main` through a **pull request** (PR): a page on GitHub where teammates read
the change and comment on it before it is merged. From Lab 02 on, the automatic checks run there too.

## 4.1 A branch with a change

The cloud club wants the script to say how many events there are.

```bash
git switch main
git pull                          # Already up to date.
git switch -c feature/count
```

In `events.py`, add this function just above the line `if __name__ == "__main__":`

```python
def count(events):
    return len(events)
```

Leave two blank lines above and below it. At the end of the file, under `show(EVENTS)`, add this
line, with the same four spaces in front:

```python
    print(f"{count(EVENTS)} events")
```

Save, then run it:

```bash
python3 events.py                 # the last line is: 4 events
git commit -am "feat(events): show how many events there are"
git push -u origin feature/count
```

`-u` links your local branch to `origin/feature/count`, so a later plain `git push` knows where to
go. Git's output includes a link:

```text
remote: Create a pull request for 'feature/count' on GitHub by visiting:
remote:      https://github.com/<your-username>/cce5051-lab01-<your-id>/pull/new/feature/count
```

## 4.2 Open the pull request

Open that link, or click **Compare & pull request** on your repository page. Check that **base** is
`main` and **compare** is `feature/count`. Then write:

- **Title:** `feat(events): show how many events there are`. Use the commit format: GitHub copies
  the title into the merge commit.
- **Description:** what the change does and how to test it, for example:

    ```markdown
    Adds count(), and the script now prints the number of events at the end.

    To test: run `python3 events.py`. The last line should be `4 events`.
    ```

Click **Create pull request**.

## 4.3 Review a neighbour's pull request

Swap PR links with the person next to you, for example in the class chat. On **their** PR:

1. Open the **Files changed** tab.
2. Hover over the `def count(events):` line, click the blue **+**, and write:
   *"Please add a docstring that says what count returns."*
3. Click **Start a review**, then **Finish your review** (top right), choose **Comment**, and
   **Submit review**.

Working alone? Leave the same comment on your own PR. GitHub does not let you *approve* your own
pull request, but you can comment on it.

!!! note "Comment, Approve or Request changes"
    Your neighbour has no write access to your repository, so GitHub shows their review but would
    not count an **Approve** from them. On a real team, the owner adds teammates as collaborators,
    and a branch rule can require one approval before anyone can merge. You can try such a rule in
    [If you finish early](07-if-you-finish-early.md).

## 4.4 Answer the review with a new commit

Back in your terminal, still on `feature/count`, change the function in `events.py` to this, and
save:

```python
def count(events):
    """Return the number of events."""
    return len(events)
```

```bash
git commit -am "docs(events): explain what count returns"
git push
```

Refresh the PR. The new commit is in it already: a pull request always shows the latest state of its
branch. Reply *"Done"* to the review comment and click **Resolve conversation**.

## 4.5 Merge, and bring your laptop up to date

On the PR page, click **Merge pull request**, then **Confirm merge**. Leave the button on its
default, *Create a merge commit*: that is the merge from [lesson 03](https://cce5051-2026-lab.github.io/cdc-5001/lessons/03.git-branching-pull-requests.html#b4). Then click **Delete branch**.

The merge happened on GitHub, so your laptop does not have it yet:

```bash
git switch main
git pull                          # Fast-forward
git fetch --prune                 # forgets origin/feature/count, which GitHub deleted
git branch -d feature/count       # Deleted branch feature/count
git log --oneline --graph -5
```

```text
*   c1f1b6c (HEAD -> main, origin/main, origin/HEAD) Merge pull request #1 from <you>/feature/count
|\
| * 1990410 docs(events): explain what count returns
| * 8bb8efa feat(events): show how many events there are
|/
*   85b128c Merge branch 'main' of https://github.com/<you>/cce5051-lab01-<id>
```

`git branch -d` deletes the branch without complaint, because both of its commits are now part of
`main`.

## Check

```bash
./scripts/check.sh step4
```

## Record

In `LAB01-SUMMARY.md`, step 4: the link to your merged PR, who reviewed it and what they asked for,
and your graph. Commit and push the summary straight to `main`, as before.

- [ ] My PR shows **Merged**, with a review comment and two commits.
- [ ] I reviewed a neighbour's PR, or my own if I worked alone.
- [ ] `./scripts/check.sh step4` shows 5 PASS.
