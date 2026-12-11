# CCE 5051 · DevOps Lab

Hands-on lab sessions for **CCE 5051 – DevOps Lab**. Each lab is self-contained and
designed to fit one **3-hour** lab session on the Linux lab machines.

The labs follow the order of the [CCE 5001 lessons](https://cce5051-2026-lab.github.io/cdc-5001/). From Lab 2 onward you work on the same small
**notes app**: a web frontend, a Python API and a PostgreSQL database. Each lab takes that app one
step further, from your laptop all the way to a monitored deployment in the cloud.

[Start Lab 01 →](lab01-git-in-practice/index.md){ .md-button .md-button--primary }
[Lesson pages](https://cce5051-2026-lab.github.io/cdc-5001/){ .md-button }
[Lab tools](setup-tools.md){ .md-button }

## Labs

| Lab | Topic | You will practise |
|---|---|---|
| [Lab 01](lab01-git-in-practice/index.md) | Git in practice | good commits and commit messages, a shared commit hook, branches, fixing a merge conflict, a pull request on GitHub, trunk-based vs GitFlow |
| Lab 02 | Code quality and CI | linting with ruff, unit and integration tests with pytest, GitHub Actions, commit message checks, GitHub secrets, secret scanning |
| Lab 03 | Containerising the app | Dockerfiles for all three parts of the app, multi-stage builds, image scanning with Trivy, publishing images to GitHub Container Registry |
| Lab 04 | Docker Compose | running the whole app with one command, volumes for data, separate networks for the frontend and the database |
| Lab 05 | Kubernetes basics | a local cluster with k3d, Deployments, Services, ConfigMaps, Secrets, health checks |
| Lab 06 | Kubernetes in practice | persistent storage, namespaces, resource limits, debugging a broken app, routing traffic with the Gateway API |
| Lab 07 | Helm | packaging the app as a chart, values, upgrades, rolling back a bad release |
| Lab 08 | GitOps with Argo CD | CI builds a new image and updates Git; Argo CD deploys it to the cluster |
| Lab 09 | Terraform on AWS | creating an EC2 server and an S3 bucket from code, variables, plan, apply, destroy |
| Lab 10 | Ansible and cloud deployment | configuring an EC2 server with k3s using Ansible, deploying the app to it with Argo CD |
| Lab 11 | Observability | metrics with Prometheus, dashboards in Grafana, an alert, logs with Loki |
| Lab 12 | Capstone | taking a fresh app from repo to a monitored deploy, end to end |

Each lab gets a link here when it is published.

## Lessons

The matching lecture course is **CCE 5001 · DevOps for Cloud**. Each lesson page has a hands-on
exercise, homework and a short quiz; the labs build on them.

- [Lessons 02 to 04 · Git](https://cce5051-2026-lab.github.io/cdc-5001/lessons/02.git-basics-commit-hooks.html): commits, commit hooks,
  branches, merge conflicts, pull requests and workflows, practised on a team project in Lab 01.
- [All lessons](https://cce5051-2026-lab.github.io/cdc-5001/)

## How every lab works

1. **Read** the lab pages in order. Each step explains the idea first, then gives the command and
   the output you should expect.
2. **Execute** every step on a lab machine. Don't just read the commands. The point is to see what
   happens.
3. **Check yourself.** Most labs include a `check.sh` script that tells you which steps are done.
   It is only there to help you; it does not give marks.
4. **Summarise** as you go in the Markdown summary file inside your own GitHub repository: the
   commands you ran, the key output, and *in your own words* what happened and why.
5. **Submit** the URL of that GitHub repository through the channel your instructor specifies.
   The repository, its summary file and its commit history are your proof of work. Your
   instructor may also ask you to show the running app at your machine.

Every lab starts with the **core steps**. Sections marked **If you finish early** are optional.

!!! info "What you need"
    - A GitHub account you can log in to from the lab machine
    - A terminal on a Linux lab machine with Git, Python 3 and Docker Desktop
    - A text editor you are comfortable with (`nano`, `vim`, VS Code, …)
    - **From Lab 02:** the lab tools, installed once with one script: see
      [Setting up the lab tools](setup-tools.md)
    - **From Lab 09:** your own AWS free-tier account, set up as homework before the lab. If you
      can't create one, pair up with a classmate who has one.

!!! warning "Shared lab machines"
    Lab machines are shared. Never leave a saved password, token or cloud key behind. Every lab
    ends with a **clean-up** step, so do it before you log out. Labs that use AWS also end by
    deleting everything you created, so nothing keeps costing money.
