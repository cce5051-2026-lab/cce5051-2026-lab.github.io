# 1 · Commits that tell a story

**Time:** 15 min · **Goal:** three small commits, each with a Conventional Commits message, and a
secret file that Git never sees.

## Why

One change per commit, with a message that says what kind of change it is, lets a teammate scan the
history and find the commit that broke something. Recall the format from [lesson 02](https://cce5051-2026-lab.github.io/cdc-5001/lessons/02.git-basics-commit-hooks.html#b2):

```text
type(scope): subject
```

The type is one of `feat`, `fix`, `docs`, `refactor`, `test`, `build`, `ci`, `chore`, … in lower
case. The scope in brackets is optional. The subject starts with a lower-case letter, is written as
an instruction ("add", not "added"), and has no full stop at the end.

## 1.1 A bug fix

The last event has a typo: `kick-of`. In your editor, open `events.py`, find this line:

```python
    ("Fri", "Hackathon kick-of"),
```

Change it to this, and save:

```python
    ("Fri", "Hackathon kick-off"),
```

Look at the change before and after staging it:

```bash
git status --short          #  M events.py
git diff                    # -kick-of  +kick-off: the change is not staged yet
git add events.py
git diff                    # nothing: no unstaged changes left
git diff --staged           # the same change again: it is staged
git commit -m "fix(events): correct the hackathon title"
```

## 1.2 A new feature, with a message body

Add a line under the Friday event, so the list ends like this, and save:

```python
    ("Fri", "Hackathon kick-off"),
    ("Sat", "Open source sprint"),
]
```

This time write the message in the editor, with a body that says **why**:

```bash
git add events.py
git commit
```

Your editor opens a file called `COMMIT_EDITMSG`. Above the lines that start with `#`, type:

```text
feat(events): add the open source sprint

The cloud club asked for the sprint to be listed.
```

Save and close it (see [0.3](00-setup.md#03-set-git-up) for your editor). `git log -1` shows the subject and the
body.

## 1.3 Keep a secret out of Git

The script will soon need an API key. Keys go in a `.env` file, which must **never** be committed.
In your editor, create a file named `.env` with this one line, and save:

```text
API_KEY=abc123
```

```bash
git status --short          # ?? .env   (untracked)
```

Open `.gitignore` (it already lists `__pycache__/`), add this line at the end, and save:

```text
.env
```

```bash
git status --short          #  M .gitignore   (.env is no longer listed)
git add .gitignore
git commit -m "chore: ignore env files"
```

## 1.4 Push

```bash
git push
```

Git asks for a username and password. Type your **GitHub username**, then **paste the token** from
0.2 as the password. Nothing appears while you paste: that is normal. Press ++enter++.

```bash
git log --oneline
```

```text
3f1c2ab (HEAD -> main, origin/main, origin/HEAD) chore: ignore env files
9b8e7d1 feat(events): add the open source sprint
5a4c3b2 fix(events): correct the hackathon title
1e0d9f8 Initial commit
```

Your hashes will be different. Refresh your repository on GitHub: the three commits are there, and
`.env` is not.

## Check

```bash
./scripts/check.sh step1
```

All four lines should say `PASS`.

## Record

In `LAB01-SUMMARY.md`, step 1: paste your `git log --oneline`, and explain in your own words what
`git diff` and `git diff --staged` each compare. Then commit the summary:

```bash
git add LAB01-SUMMARY.md
git commit -m "docs(summary): add step 1"
git push
```

- [ ] `git log --oneline` shows my three commits, and `.env` is not on GitHub.
- [ ] `./scripts/check.sh step1` shows 4 PASS.
