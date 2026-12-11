# 3 · A teammate pushes first

**Time:** 25 min · **Goal:** you meet the most common team problem in Git: someone else pushed while
you were working. You fix a rejected push and the merge conflict that follows.

## Why

In [lesson 03](https://cce5051-2026-lab.github.io/cdc-5001/lessons/03.git-branching-pull-requests.html#b3) every conflict happened between two branches on your own laptop. On a team, the other
side of the conflict is usually a teammate's commit that is already on GitHub. Git then refuses
your push, and `git pull` has to merge their work with yours first.

You will play both people. A second clone of your repository, in `~/lab01-teammate`, is your
teammate's laptop.

```mermaid
flowchart LR
  G[("GitHub<br/>cce5051-lab01-&lt;id&gt;")]
  Y["~/cce5051-lab01-&lt;id&gt;<br/>(you)"]
  T["~/lab01-teammate<br/>(your teammate)"]
  Y <-- push / pull --> G
  T <-- push / pull --> G
```

## 3.1 The teammate's change

The placement cell sent the time and room for Wednesday's talk. Your teammate adds them.

```bash
cd ~
git clone https://github.com/<your-username>/cce5051-lab01-<your-id>.git lab01-teammate
cd lab01-teammate
git config core.hooksPath .githooks      # as README.md says
```

In your editor, open **`~/lab01-teammate/events.py`** (check the path in the tab: it is easy to
open the wrong copy), find this line:

```python
    ("Wed", "Placement talk"),
```

Change it to this, and save:

```python
    ("Wed", "Placement talk, 10 am, Room 101"),
```

```bash
git commit -am "feat(events): add time and room for the placement talk"
git push
```

## 3.2 Your change, at the same time

You did not see that. You heard the talk moved to Thursday, and you change the same line in
**your** copy.

```bash
cd ~/cce5051-lab01-<your-id>
```

Open **`~/cce5051-lab01-<your-id>/events.py`**, find the same line:

```python
    ("Wed", "Placement talk"),
```

Change it to this, and save:

```python
    ("Thu", "Placement talk"),
```

```bash
git commit -am "fix(events): move the placement talk to thursday"
git push
```

```text
 ! [rejected]        main -> main (fetch first)
error: failed to push some refs to 'https://github.com/<your-username>/cce5051-lab01-<your-id>.git'
hint: Updates were rejected because the remote contains work that you do not
hint: have locally. This is usually caused by another repository pushing to
hint: the same ref. If you want to integrate the remote changes, use
hint: 'git pull' before pushing again.
```

GitHub's `main` has a commit (your teammate's) that your `main` does not have. A push may only
move a branch **forward**, as a fast-forward does. Accepting yours would throw your teammate's
commit away, so GitHub refuses. Nothing is lost: your commit is still on your laptop.

!!! danger "Never answer a rejected push with `--force`"
    `git push --force` would make GitHub accept your branch and delete your teammate's commit.
    The fix is always to bring their work in first.

## 3.3 Pull, and meet the conflict

```bash
git pull
```

```text
Auto-merging events.py
CONFLICT (content): Merge conflict in events.py
Automatic merge failed; fix conflicts and then commit the result.
```

`git pull` is two steps: `git fetch` downloads the new commits into `origin/main`, then
`git merge origin/main` merges them into your `main`, because you set `pull.rebase false`. Both
sides changed the same line since the commit they share, so Git cannot choose, exactly as in
[lesson 03](https://cce5051-2026-lab.github.io/cdc-5001/lessons/03.git-branching-pull-requests.html#b3).

```bash
git status                  # both modified:   events.py
git lg                      # your commit and your teammate's, side by side
```

Open `events.py` in your editor:

```text
<<<<<<< HEAD
    ("Thu", "Placement talk"),
=======
    ("Wed", "Placement talk, 10 am, Room 101"),
>>>>>>> 2f8e48996c12e9900e2021d33ad6ae856862f736
```

| Marker | Means |
|---|---|
| `<<<<<<< HEAD` | Start. Below it: **your** version, the branch you are on |
| `=======` | Divider |
| `>>>>>>> 2f8e489…` | End. Above it: the version you are merging in, your teammate's commit (Git shows its hash) |

Copy these five lines into `LAB01-SUMMARY.md` now, before you change them: the summary asks for
them.

## 3.4 Resolve it

Neither side is wrong: the talk is on **Thursday**, at **10 am in Room 101**. Keep both changes.
Replace the five lines, markers included, with this one line, and save:

```python
    ("Thu", "Placement talk, 10 am, Room 101"),
```

!!! tip "In VS Code"
    Above the conflict there are buttons: **Accept Current Change**, **Accept Incoming Change**,
    **Accept Both Changes**. None of them gives the line you want here, so edit the line by hand.
    Always read the result before you go on.

Check for leftover markers, test, then finish the merge:

```bash
git diff --check            # prints nothing when no markers are left
python3 events.py           # Thu: Placement talk, 10 am, Room 101
git add events.py
git commit --no-edit        # Merge branch 'main' of https://github.com/…
git push
```

`--no-edit` keeps the message Git wrote. Your hook lets it through because it starts with `Merge `.
This time the push is a fast-forward: your `main` now contains your teammate's commit.

```bash
git log --oneline --graph -5
```

```text
*   85b128c (HEAD -> main, origin/main, origin/HEAD) Merge branch 'main' of https://github.com/<you>/cce5051-lab01-<id>
|\
| * a442a14 feat(events): add time and room for the placement talk
* | 86c4d8d fix(events): move the placement talk to thursday
|/
* a9665ce build: share git hooks with the team
```

Last, the teammate catches up. Their `main` has nothing new of its own, so this pull is a
fast-forward, with no conflict:

```bash
cd ~/lab01-teammate
git pull                    # Fast-forward
cd ~/cce5051-lab01-<your-id>
```

!!! info "Made a mess of the merge?"
    `git merge --abort` puts everything back as it was before `git pull` merged. Then run `git pull`
    again.

## Check

```bash
./scripts/check.sh step3
```

## Record

In `LAB01-SUMMARY.md`, step 3: paste the push error, the conflict with its markers and your graph,
and answer the question. Commit and push the summary.

- [ ] GitHub's history shows the merge commit with both changes.
- [ ] `./scripts/check.sh step3` shows 4 PASS.
