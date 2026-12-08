# Setting up the lab tools

From **Lab 02** on, the labs use command-line tools that are not installed on the lab machines.
One script installs all of them into your own home folder. You don't need `sudo`.

| Tool | What it is for | First used in |
|---|---|---|
| `uv` | runs Python projects and their tests | Lab 02 |
| `trivy` | scans container images for known security problems | Lab 03 |
| `k3d`, `kubectl` | a local Kubernetes cluster, and the command to talk to it | Lab 05 |
| `helm` | installs apps on Kubernetes as packages (charts) | Lab 07 |
| `argocd` | the command-line client for Argo CD | Lab 08 |
| `terraform`, `aws` | create cloud resources on AWS | Lab 09 |
| `ansible` | configures servers over SSH | Lab 10 |

## 1 · Download and run the script

```bash
cd ~
curl -fsSLO https://cce5051-2026-lab.github.io/tools.sh
less tools.sh          # look before you run: press q to quit
bash tools.sh
```

The first run downloads a few hundred MB and takes a few minutes. It checks the downloads against
the checksum its project publishes.

Expected output at the end:

```text
Tools
  TOOL       WANTED     FOUND      STATUS
  kubectl    1.37.3     1.37.3     ok
  k3d        5.9.0      5.9.0      ok
  ...
  ansible    2.22.1     2.22.1     ok

Docker
✔ Docker is running (context: desktop-linux)
✔ Docker has 7 GB of memory

✔ All set.
```

!!! tip "Run it again at the start of any lab"
    `bash tools.sh` is safe to run again. Tools that are already installed are skipped, so on a
    machine you used before it finishes in seconds. To only check, without installing anything,
    run `bash tools.sh --check`.

## 2 · Open a new terminal

The tools live in `~/.local/bin`. The script adds that folder to your `PATH`, but only **new**
terminals see the change. Open a new terminal, or run:

```bash
source ~/.bashrc
kubectl version --client
```

## If something goes wrong

| Message | What to do |
|---|---|
| `Docker is not answering` | Start Docker Desktop from the applications menu. Wait until it shows **Engine running**, then run `bash tools.sh --check`. |
| `the active context is 'default'` | Run `docker context use desktop-linux`, so every lab uses Docker Desktop. |
| `Docker has only N GB of memory` | Docker Desktop → **Settings → Resources → Memory** → 8 GB → **Apply & restart**. You need this from Lab 05 on. |
| `Checksum mismatch` | The download was broken. Run `bash tools.sh` again. If it keeps failing, tell your instructor. |
| `'curl' is missing` | The machine is missing a basic tool. Tell the lab technician. |
