# 2 · Multi-file conflicts

**Time:** 15 min · **Sandbox:** `$SB/ex02-multi-conflict` · **Check:** `./scripts/check.sh ex02`

Real conflicts span several files, and the right answer is often **neither side**.

## The scenario

Two teams branched from the same commit of a small inventory module:

- the **pricing team** added a percentage discount and has already landed it on `main`
- the **tax team** added sales tax on `feature/tax`

```bash
cd $SB/ex02-multi-conflict
git lg
git diff main...feature/tax      # three dots: what feature/tax changed since it branched
```

## Do it

Merge `feature/tax` into `main`:

```bash
git merge feature/tax
git status
git diff --name-only --diff-filter=U     # list only the unmerged files
```

Four files conflict. Resolve them according to the **team's decisions**:

| File | Decision |
|---|---|
| `inventory.py` | Keep **both** features: `total_value(items, discount_pct=0, tax_pct=0)`. Apply the **discount first, then tax**. |
| `config.ini` | Keep `currency = INR` from main, **and** `low_stock_threshold = 3` from the tax team. |
| `README.md` | Keep both the *Discounts* and the *Tax* sections. |
| `test_inventory.py` | Keep both tests, and **add** a test `test_discount_then_tax` asserting that `(100, 1)` with 10 % discount and 18 % tax gives `106.2`. |

None of these is a "take ours" or "take theirs". In `inventory.py` you have to write code that
neither side wrote. Use the **base** section of each conflict to see what each side changed.

Before you commit, prove the result works:

```bash
python3 test_inventory.py              # must print: OK - 4 tests passed
git grep -n -e '^<<<<<<<' -e '^>>>>>>>' || echo "no markers"
git add -A
git commit                             # keep the default "Merge branch 'feature/tax'" message
git lg
```

??? tip "Hint: resolving one file at a time"
    After you fix a file, `git add <file>` marks it resolved and removes it from the
    `--diff-filter=U` list. `git diff` without arguments then only shows what is still unresolved.

??? tip "Hint: a tool for the side-by-side view"
    `git mergetool --tool=vimdiff` (if you know vim) shows base / ours / theirs in panes. It is
    optional. Reading the diff3 markers is the skill this exercise practises.

??? warning "Common mistake"
    Taking one side of `config.ini` wholesale silently loses the other team's change. Git won't
    warn you, because once you `add` the file it's considered resolved. Only the tests and the
    check script will notice.

## Check

```bash
cd $LAB && ./scripts/check.sh ex02
```

!!! abstract "Record in LAB01-SUMMARY.md"
    - The `inventory.py` conflict hunk as Git showed it, and your final `total_value`.
    - Why a "side-picking" resolution would have been wrong for `config.ini`.
    - Output of `git lg` after the merge, and of `./scripts/check.sh ex02`.
