# 2 · A commit hook the whole team shares

**Time:** 25 min · **Goal:** a `commit-msg` hook and a `pre-commit` hook, committed in the repository,
that work for every teammate on Linux, macOS and Windows.

## Why

In [lesson 02](https://cce5051-2026-lab.github.io/cdc-5001/lessons/02.git-basics-commit-hooks.html#b3) you first wrote hooks in `.git/hooks`, then saw that nothing in `.git/` is ever
committed, so teammates never get them. This time you start the team way: the hooks live in a
committed `.githooks` folder, and `core.hooksPath` tells Git to run them from there.

The team also adds one rule: the first line of a message may have **at most 72 characters**, so
it fits in `git log --oneline` and on GitHub's pages without being cut off.

## 2.1 Write the hooks

```bash
mkdir .githooks
```

In your editor, create `.githooks/pre-commit` with this content, and save. It refuses any commit
that stages a `.env` file:

```sh
#!/bin/sh
# Stop the commit if a .env file is staged.
if git diff --cached --name-only | grep -q '\.env$'; then
  echo "pre-commit: .env files hold secrets. Unstage it with: git restore --staged .env"
  exit 1
fi
```

Create `.githooks/commit-msg` with this content, and save. Copy the `pattern=` line exactly:

```sh
#!/bin/sh
# Check the first line of the commit message. $1 is the path of the file that holds it.
first_line=$(head -n 1 "$1" | tr -d '\r')    # tr removes Windows line endings

case "$first_line" in
  "Merge "*|"Revert "*) exit 0 ;;            # messages that Git writes itself
esac

pattern='^(feat|fix|docs|style|refactor|test|chore|ci|build|perf|revert)(\([a-z0-9-]+\))?!?: [a-z](.*[^.])?$'
if ! echo "$first_line" | grep -Eq "$pattern"; then
  echo "commit-msg: \"$first_line\" does not follow our commit rules."
  echo "  Format:  type(scope): subject      (the scope is optional)"
  echo "  Subject: starts with a lower-case letter, no full stop at the end"
  exit 1
fi

if [ ${#first_line} -gt 72 ]; then
  echo "commit-msg: the first line has ${#first_line} characters. Keep it to 72 or fewer."
  exit 1
fi
```

What is new compared with [lesson 02](https://cce5051-2026-lab.github.io/cdc-5001/lessons/02.git-basics-commit-hooks.html#b4):

| Part | Means |
|---|---|
| The `case` block | Messages Git writes itself, for a merge or a `git revert`, always pass. You added this in [lesson 03](https://cce5051-2026-lab.github.io/cdc-5001/lessons/03.git-branching-pull-requests.html#b2), after the hook refused a merge. Here it comes first. |
| `${#first_line}` | The number of characters in `first_line` |
| `[ … -gt 72 ]` | True when that number is **g**reater **t**han 72 |

## 2.2 Turn them on, and make them work everywhere

```bash
chmod +x .githooks/pre-commit .githooks/commit-msg
git config core.hooksPath .githooks
git config core.hooksPath                    # prints: .githooks
```

Two things break a shared hook on another machine. Fix both now, as in [lesson 02](https://cce5051-2026-lab.github.io/cdc-5001/lessons/02.git-basics-commit-hooks.html#b4):

```bash
git add --chmod=+x .githooks/pre-commit .githooks/commit-msg
```

Then create a file named `.gitattributes` with this one line, and save:

```text
.githooks/* text eol=lf
```

- `--chmod=+x` stores the execute permission **inside Git**, so a clone on Linux or macOS gets
  executable hooks. Without it, Git ignores them there.
- `eol=lf` checks the hooks out with Linux line endings on every machine. A shell script with
  Windows line endings fails with errors such as `then\r: not found`.

The setting `core.hooksPath` lives in `.git/config`, so it is not committed either. Tell teammates
about it: add this section at the end of `README.md`, and save:

```markdown
## After cloning

Turn on the shared Git hooks once:

    git config core.hooksPath .githooks
```

## 2.3 Test the hooks

Stage everything for the commit, then try three bad messages. Before each one, guess the result.

```bash
git add .githooks .gitattributes README.md
git status --short            # A .gitattributes  A .githooks/commit-msg  A .githooks/pre-commit  M README.md
git commit -m "added new event"
git commit -m "Feat: add an event"
git commit -m "feat(events): add a long list of every single event that the cloud club is planning for this term"
```

Each one is refused, and the hook says why, for example:

```text
commit-msg: the first line has 97 characters. Keep it to 72 or fewer.
```

A hook is just a script, so you can also run it yourself, on a message in a file, without making a
commit. `$?` holds the exit code of the last command: `0` means accepted.

```bash
echo "fix(events): sort events by day" > /tmp/msg.txt
.githooks/commit-msg /tmp/msg.txt
echo $?                       # 0
```

Now test `pre-commit`. `-f` adds `.env` even though it is ignored:

```bash
git add -f .env
git commit -m "chore: add config"      # refused by pre-commit
git restore --staged .env              # unstage it again
```

Finally, the real commit:

```bash
git commit -m "build: share git hooks with the team"
git push
git ls-files -s .githooks
```

```text
100755 3b18e5126c7a… 0	.githooks/commit-msg
100755 9f2c2d5e8b4f… 0	.githooks/pre-commit
```

`100755` means Git stores both hooks as executable.

!!! note "Hooks are a first check, not a guarantee"
    `git commit --no-verify` skips every hook, and a clone without `core.hooksPath` never runs
    them. In Lab 02 the same rules run again in GitHub Actions on every push, where no one can skip
    them.

## Check

```bash
./scripts/check.sh step2
```

The script also runs your committed hooks on test messages. All ten lines should say `PASS`.

## Record

In `LAB01-SUMMARY.md`, step 2: fill in the table with what the hook did with each message, paste
`git ls-files -s .githooks`, and answer the question. Commit and push the summary.

- [ ] The three bad messages were refused, and `build: share git hooks with the team` is on GitHub.
- [ ] `./scripts/check.sh step2` shows 10 PASS.
