#!/usr/bin/env bash
# CCE 5051 · DevOps Lab: install the lab tools into ~/.local/bin without sudo.
#
#   bash tools.sh           install anything missing or at the wrong version, then check
#   bash tools.sh --check   only check: print the tool table and the Docker check
#
# Safe to run again: a tool already at the right version is skipped.
# Every download except the AWS CLI is checked against the SHA-256 its project publishes.
set -euo pipefail

# ---- pinned versions (change here only) ------------------------------------
KUBECTL_VERSION=1.37.3
K3D_VERSION=5.9.0
HELM_VERSION=4.3.3
TERRAFORM_VERSION=1.17.3
AWSCLI_VERSION=2.43.4
TRIVY_VERSION=0.77.0
ARGOCD_VERSION=3.6.4
UV_VERSION=0.13.13
ANSIBLE_CORE_VERSION=2.22.1
ANSIBLE_PYTHON=3.13            # ansible-core 2.22 needs Python 3.13+; uv downloads it
DOCKER_MEMORY_MIN_GB=7         # Docker Desktop memory needed from Lab 05 on
# -----------------------------------------------------------------------------

BIN="$HOME/.local/bin"
OPT="$HOME/.local/share/cce5051"
MODE=install
[[ "${1:-}" == "--check" ]] && MODE=check

if [[ -t 1 ]]; then G=$'\e[32m'; Y=$'\e[33m'; R=$'\e[31m'; B=$'\e[1m'; N=$'\e[0m'; else G= Y= R= B= N=; fi
say()  { printf '%s\n' "$*"; }
ok()   { printf '%s✔%s %s\n' "$G" "$N" "$*"; }
warn() { printf '%s!%s %s\n' "$Y" "$N" "$*"; }
die()  { printf '%s✘ %s%s\n' "$R" "$*" "$N" >&2; exit 1; }

[[ "$(uname -s)" == Linux ]] || die "This script is for the Linux lab machines."
case "$(uname -m)" in
  x86_64)        ARCH=amd64; UV_ARCH=x86_64;  TRIVY_ARCH=64bit; AWS_ARCH=x86_64 ;;
  aarch64|arm64) ARCH=arm64; UV_ARCH=aarch64; TRIVY_ARCH=ARM64; AWS_ARCH=aarch64 ;;
  *) die "Unsupported CPU type: $(uname -m)" ;;
esac
for c in curl tar python3 sha256sum; do command -v "$c" >/dev/null || die "'$c' is missing. Ask the lab technician."; done

mkdir -p "$BIN" "$OPT"
ORIG_PATH=$PATH
export PATH="$BIN:$PATH"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

fetch() { curl -fsSL --retry 3 --connect-timeout 15 -o "$2" "$1"; }

# verify FILE SUMS_URL NAME: NAME is the file's name inside the checksum list
# (a list with a single bare hash is accepted too).
verify() {
  local file=$1 sums=$TMP/sums want
  fetch "$2" "$sums"
  want=$(awk -v n="$3" 'NF==1 {print $1; exit} { f=$2; sub(/^\*/,"",f); if (f==n || f ~ ("/" n "$")) {print $1; exit} }' "$sums")
  [[ -n "$want" ]] || die "No checksum for $3 in $2"
  echo "$want  $file" | sha256sum -c --quiet - >/dev/null 2>&1 || die "Checksum mismatch for $3. Download again later."
}

# unzip that keeps the executable bits (the lab machines may not have 'unzip')
pyunzip() {
  python3 - "$1" "$2" <<'PY'
import sys, zipfile, os
with zipfile.ZipFile(sys.argv[1]) as z:
    for i in z.infolist():
        p = z.extract(i, sys.argv[2])
        mode = (i.external_attr >> 16) & 0o777
        if mode: os.chmod(p, mode)
PY
}

# ---- tool table: name | wanted version | command that prints the version ----
TOOLS=(kubectl k3d helm terraform aws trivy argocd uv ansible)
want_of() {
  case $1 in
    kubectl) echo "$KUBECTL_VERSION" ;; k3d) echo "$K3D_VERSION" ;; helm) echo "$HELM_VERSION" ;;
    terraform) echo "$TERRAFORM_VERSION" ;; aws) echo "$AWSCLI_VERSION" ;; trivy) echo "$TRIVY_VERSION" ;;
    argocd) echo "$ARGOCD_VERSION" ;; uv) echo "$UV_VERSION" ;; ansible) echo "$ANSIBLE_CORE_VERSION" ;;
  esac
}
version_of() {
  local out
  case $1 in
    kubectl)   out=$("$BIN/kubectl" version --client 2>/dev/null) ;;
    k3d)       out=$("$BIN/k3d" version 2>/dev/null | head -1) ;;
    helm)      out=$("$BIN/helm" version --short 2>/dev/null) ;;
    terraform) out=$("$BIN/terraform" version 2>/dev/null | head -1) ;;
    aws)       out=$("$BIN/aws" --version 2>&1) ;;
    trivy)     out=$("$BIN/trivy" --version 2>/dev/null | head -1) ;;
    argocd)    out=$("$BIN/argocd" version --client --short 2>/dev/null) ;;
    uv)        out=$("$BIN/uv" --version 2>/dev/null) ;;
    ansible)   out=$("$BIN/ansible" --version 2>/dev/null | head -1) ;;
  esac || true
  grep -oE '[0-9]+\.[0-9]+\.[0-9]+' <<<"${out:-}" | head -1 || true
}
is_current() { [[ "$(version_of "$1")" == "$(want_of "$1")" ]]; }

# ---- installers ---------------------------------------------------------------
install_kubectl() {
  local u="https://dl.k8s.io/release/v$KUBECTL_VERSION/bin/linux/$ARCH/kubectl"
  fetch "$u" "$TMP/kubectl"; verify "$TMP/kubectl" "$u.sha256" kubectl
  install -m 0755 "$TMP/kubectl" "$BIN/kubectl"
}
install_k3d() {
  local base="https://github.com/k3d-io/k3d/releases/download/v$K3D_VERSION" f="k3d-linux-$ARCH"
  fetch "$base/$f" "$TMP/$f"; verify "$TMP/$f" "$base/checksums.txt" "$f"
  install -m 0755 "$TMP/$f" "$BIN/k3d"
}
install_helm() {
  local f="helm-v$HELM_VERSION-linux-$ARCH.tar.gz"
  fetch "https://get.helm.sh/$f" "$TMP/$f"; verify "$TMP/$f" "https://get.helm.sh/$f.sha256sum" "$f"
  tar -xzf "$TMP/$f" -C "$TMP"; install -m 0755 "$TMP/linux-$ARCH/helm" "$BIN/helm"
}
install_terraform() {
  local base="https://releases.hashicorp.com/terraform/$TERRAFORM_VERSION" f="terraform_${TERRAFORM_VERSION}_linux_$ARCH.zip"
  fetch "$base/$f" "$TMP/$f"; verify "$TMP/$f" "$base/terraform_${TERRAFORM_VERSION}_SHA256SUMS" "$f"
  mkdir -p "$TMP/tf"; pyunzip "$TMP/$f" "$TMP/tf"; install -m 0755 "$TMP/tf/terraform" "$BIN/terraform"
}
install_aws() {
  # AWS signs the CLI with PGP rather than publishing a SHA-256; the download is over HTTPS from AWS.
  local f="awscli-exe-linux-$AWS_ARCH-$AWSCLI_VERSION.zip"
  fetch "https://awscli.amazonaws.com/$f" "$TMP/$f"
  mkdir -p "$TMP/awscli"; pyunzip "$TMP/$f" "$TMP/awscli"
  "$TMP/awscli/aws/install" --install-dir "$OPT/aws-cli" --bin-dir "$BIN" --update >/dev/null
}
install_trivy() {
  local base="https://github.com/aquasecurity/trivy/releases/download/v$TRIVY_VERSION" f="trivy_${TRIVY_VERSION}_Linux-$TRIVY_ARCH.tar.gz"
  fetch "$base/$f" "$TMP/$f"; verify "$TMP/$f" "$base/trivy_${TRIVY_VERSION}_checksums.txt" "$f"
  mkdir -p "$TMP/trivy"; tar -xzf "$TMP/$f" -C "$TMP/trivy"; install -m 0755 "$TMP/trivy/trivy" "$BIN/trivy"
}
install_argocd() {
  local base="https://github.com/argoproj/argo-cd/releases/download/v$ARGOCD_VERSION" f="argocd-linux-$ARCH"
  fetch "$base/$f" "$TMP/$f"; verify "$TMP/$f" "$base/cli_checksums.txt" "$f"
  install -m 0755 "$TMP/$f" "$BIN/argocd"
}
install_uv() {
  local base="https://github.com/astral-sh/uv/releases/download/$UV_VERSION" d="uv-$UV_ARCH-unknown-linux-gnu"
  fetch "$base/$d.tar.gz" "$TMP/$d.tar.gz"; verify "$TMP/$d.tar.gz" "$base/$d.tar.gz.sha256" "$d.tar.gz"
  tar -xzf "$TMP/$d.tar.gz" -C "$TMP"; install -m 0755 "$TMP/$d/uv" "$TMP/$d/uvx" "$BIN/"
}
install_ansible() {
  # uv downloads its own Python 3.13, so the machine's Python version does not matter.
  UV_TOOL_BIN_DIR="$BIN" "$BIN/uv" tool install --force --quiet \
    --python "$ANSIBLE_PYTHON" "ansible-core==$ANSIBLE_CORE_VERSION"
}

# ---- install ----------------------------------------------------------------
if [[ $MODE == install ]]; then
  say "${B}Installing CCE 5051 lab tools into $BIN${N}  (this can take a few minutes the first time)"
  for t in "${TOOLS[@]}"; do
    if is_current "$t"; then ok "$t $(want_of "$t") already installed"; continue; fi
    printf '  installing %s %s ... ' "$t" "$(want_of "$t")"
    "install_$t"
    say "done"
  done

  # make ~/.local/bin available in new terminals
  if ! grep -qs 'CCE 5051 lab tools' "$HOME/.bashrc"; then
    printf '\n# CCE 5051 lab tools\ncase ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac\n' >> "$HOME/.bashrc"
  fi
  say ""
fi

# ---- check: tools -------------------------------------------------------------
say "${B}Tools${N}"
printf '  %-10s %-10s %-10s %s\n' TOOL WANTED FOUND STATUS
missing=0
for t in "${TOOLS[@]}"; do
  found=$(version_of "$t"); found=${found:--}
  if [[ "$found" == "$(want_of "$t")" ]]; then status="${G}ok${N}"; else status="${R}missing or wrong version${N}"; missing=$((missing+1)); fi
  printf '  %-10s %-10s %-10s %s\n' "$t" "$(want_of "$t")" "$found" "$status"
done
case ":$ORIG_PATH:" in
  *":$BIN:"*) ;;
  *) warn "$BIN is not on your PATH in this terminal. Run:  source ~/.bashrc" ;;
esac
say ""

# ---- check: Docker -------------------------------------------------------------
say "${B}Docker${N}"
docker_problem=0
if ! command -v docker >/dev/null; then
  warn "docker command not found. Is Docker Desktop installed on this machine?"; docker_problem=1
elif ! docker info >/dev/null 2>&1; then
  warn "Docker is not answering. Start Docker Desktop, wait until it says 'Engine running', then run this again."; docker_problem=1
else
  ctx=$(docker context show 2>/dev/null || echo unknown)
  ok "Docker is running (context: $ctx)"
  if docker context ls --format '{{.Name}}' 2>/dev/null | grep -qx desktop-linux && [[ "$ctx" != desktop-linux ]]; then
    warn "Docker Desktop is installed but the active context is '$ctx'. Use Docker Desktop for every lab:"
    say  "    docker context use desktop-linux"
  fi
  mem_bytes=$(docker info --format '{{.MemTotal}}' 2>/dev/null || echo 0)
  mem_gb=$(( mem_bytes / 1024 / 1024 / 1024 ))
  if (( mem_gb >= DOCKER_MEMORY_MIN_GB )); then
    ok "Docker has ${mem_gb} GB of memory"
  else
    warn "Docker has only ${mem_gb} GB of memory. From Lab 05 on you need about 8 GB:"
    say  "    Docker Desktop → Settings → Resources → Memory → 8 GB → Apply & restart"
    docker_problem=1
  fi
fi
say ""

if (( missing == 0 && docker_problem == 0 )); then
  ok "${B}All set.${N}"
elif (( missing > 0 )) && [[ $MODE == check ]]; then
  warn "$missing tool(s) missing. Run:  bash tools.sh"; exit 1
else
  warn "Fix the items marked ! above, then run:  bash tools.sh --check"; exit 1
fi
