# 5 · A release, and choosing a workflow

**Time:** 10 min · **Goal:** mark version 1.0.0 with a tag, and name the workflow you followed today.

## Why

A branch name moves forward with every commit. A **tag** stays on one commit for ever, so months
later anyone can find, build or compare exactly what was released. In [lesson 04](https://cce5051-2026-lab.github.io/cdc-5001/lessons/04.git-workflows.html#b3) you saw that in
trunk-based development a release is usually just a tag on `main`.

## 5.1 Tag the release

Make sure `main` is up to date and clean, then tag it:

```bash
git switch main
git pull
git status                        # nothing to commit, working tree clean
git tag -a v1.0.0 -m "Release 1.0.0"
git show v1.0.0 --stat
```

```text
tag v1.0.0
Tagger: Your Name <you@example.com>
Date:   …

Release 1.0.0

commit c1f1b6c… (HEAD -> main, tag: v1.0.0, origin/main, origin/HEAD)
Merge: 85b128c 1990410
…
```

`-a` makes an **annotated** tag, which stores who made it, when, and a message. `git push` does not
send tags, so push it on its own:

```bash
git push origin v1.0.0
```

On GitHub, open the branch menu, then the **Tags** tab: `v1.0.0` is there.

## 5.2 Which workflow was this?

Look at your history with `git lg`, and recall the comparison from [lesson 04](https://cce5051-2026-lab.github.io/cdc-5001/lessons/04.git-workflows.html#b4):

| | GitFlow | Trunk-based development |
|---|---|---|
| Branches that live for ever | `main` and `develop` | `main` only |
| Other branches | days to weeks | hours, at most a day |
| A release | a `release/*` branch, then a tag on `main` | a tag on `main` |
| Fits | planned releases, several versions in use | frequent deploys, one version live |

GitHub flow, from [lesson 03](https://cce5051-2026-lab.github.io/cdc-5001/lessons/03.git-branching-pull-requests.html#b4), is a simple form of trunk-based development: short branches that join
`main` through a pull request.

## Check

```bash
./scripts/check.sh step5
```

## Record

In `LAB01-SUMMARY.md`, step 5: paste the first lines of `git show v1.0.0 --stat`, then answer the two
questions: which workflow you followed today, with two facts from your history, and which workflow
you would choose for the desktop app team, and why. Commit and push the summary.

- [ ] `v1.0.0` is on GitHub, on a commit of `main`.
- [ ] `./scripts/check.sh step5` shows 3 PASS.
