# If you finish early

These two parts are optional. Do them **before** the clean-up in [6.3](06-submit-and-clean-up.md#63-clean-up),
since the clean-up deletes your folders. Record them in the optional section of `LAB01-SUMMARY.md`.

## Stretch A · Protect `main` (15 min)

### Why

Today the team rule "every change goes through a pull request" was only a promise: in step 3 you
pushed straight to `main`. GitHub can enforce the rule with a **ruleset**: a set of rules for some
branches, which GitHub checks on every push.

### Do it

1. In your repository on GitHub: **Settings → Rules → Rulesets → New ruleset → New branch ruleset**.
2. Ruleset name: `protect main`. Enforcement status: **Active**.
3. Target branches: **Add target → Include default branch**.
4. Under Rules, leave **Restrict deletions** and **Block force pushes** ticked, and also tick
   **Require a pull request before merging**. Leave *Required approvals* at 0: GitHub never lets
   you approve your own pull request.
5. Click **Create**.

Now try to push straight to `main`. Add a line to the optional section of `LAB01-SUMMARY.md`, for
example `Stretch A: started`, and save:

```bash
git switch main
git commit -am "docs(summary): start stretch a"
git push
```

```text
remote: error: GH013: Repository rule violations found for refs/heads/main.
remote:
remote: - Changes must be made through a pull request.
remote:
 ! [remote rejected] main -> main (push declined due to repository rule violations)
```

Copy this error into the summary. Your commit is still on your laptop. Send it through a pull
request instead:

```bash
git switch -c docs/stretch-a           # a new branch that starts at your commit
git push -u origin docs/stretch-a
```

Open the PR, merge it on GitHub (**Merge pull request**) and delete the branch. Then:

```bash
git switch main
git pull                               # Fast-forward: your commit is part of the merge
git fetch --prune
git branch -d docs/stretch-a
```

## Stretch B · Undo a change with `git revert` (15 min)

### Why

The cloud club cancelled the open source sprint. The commit that added it is on `main`, and others
have already pulled it, so you must not rewrite history. `git revert` makes a **new** commit that
does the opposite of an old one. History only grows, so nobody else's copy breaks.

### Do it

Find the commit, then revert it on a branch, since `main` is protected now:

```bash
git switch main
git log --oneline --grep "open source"     # 9b8e7d1 feat(events): add the open source sprint
git switch -c revert/sprint
git revert 9b8e7d1                          # use your own hash
```

Git opens your editor with a message it wrote:

```text
Revert "feat(events): add the open source sprint"

This reverts commit 9b8e7d1….
```

Under the message, add a line that says why, for example `The sprint was cancelled.`, then save and
close. Your hook accepts the message, because it starts with `Revert `.

```bash
git show --stat HEAD                       # events.py | 1 -
python3 events.py                          # no Saturday event, and the count says 3 events
git push -u origin revert/sprint
```

Open a PR, merge it and delete the branch on GitHub, then bring `main` up to date and delete the
branch locally, as in Stretch A.

### Finish

Turn the ruleset off, so you can push the summary straight to `main` again: **Settings → Rules →
Rulesets → protect main → Enforcement status: Disabled → Save changes**. Then fill in the optional
section of the summary, and go back to [6.1](06-submit-and-clean-up.md#61-check-everything).
