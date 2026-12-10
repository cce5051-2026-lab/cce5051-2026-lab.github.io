# 6 · Check, submit and clean up

**Time:** 10 min · **Goal:** your repository is complete on GitHub, you have submitted it, and the lab
machine keeps nothing of yours.

## 6.1 Check everything

```bash
cd ~/cce5051-lab01-<your-id>
./scripts/check.sh all
```

The last line should read `33 passed, 0 failed`. The **Whole history** checks need everything
committed and pushed, and the **LAB01-SUMMARY.md** check lists any `TODO` still left. Fix what
fails, commit, push, and run it again.

!!! note "A FAIL is a hint, not a mark"
    Your instructor reads your repository, your commit history and your summary. A step you did
    correctly in your own way may still show `FAIL`: say so in the summary.

Paste the output of `./scripts/check.sh all` into step 6 of the summary. Run the check once more
after that commit, so the last check sees everything pushed:

```bash
git add LAB01-SUMMARY.md
git commit -m "docs(summary): add the self-check"
git push
./scripts/check.sh all
```

## 6.2 Submit

On GitHub, open `LAB01-SUMMARY.md` in your repository and read it through once: this is what your
instructor sees. Then submit the URL of your repository,
`https://github.com/<your-username>/cce5051-lab01-<your-id>`, through the channel your instructor
specifies. Your instructor may also ask you to show your history with `git lg` at your machine.

## 6.3 Clean up

The lab machine is shared. The clean-up script first checks that everything is on GitHub, then asks
before it deletes anything:

```bash
bash ~/cce5051-lab01-<your-id>/scripts/cleanup.sh
```

```text
Checking that everything is on GitHub ...
Everything is pushed.

This will delete:
  /home/<you>/cce5051-lab01-<your-id>
  /home/<you>/lab01-teammate
  the GitHub token Git keeps in memory, and your name and email in Git's global settings
Type yes to go on: yes
```

Last, on GitHub, go to **Settings → Developer settings → Personal access tokens → Fine-grained
tokens** and **delete** the `cce5051-lab01` token. Then sign out of GitHub in the browser.

- [ ] `./scripts/check.sh all` passed, and the summary is on GitHub.
- [ ] I submitted my repository URL.
- [ ] I ran `cleanup.sh`, deleted the token, and signed out of GitHub.
