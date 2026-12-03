# 1 · Anatomy of a conflict

**Time:** 10 min · **Sandbox:** `$SB/ex01-handmade` (you build it) · **Check:** `./scripts/check.sh ex01`

You build this conflict by hand so you can see exactly what produces one. Every later scenario is
pre-built.

## Concepts

A merge is a **three-way** operation. Git compares three versions of each file:

| Name | What it is | Index stage |
|---|---|---|
| **base** | the common ancestor (`git merge-base A B`) | `:1:` |
| **ours** | the branch you are on (`HEAD`) | `:2:` |
| **theirs** | the branch you are merging in | `:3:` |

If only one side changed a hunk relative to base, Git takes that side automatically. If **both**
sides changed the same hunk differently, you get a conflict. Git writes markers into the file and
keeps all three versions in the index, so you can always look at them.

With `merge.conflictStyle diff3`, a conflict looks like this:

```text
<<<<<<< HEAD
Lead: Ravi              ← ours
||||||| 1a2b3c4
Lead: TBD               ← base: what it was before either change
=======
Lead: Asha              ← theirs
>>>>>>> feature/lead
```

The **base** section is what makes a conflict understandable. Without it you only see two answers.
With it you can tell what each side *intended* to change.

## Do it

```bash
mkdir -p $SB/ex01-handmade && cd $SB/ex01-handmade
git init
printf '# Team\n\nLead: TBD\nRepo: cce5051\n' > team.md
git add team.md && git commit -m "Add team file"

git switch -c feature/lead
sed -i 's/^Lead: TBD$/Lead: Asha/' team.md
git commit -am "Set lead to Asha"

git switch main
sed -i 's/^Lead: TBD$/Lead: Ravi/' team.md
git commit -am "Set lead to Ravi"

git lg
git merge feature/lead          # CONFLICT
```

Now **investigate before you fix anything**:

```bash
git status                       # "both modified"
cat team.md                      # the diff3 markers
git diff                         # combined diff: two columns of +/- (ours, theirs)
git log --merge --oneline        # only the commits that touch the conflicting paths
git show :1:team.md              # base
git show :2:team.md              # ours
git show :3:team.md              # theirs
```

Back out and confirm that nothing was damaged:

```bash
git merge --abort
git status && git lg             # exactly as before the merge
```

Merge again, and this time **resolve** it. Neither side is fully right: the team agreed on
`Lead: Asha (co-lead: Ravi)`. Edit `team.md` so it contains that line and no markers, then:

```bash
git add team.md                  # "add" = mark as resolved
git commit                       # accept the default merge message
git lg
```

??? question "Quick quiz: what would `git checkout --theirs team.md` have done?"
    It would replace the working copy with stage `:3:`, the feature/lead version, discarding
    ours entirely. That's fine when one side is clearly right. In this exercise it would have
    lost information.

## Check

```bash
cd $LAB && ./scripts/check.sh ex01
```

!!! abstract "Record in LAB01-SUMMARY.md"
    - The conflicted `team.md` **with diff3 markers**, pasted as a code block.
    - Explain in 2–3 sentences what the base / ours / theirs sections each represent here.
    - What `git merge --abort` restored, and why it was safe.
