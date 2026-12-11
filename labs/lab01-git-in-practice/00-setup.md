# 0 · Setup

**Time:** 20 min · **Goal:** your own repository exists on GitHub and is cloned on the lab machine,
and Git is set up for this session.

## 0.1 Create your repository from the template

1. Sign in to GitHub and open **<https://github.com/cce5051-2026-lab/cce5051-lab01-template>**.
2. Click **Use this template → Create a new repository**.
3. Owner: **your own account**. Repository name: **`cce5051-lab01-<your-id>`**, where `<your-id>` is
   your registration number, for example `cce5051-lab01-250911042`.
4. Visibility: **Public**, so your neighbour can review your pull request in step 4. Click
   **Create repository**.

!!! note "Why a template and not a fork?"
    A fork stays linked to the original repository, so a pull request can land on the template by
    mistake. A repository made from a template is fully yours, with its own history.

## 0.2 Create a short-lived token

GitHub does not accept your account password for `git push`. The lab machines are shared, so make a
**fine-grained personal access token** that can touch only this one repository and expires soon.

1. On GitHub: your avatar → **Settings → Developer settings → Personal access tokens →
   Fine-grained tokens → Generate new token**.
2. Token name: `cce5051-lab01`. Expiration: **7 days**.
3. Repository access: **Only select repositories** → `cce5051-lab01-<your-id>`.
4. Permissions → **Contents: Read and write**.
5. Click **Generate token**. Keep the page open: you paste the token once, in 0.4.

!!! warning "Treat the token like a password"
    Never put it in a file, a commit or a chat message. If it leaks, delete it on the same page
    and make a new one.

## 0.3 Set Git up

Tell Git who you are. Every commit records this name and email. Use the email of your GitHub
account, so GitHub links the commits to you.

```bash
git --version                                     # 2.34 or newer
git config --global user.name  "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
```

Choose the editor Git opens when you run `git commit` without `-m`:

=== "VS Code"

    ```bash
    git config --global core.editor "code --wait"
    ```

    Write the message, save it (++ctrl+s++) and close the tab: the commit goes ahead.

=== "nano"

    ```bash
    git config --global core.editor nano
    ```

    Write the message, then ++ctrl+o++ ++enter++ to save and ++ctrl+x++ to quit.

Two settings that are new since the lessons:

```bash
git config --global pull.rebase false
git config --global credential.helper 'cache --timeout=10800'
```

- **`pull.rebase false`** tells `git pull` to **merge** when your branch and GitHub's have both
  moved on, as `git merge` did in [lesson 03](https://cce5051-2026-lab.github.io/cdc-5001/lessons/03.git-branching-pull-requests.html#b2). Without a setting, newer Git refuses such a pull with
  `fatal: Need to specify how to reconcile divergent branches`. You meet this case in step 3.
- **`credential.helper cache`** keeps your token **in memory only**, for 3 hours (10 800 seconds).
  Nothing is written to disk, which matters on a shared machine. The clean-up script in step 6
  removes it at once.

Last, a short name for the graph command you will use all the time:

```bash
git config --global alias.lg "log --oneline --graph --all"
git config --global --list
```

From now on, `git lg` draws every branch's history.

## 0.4 Clone your repository

```bash
cd ~
git clone https://github.com/<your-username>/cce5051-lab01-<your-id>.git
cd cce5051-lab01-<your-id>
```

Your repository is public, so the clone does not ask for a password. Git asks for the token the
first time you push, in step 1. Then check what you got:

```bash
ls                     # events.py  LAB01-SUMMARY.md  README.md  scripts
git log --oneline      # one commit: Initial commit
python3 events.py
```

```text
Campus events this week
Mon: Cloud club meetup
Wed: Placement talk
Fri: Hackathon kick-of
```

Open the folder in your editor, for example `code .`, and keep it open beside the terminal.

```bash
./scripts/check.sh setup
```

```text
== Setup
  [PASS] this folder is a Git repository with a GitHub remote named origin
  [PASS] user.name and user.email are set
  [PASS] git pull is set to merge (pull.rebase false)
```

## Record

At the top of `LAB01-SUMMARY.md`, fill in your name, ID, the repository URL and `git --version`.

- [ ] My repository `cce5051-lab01-<your-id>` exists on GitHub, and I have cloned it into `~`.
- [ ] `./scripts/check.sh setup` shows 3 PASS.
