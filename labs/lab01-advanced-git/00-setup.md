# 0 · Setup

**Time:** 10 min · **Goal:** your submission repo is cloned, Git is configured, and the practice sandbox is built.

## 0.1 Create your repository from the template

1. Open **<https://github.com/cce5051-2026-lab/cce5051-lab01-template>**.
2. Click **Use this template → Create a new repository**.
3. Owner: **your own account**. Repository name: **`cce5051-lab01-<your-id>`**, where `<your-id>` is
   your registration / roll number, e.g. `cce5051-lab01-250911042`.
4. Visibility: **Public**. Click **Create repository**.

!!! note "Why a template and not a fork?"
    A fork stays linked to the original repository, so pull requests you open can easily land on
    the template by mistake. A repository created from a template is fully yours and has its own
    history.

## 0.2 Create a short-lived access token

The lab machines are shared, so use a **fine-grained personal access token** that can only touch
this one repository and expires soon.

1. GitHub → your avatar → **Settings → Developer settings → Personal access tokens → Fine-grained tokens → Generate new token**.
2. Expiration: **7 days**. Repository access: **Only select repositories →** `cce5051-lab01-<your-id>`.
3. Permissions → Repository permissions → **Contents: Read and write**.
4. Generate it and keep the page open. You will paste the token once, as the "password".

## 0.3 Configure Git for this session

```bash
git --version                                   # the lab is written for 2.34 or newer

git config --global user.name  "Your Name"
git config --global user.email "you@example.com"  # the email you use on GitHub
git config --global init.defaultBranch main
git config --global merge.conflictStyle diff3   # show the common ancestor in conflicts
git config --global core.editor nano            # or vim, if you prefer
git config --global alias.lg "log --oneline --graph --all --decorate"

# keep the token in memory only, for 3 hours. Nothing is written to disk.
git config --global credential.helper 'cache --timeout=10800'
```

!!! tip "If your Git is 2.35 or newer"
    `git config --global merge.conflictStyle zdiff3` is a slightly tidier version of `diff3`.
    Either works for this lab.

From now on, `git lg` draws the whole commit graph. **Use it constantly.**

## 0.4 Clone your repository and build the sandbox

```bash
cd ~
git clone https://github.com/<your-github-username>/cce5051-lab01-<your-id>.git
cd cce5051-lab01-<your-id>
```

When asked, enter your GitHub username and paste the **token** as the password.

Now build the practice scenarios:

```bash
./scripts/setup-scenarios.sh
```

```text
  built ex02
  ...
  built ex09

Sandbox ready: /home/<you>/cce5051-lab01-sandbox
```

The sandbox is a folder **outside** your submission repo, full of small Git repositories that
have been put into specific states for you to work on. It lives outside because a Git repository nested
inside another one causes trouble.

```text
~/
├── cce5051-lab01-<your-id>/     ← your submission repo (summary, evidence, scripts)
└── cce5051-lab01-sandbox/       ← practice repos for exercises 1–9
    ├── ex02-multi-conflict/
    ├── ex03-rebase-conflicts/
    ├── ...
    └── ex09-agents-hub/
```

The rest of this lab uses two shell variables. Set them in every new terminal:

```bash
export LAB=~/cce5051-lab01-<your-id>
export SB=~/cce5051-lab01-sandbox
```

## 0.5 Start your summary

Open `$LAB/LAB01-SUMMARY.md` and fill in the header: your name, ID, repository URL and the
output of `git --version`. Every exercise page ends with a **Record** box that says what to add.

Commit early and often:

```bash
cd $LAB
git add LAB01-SUMMARY.md
git commit -m "Start lab 01 summary"
git push
```
