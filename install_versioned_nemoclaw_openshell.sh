#!/usr/bin/env bash
# Install the OpenShell/NemoClaw revisions this dashboard is validated against.

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# NemoClaw v0.0.147 (2026-12-07, discussion #15129) + OpenShell 0.0.116 + OpenClaw 2026.10.5.
# v0.0.147 is pin-only on versions: blueprint OpenShell min==max 0.0.116, OpenClaw 2026.10.5,
# Hermes v2026.9.14 (0.21.3) and node 24.22.1 unchanged; the root Dockerfiles are byte-identical to
# v0.0.146, so our apt unpins still match. It fixes Hermes sandbox builds: v0.0.146 pinned a Hermes
# base image (hermes-sandbox-base@sha256:fd4c0faf) with libssl3t64 3.5.7, which its own security
# check rejects, so it built or reused a local base instead. v0.0.147 pins sha256:9d47398a
# (libssl3t64/openssl 3.5.10, amd64 + arm64; checked on Oracle arm64 2026-12-07). The v0.0.146
# live-box traps below still apply to an in-place upgrade.
# Earlier notes (v0.0.146):
# NemoClaw v0.0.146 (2026-12-05, discussion #15103) + OpenShell 0.0.116 + OpenClaw 2026.10.5.
# v0.0.146 is pin-only on versions (skipping v0.0.145): blueprint OpenShell min==max 0.0.116,
# OpenClaw 2026.10.5, Hermes v2026.9.14 (0.21.3) and the node 24.22.1 base are unchanged. Debian
# security pins moved (OpenSSL 3.5.7 -> 3.5.10 from trixie-security, libc6 +deb13u5,
# ca-certificates +deb13u1, xz-utils +deb13u2, zlib1g-dev +deb13u1; vim-tiny now from the snapshot)
# and all resolved 2026-12-06. LIVE-BOX TRAPS: `upgrade-sandboxes --auto` (run by install.sh) rebuilds
# sandboxes whose registry nemoclawVersion differs from this CLI's (it reports 0.0.0: the tag is
# fetched without tags) and OpenClaw sandboxes still on 2026.9.2. The installer also refuses an nvm
# node tree owned by uid 1000 ("Unsafe npm executable directory"). Fresh deploys hit neither. See
# docs/runbooks/nemoclaw-version-bumps.md (v0.0.146) before upgrading a box with live agents.
# Earlier notes (v0.0.144):
# NemoClaw v0.0.144 (2026-11-13, discussion #14460) + OpenShell 0.0.116 + OpenClaw 2026.10.5.
# v0.0.144 is the first tag since v0.0.131 to move OpenClaw: 2026.9.2 -> 2026.10.5 (the 2026.10.x
# pin we waited for after the 2026-10-19 in-sandbox cutover failed). OpenShell min==max 0.0.116,
# Hermes v2026.9.14 (0.21.3) and the node 24.22.1 base are unchanged. libevent/jq/Vim .debs now come
# from the official Debian pool instead of snapshot.debian.org (Expat stays on a snapshot). Existing
# OpenClaw sandboxes keep their 2026.9.2 image until rebuilt. Rebuild now rejects an invalid
# NEMOCLAW_MCP_TOOLS_LIST_TIMEOUT_MS (integer 1500-10000, or unset) before backup.
# Earlier notes (v0.0.141):
# NemoClaw v0.0.141 (2026-11-03, discussion #14165) + OpenShell 0.0.116 + OpenClaw 2026.9.2.
# v0.0.141 is tag-only on versions (blueprint OpenShell min==max 0.0.116, OpenClaw 2026.9.2,
# Hermes v2026.9.14, node base 24.22.1 unchanged; blueprint min_openclaw_version 2026.3.11 ->
# 2026.9.2). Stale-rebuild restore refused while the original sandbox survives, auxiliary
# agent forwards bound to loopback, npm dependency remediation (undici patch), Hermes
# switchyard routing (opt-in). Telemetry now defaults to the PRODUCTION receiver; manidae
# templates already export NEMOCLAW_DISABLE_TELEMETRY=1.
# Earlier notes (v0.0.140):
# NemoClaw v0.0.140 (2026-10-30, discussion #14005) + OpenShell 0.0.116 + OpenClaw 2026.9.2.
# v0.0.140 (covers v0.0.139) is tag-only on versions (blueprint OpenShell min==max 0.0.116,
# OpenClaw 2026.9.2, Hermes v2026.9.14): node base 24.18.1 -> 24.22.1, clearer installer
# failure reporting, backup capture retries a still-booting sandbox, NEMOCLAW_CPU/RAM validation.
# Earlier notes (v0.0.138):
# NemoClaw v0.0.138 (2026-10-22, discussion #13641) + OpenShell 0.0.116 + OpenClaw 2026.9.2.
# v0.0.138 is tag-only on versions (blueprint OpenShell min==max 0.0.116, OpenClaw 2026.9.2,
# Hermes v2026.9.14): verified Ollama installer, secrets excluded from build contexts, a new
# Hermes managed base image digest, onboarding cancel/resume fixes.
# Earlier notes (v0.0.137):
# NemoClaw v0.0.137 (2026-10-21, discussion #13587) + OpenShell 0.0.116 + OpenClaw 2026.9.2.
# v0.0.137 is tag-only on versions again (blueprint OpenShell min==max 0.0.116, OpenClaw
# still 2026.9.2, Hermes v2026.9.14/0.21.3): managed-image security packages, a 64-char skill
# name limit and onboarding fixes. Existing sandboxes keep their images until rebuilt.
# Earlier notes (v0.0.136):
# v0.0.136 is tag-only on versions (blueprint OpenShell min==max 0.0.116,
# OpenClaw STILL 2026.9.2 -- not the 2026.10.x pin we're waiting for --
# Hermes 0.21.3). No apt pin changes; its Dockerfile changes only regroup
# COPYs and its install.sh changes are DGX Station only. What can affect us:
#   - #13494: installer and CLI send anonymous completion telemetry to NVIDIA's
#     TEST receiver by default; NEMOCLAW_DISABLE_TELEMETRY=1 opts out.
#   - #13201/#13293/#13447: fresh custom hosted endpoints and local
#     Ollama/vLLM/llama.cpp OpenClaw routes become sandbox-attached providers;
#     OpenClaw health probes go to the recorded native provider. Existing
#     shared-route sandboxes keep their route.
#   - #13371: hosted nemotron-3.5-super-vl gets text+image input for OpenClaw.
#   - #13198: OpenClaw rebuilds keep the recorded dashboard origin.
#   - #13481: Model Router waits for the gateway before a native restart.
# Carried over from v0.0.135:
# v0.0.135 was tag-only on versions (blueprint OpenShell min==max 0.0.116,
# OpenClaw 2026.9.2, Hermes 0.21.3). Its Dockerfile changes are only the
# Debian curl pin deb13u5 -> deb13u7 (#13158), which the curl unpin below
# already covers; its install.sh changes are DGX Station only. What can
# affect us:
#   - #13064 / #13050: OpenClaw stores the attached provider's scoped
#     credential reference when switching hosted routes and refreshes it on
#     rebuild, so a switched route survives a gateway restart. Scoped handles
#     look like openshell:resolve:env:v<n>_NVIDIA_INFERENCE_API_KEY, which
#     scripts/hermes-remote/launch.sh's handle pattern already accepts.
#   - #13051: a failed pre-delete backup during recreate leaves the original
#     sandbox registered and connectable.
#   - #13102: Hermes managed-tool gateways get their own provider profile.
#   - #13189: direct creates warn (not fail) on an unconfirmed provider profile.
#   - #13199: log / failed-exec checks may switch on OpenShell OCSF audit
#     logging; NEMOCLAW_NO_AUTO_AUDIT_LOGS=1 leaves it alone.
#   - #13271: OpenClaw named-agent list changes apply to a live gateway.
# Carried over from v0.0.134:
# v0.0.134 was tag-only on versions (blueprint OpenShell min==max 0.0.116,
# OpenClaw 2026.9.2, Hermes 0.21.3; no OpenClaw/Hermes/base Dockerfile
# changes — the "OpenShell 0.1.2" in its notes is a CI trust record only).
# What can affect us:
#   - #13035 / #13077: generated and custom Dockerfiles are built in the local
#     engine and verified BEFORE sandbox creation; a failed build/verify now
#     stops the create instead of surfacing later.
#   - #12947: provider setup re-checks the stored gateway profile after the
#     runtime identity import (a mismatch now warns).
#   - #13107: a paired OpenClaw CLI device may request write scope after probe
#     activity (scope upgrades, cf. isc.py's self-approve).
#   - #13048: `lsof` mount warnings no longer mark a free port as owned.
#   - #13049: Hermes backups keep a sanitized config even when it grows.
#   - #12870: sandbox downloads refuse symlinked destination parents.
# Carried over from v0.0.133, which extended v0.0.132's routing change:
#   - #12886: OpenAI, Anthropic, Gemini, OpenRouter and Hermes Provider
#     selections also become sandbox-attached providers that call the vendor
#     endpoint directly (handles in OPENAI_API_KEY / ANTHROPIC_API_KEY /
#     GEMINI_API_KEY / OPENROUTER_API_KEY). scripts/hermes-remote/launch.sh
#     forwards those handles too. Custom / Ollama / PII-router routes still use
#     inference.local.
#   - #12934: fixes an OpenClaw sandbox switched to native NVIDIA not completing
#     a turn (stale credential handle).
#   - #12983: `policy remove` readback tolerates provider-composed entries.
#   - #12800 / #12839: gateway recovery keeps the last verified binding per
#     port; a blocked sandbox name is released once verified absent.
# Carried over from v0.0.132, which changed inference routing for NEW sandboxes:
#   - #12562: NVIDIA-Endpoints sandboxes get a sandbox-attached OpenShell
#     provider (`nemoclaw-nvidia-prod-v1`) and call integrate.api.nvidia.com
#     DIRECTLY; they no longer use inference.local. In-sandbox config carries a
#     non-secret handle (`${NVIDIA_INFERENCE_API_KEY}` -> openshell:resolve:env:…)
#     that the sandbox proxy swaps for the key. Consequences for this repo:
#       * scripts/hermes-remote/launch.sh passes that handle to its dashboard.
#       * The gateway-level Inference panel (`openshell inference set`) does
#         not move such a sandbox; use the per-sandbox switch (`nemoclaw
#         inference set`). app/lib/sandboxInferenceApply.ts still writes an
#         inference.local route for an OpenClaw sandbox switched to nvidia-prod
#         from the UI — re-verify that path on a v0.0.132 box before relying on it.
#       * Custom / Ollama / PII-router routes are unchanged (still inference.local).
#   - #12762: source-installed rebuilds use the installed image catalog (fixes
#     the "managed image catalog v0.1.0 404" seen on `rebuild` / `channels add`).
#   - #12801: rebuild checks host API keys first and keeps the old sandbox if
#     a key is invalid.
# v0.0.131 notes (still true):
# #12340 rebuilds now carry the complete native agent home + workspace across.
# NemoClaw's DEFAULT_CLOUD_MODEL is still the retired nemotron-3-super, so
# deployments must keep setting NEMOCLAW_MODEL (manidae-cloud does).
# OpenShell floor unchanged (blueprint min==max==0.0.116). v0.0.130 contains
# PR #12237, the fix for #12254 (legacy auth-profiles.json broke OpenClaw
# 2026.9.x chat), so the controller's temporary shim for it was removed.
# v0.0.130 #12120 also returns openclaw.json ownership to OpenClaw (NemoClaw's
# config guard/integrity hashes are gone); controller MCP/inference writes use
# `openclaw config patch --stdin` (app/lib/openClawNativeConfig.ts).
#
# NOTE for in-place upgrades: the OpenShell .deb ships ONLY /usr/bin/openshell
# and /usr/bin/openshell-gateway. /usr/bin/openshell-sandbox is installed
# separately by NemoClaw's scripts/install-openshell.sh, and that script
# refuses to run while the three disagree ("The selected OpenShell sandbox
# does not match the active CLI build"). Fetch the matching
# openshell-sandbox-<arch>-unknown-linux-musl.tar.gz from the OpenShell
# release and install it, then re-run the script. Fresh provisioning is
# unaffected — onboarding installs the coherent set itself.
#
# NOTE for LIVE boxes with existing sandboxes (learned 2026-10-09, see
# docs/runbooks/live-openshell-bump-with-agent-upgrade.md):
#   - Run scripts/upgrade/preflight.sh first. It is read-only.
#   - v0.0.131's backup (#12340) REFUSES sandbox state containing token-shaped
#     text and CANNOT restore backups taken by older versions, so this pin can
#     install fresh but cannot carry a pre-existing sandbox across an OpenShell
#     bump. v0.0.130 can (same OpenShell/OpenClaw/Hermes) — but stock v0.0.130
#     can no longer BUILD OpenClaw images: its in-build `npm audit` now blocks
#     on advisories published after the tag was cut. v0.0.131 carries that fix
#     (agents/openclaw/mcporter-runtime lock). Do not "downgrade the pin to
#     v0.0.130" for fresh installs.
#   - The Dockerfile unpin below makes Dockerfile.base git-dirty, and NemoClaw
#     only pulls the published ghcr.io/nvidia/nemoclaw/*sandbox-base:<tag>
#     image for a clean checkout — so every box builds its base image locally
#     and is exposed to that audit gate and to Debian index drift alike.
OPENSHELL_VERSION="${OPENSHELL_VERSION:-v0.0.116}"
OPENSHELL_INSTALL_URL="${OPENSHELL_INSTALL_URL:-https://raw.githubusercontent.com/NVIDIA/OpenShell/main/install.sh}"
# NemoClaw is pinned to TAG v0.0.147. The NemoClaw ref and OPENCLAW_VERSION
# must agree: Dockerfile.base carries a per-version OpenClaw integrity hash
# (plain npm tarball sha512s), so a version with no ARG entry fails the build.
# Pin a SHA only as a last resort, never the bare `main` upstream tracks (see
# the v0.0.88 float outage in docs/runbooks/nemoclaw-version-bumps.md).
NEMOCLAW_INSTALL_REF="${NEMOCLAW_INSTALL_REF:-${NEMOCLAW_INSTALL_TAG:-v0.0.147}}"
NEMOCLAW_SOURCE_URL="${NEMOCLAW_SOURCE_URL:-https://github.com/NVIDIA/NemoClaw.git}"
OPENCLAW_VERSION="${OPENCLAW_VERSION:-2026.10.5}"
NEMOCLAW_BASE_IMAGE="${NEMOCLAW_BASE_IMAGE:-ghcr.io/nvidia/nemoclaw/sandbox-base:latest}"
NEMOCLAW_ACCEPT_THIRD_PARTY_SOFTWARE="${NEMOCLAW_ACCEPT_THIRD_PARTY_SOFTWARE:-1}"
NEMOCLAW_NON_INTERACTIVE="${NEMOCLAW_NON_INTERACTIVE:-1}"
NEMOCLAW_EXPERIMENTAL="${NEMOCLAW_EXPERIMENTAL:-1}"
NEMOCLAW_PROVIDER="${NEMOCLAW_PROVIDER:-vllm}"

SKIP_OPENSHELL=0
SKIP_NEMOCLAW=0

usage() {
  cat <<EOF
Versioned OpenShell/NemoClaw installer

Usage:
  ./install_versioned_nemoclaw_openshell.sh [options]

Options:
  --nvidia-api-key KEY   Pass NVIDIA_INFERENCE_API_KEY (and legacy NVIDIA_API_KEY) to the NemoClaw installer
  --skip-openshell       Do not install OpenShell
  --skip-nemoclaw        Do not install NemoClaw
  --help                 Show this help

Defaults:
  OPENSHELL_VERSION=$OPENSHELL_VERSION
  NEMOCLAW_INSTALL_REF=$NEMOCLAW_INSTALL_REF
  OPENCLAW_VERSION=$OPENCLAW_VERSION
  NEMOCLAW_BASE_IMAGE=$NEMOCLAW_BASE_IMAGE
  NEMOCLAW_EXPERIMENTAL=$NEMOCLAW_EXPERIMENTAL
  NEMOCLAW_PROVIDER=$NEMOCLAW_PROVIDER

Environment overrides:
  OPENSHELL_VERSION
  OPENSHELL_INSTALL_URL
  NEMOCLAW_INSTALL_REF
  NEMOCLAW_INSTALL_TAG (legacy alias for NEMOCLAW_INSTALL_REF)
    In curl pipes, set this on bash or export it first. Example:
    curl -fsSL https://www.nvidia.com/nemoclaw.sh | NEMOCLAW_INSTALL_TAG=v0.0.56 bash
  NEMOCLAW_SOURCE_URL
  OPENCLAW_VERSION
  NEMOCLAW_BASE_IMAGE
  NEMOCLAW_ACCEPT_THIRD_PARTY_SOFTWARE
  NEMOCLAW_NON_INTERACTIVE
  NEMOCLAW_EXPERIMENTAL
  NEMOCLAW_PROVIDER
  OPENSHELL_GATEWAY_HOST
  OPENSHELL_GATEWAY_PORT
  OPENSHELL_GATEWAY_URL
  NVIDIA_INFERENCE_API_KEY
  NVIDIA_API_KEY (legacy alias)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --nvidia-api-key)
      [[ $# -ge 2 ]] || { echo -e "${RED}ERROR:${NC} --nvidia-api-key requires a value" >&2; exit 1; }
      export NVIDIA_INFERENCE_API_KEY="$2"
      export NVIDIA_API_KEY="${NVIDIA_API_KEY:-$2}"
      shift 2
      ;;
    --skip-openshell)
      SKIP_OPENSHELL=1
      shift
      ;;
    --skip-nemoclaw)
      SKIP_NEMOCLAW=1
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo -e "${RED}ERROR:${NC} Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

log() {
  echo -e "${GREEN}==>${NC} $*"
}

warn() {
  echo -e "${YELLOW}WARN:${NC} $*"
}

fail() {
  echo -e "${RED}ERROR:${NC} $*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || fail "$1 is required but was not found."
}

install_openshell() {
  require_command curl
  require_command sh
  log "Installing OpenShell $OPENSHELL_VERSION"
  curl -LsSf "$OPENSHELL_INSTALL_URL" | OPENSHELL_VERSION="$OPENSHELL_VERSION" sh

  # --- openshell-sandbox coherence guard (learned on the v0.0.88 bump) ---
  # The OpenShell .deb that install.sh lays down ships ONLY /usr/bin/openshell
  # and /usr/bin/openshell-gateway. /usr/bin/openshell-sandbox — the supervisor
  # / L7 router sideloaded into EVERY sandbox container — is installed
  # SEPARATELY, downstream, by nemoclaw's own scripts/install-openshell.sh
  # (invoked from `nemoclaw onboard` during install_nemoclaw below).
  #
  # On a live box that already carried an OLDER openshell-sandbox, the .deb
  # upgrade bumps CLI+gateway but leaves the sandbox binary STALE. NemoClaw's
  # coherence check then hard-fails onboarding with "The selected OpenShell
  # sandbox does not match the active CLI build" and refuses to auto-repair
  # (its stable channel ignores FORCE_INSTALL on that path). Remove the stale /
  # mismatched host binary here so the downstream onboarding takes its
  # "missing Docker-driver binaries -> reinstall pinned OpenShell" branch and
  # lays down a coherent, checksum-verified gateway+sandbox set. This is a
  # no-op on a fresh box (no openshell-sandbox yet) and only fires when the two
  # versions actually disagree — at which point no sandbox is safely running an
  # incoherent supervisor anyway.
  local _os_sbx _cli_ver _sbx_ver
  _os_sbx="$(command -v openshell-sandbox 2>/dev/null || true)"
  if [[ -n "$_os_sbx" ]] && command -v openshell >/dev/null 2>&1; then
    _cli_ver="$(openshell --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || true)"
    _sbx_ver="$(openshell-sandbox --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || true)"
    if [[ -n "$_cli_ver" && -n "$_sbx_ver" && "$_cli_ver" != "$_sbx_ver" ]]; then
      warn "openshell-sandbox $_sbx_ver != openshell CLI $_cli_ver — removing the stale supervisor so NemoClaw onboarding reinstalls a coherent $_cli_ver set (the .deb ships only CLI+gateway)."
      rm -f "$_os_sbx"
    fi
  fi
}

install_nemoclaw() {
  require_command sh
  require_command git
  require_command docker

  # NemoClaw >= v0.0.130 identifies the gateway-port listener with
  # `lsof -ti :<port> -sTCP:LISTEN`. Without lsof the scan is "incomplete" and
  # every rebuild / recover / upgrade preflight fails with "System readiness
  # could not confirm required capabilities: gateway.version.compatible,
  # gateway.port.uncontested". Minimal images (Oracle Cloud Ubuntu) do not
  # ship it — hit on the 2026-10-09 BYOVPS upgrade.
  if ! command -v lsof >/dev/null 2>&1; then
    if command -v apt-get >/dev/null 2>&1; then
      log "Installing lsof (required by NemoClaw's gateway-port probe)"
      DEBIAN_FRONTEND=noninteractive apt-get install -y -q lsof >/dev/null 2>&1 \
        || warn "Could not install lsof — install it manually before running NemoClaw rebuilds."
    else
      warn "lsof is not installed. NemoClaw rebuild/recover preflights need it."
    fi
  fi

  # A bare `sudo` shell has no XDG_RUNTIME_DIR, so `systemctl --user` cannot
  # reach root's user manager and NemoClaw's installer takes its "systemd user
  # manager is unavailable" branch — which can move the gateway off port 8080
  # and strand the controller. Give it the same view the controller unit has.
  if [[ -z "${XDG_RUNTIME_DIR:-}" && -S "/run/user/$(id -u)/bus" ]]; then
    export XDG_RUNTIME_DIR="/run/user/$(id -u)"
    export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=${XDG_RUNTIME_DIR}/bus}"
  fi

  # The source checkout must OUTLIVE this installer: when upstream
  # install.sh runs from a source checkout it installs the CLI with
  # `npm link`, making the global nemoclaw a symlink into that checkout.
  # The previous mktemp-plus-RETURN-trap workdir left a dangling global
  # CLI ("nemoclaw: command not found" / npm ls shows "nemoclaw@" with no
  # version) after every SUCCESSFUL run — the failure only got noticed
  # 2026-07-11 because aborted runs skip the RETURN trap and keep their
  # temp dir alive. Use a persistent checkout instead (fresh each run).
  local source_dir
  source_dir="${NEMOCLAW_SRC_DIR:-/opt/nemoclaw-src}"
  rm -rf "$source_dir"
  mkdir -p "$source_dir"

  log "Cloning NemoClaw $NEMOCLAW_INSTALL_REF"
  git init --quiet "$source_dir"
  git -C "$source_dir" remote add origin "$NEMOCLAW_SOURCE_URL"
  if ! git -C "$source_dir" fetch --quiet --depth 1 origin "$NEMOCLAW_INSTALL_REF"; then
    fail "Requested NemoClaw install ref '$NEMOCLAW_INSTALL_REF' is not available from $NEMOCLAW_SOURCE_URL. Check NEMOCLAW_INSTALL_REF/NEMOCLAW_INSTALL_TAG and try again."
  fi
  git -C "$source_dir" -c advice.detachedHead=false checkout --quiet --detach FETCH_HEAD
  [[ -n "$source_dir" && -f "$source_dir/install.sh" ]] || fail "Could not find NemoClaw install.sh in source checkout."

  # NemoClaw upstream Dockerfile/Dockerfile.base pin exact Debian package
  # versions (procps=2:4.0.4-9, e2fsprogs=1.47.2-3+b12, tmux=3.5a-3). Since
  # NemoClaw v0.0.74+ the base is node:22-trixie-slim (Debian 13), so the
  # pins are distro-correct — but Debian's live index drops superseded
  # point-release versions, so any security update upstream of us makes the
  # pinned `apt-get install` fail with exit 100, breaking every
  # `nemoclaw onboard` on a freshly-deployed VPS. Unpin them so apt picks
  # whatever's currently in trixie. Re-apply this whenever NemoClaw is
  # re-extracted; the in-tree Dockerfiles are version-controlled upstream
  # and our patch lives only in this installer.
  # Per-agent base images (agents/hermes, agents/langchain-deepagents-code)
  # carry the same pinned apt block as the top-level Dockerfiles, so patch
  # every Dockerfile* in the tree. curl joined the unpin list 2026-07-11:
  # Debian shipped 8.14.1-2+deb13u4 and dropped the pinned deb13u3 from the
  # trixie index, killing every deepagents/hermes/openclaw base-image build
  # with apt exit 100 ("Sandbox creation command failed" in the UI).
  # libssl-dev / openssh-server / zlib1g-dev / util-linux joined on the
  # v0.0.96->v0.0.108 bump (2026-08-14): all four are NEW live-index pins added
  # by NemoClaw's native-security-builder + runtime stages — the same
  # drift-exposed class. All four RESOLVED on the day of the bump, so these
  # unpins are pre-emptive, not a fix for an observed failure. Unpinning only
  # ever selects apt's Candidate (>= the pinned version), so there is no
  # downgrade or CVE-regression risk. NOTE the `openssh-server=` pattern
  # deliberately does NOT match `openssh-sftp-server=` (different literal),
  # which stays pinned — as do the SHA256-pinned snapshot .debs (expat/jq/Vim)
  # and the in-tree-built `+nemoclaw1` packages, none of which are index-resolved.
  # THE ONE INDEX-RESOLVED PIN WE DELIBERATELY LEAVE ALONE is
  # `libssl3t64=3.5.7-1~deb13u2` (new at v0.0.116, #10532). It is also frozen
  # into NemoClaw's security inventory — a `dpkg-query` assertion AND the
  # security-packages.txt byte-compare against
  # SANDBOX_BASE_SECURITY_PACKAGE_INVENTORY. Unpinning it would let apt pick a
  # newer OpenSSL and fail BOTH of those, turning a recoverable apt exit 100
  # into an unrecoverable one. If trixie ever supersedes it, the fix is a
  # NemoClaw tag bump, not a sed. (`libssl-dev` in the same apt block is NOT
  # inventory-verified, so its wildcard unpin above stays correct.)
  # e2fsprogs became a wildcard on the v0.0.144 bump (2026-11-16): the literal
  # `+b11` pattern had silently stopped matching when upstream moved to +b12
  # (#11634), so e2fsprogs was pinned again. It is not inventory-verified.
  while IFS= read -r _dockerfile; do
    sed -i.bak \
      -e 's/procps=2:4\.0\.4-9/procps/g' \
      -e 's/e2fsprogs=[^[:space:]\\]*/e2fsprogs/g' \
      -e 's/tmux=3\.5a-3/tmux/g' \
      -e 's/curl=[^[:space:]\\]*/curl/g' \
      -e 's/ripgrep=[^[:space:]\\]*/ripgrep/g' \
      -e 's/libssl-dev=[^[:space:]\\]*/libssl-dev/g' \
      -e 's/openssh-server=[^[:space:]\\]*/openssh-server/g' \
      -e 's/zlib1g-dev=[^[:space:]\\]*/zlib1g-dev/g' \
      -e 's/util-linux=[^[:space:]\\]*/util-linux/g' \
      "$_dockerfile" && rm -f "${_dockerfile}.bak"
  done < <(find "$source_dir" -name 'Dockerfile*' -not -path '*/node_modules/*' -type f)

  # REMOVED 2026-08-14 on the v0.0.96->v0.0.108 bump: the `npm ...
  # mcporter-runtime audit signatures` best-effort wrap. Upstream moved Sigstore
  # auditing OUT of the image builds entirely (discussion #8944), so the command
  # no longer appears in Dockerfile or Dockerfile.base and our sed had become a
  # silent no-op. This retires the Sigstore-TUF-403 failure class (fresh cloud
  # boxes failing base-image builds because tuf-repo-cdn.sigstore.dev returns
  # 403 to some Hetzner IP ranges) — see
  # memory/project_openclaw_build_audit_signatures_tuf_403.md. If a future tag
  # reintroduces an in-build `audit signatures`, restore the wrap from git
  # history (commit 6f366fc) rather than rewriting it. The parallel copy in
  # manidae-cloud startup_agentgateway.sh.j2 is removed in lockstep.

  # NemoClaw's sandbox state backup (src/lib/state/sandbox.ts) buffers the
  # whole SSH+tar stream in memory via spawnSync with a hard-coded
  # maxBuffer of 256 MiB. Any sandbox whose /sandbox/.<agent> state exceeds
  # that can NEVER be backed up (tar dies at exit 255 mid-stream), and the
  # failure is misreported as "in-sandbox SSH endpoint did not answer".
  # install.sh's strict pre-upgrade backup gate (hard-coded
  # NEMOCLAW_REQUIRE_ALL_SANDBOX_BACKUPS=1, skipped counts as failed) then
  # blocks the whole upgrade. Hit for real 2026-07-11 on the Oracle BYOVPS
  # (607 MiB of OpenClaw state). Raise the cap to 8 GiB before the CLI is
  # built. Remove when upstream streams backups to disk instead of memory.
  #
  # Why 8 GiB and not 2 GiB: OpenClaw agent state grows unbounded (the
  # gateway keeps per-session transcripts + attachments under
  # /sandbox/.openclaw). On the same Oracle box by 2026-07-24 that dir had
  # reached 1.8 GiB — already brushing the old 2 GiB cap, and the
  # rebuild-with-restore path buffers the tar TWICE (backup then restore).
  # 8 GiB clears both current agents (OpenClaw 1.8 GiB, Hermes .hermes
  # 351 MiB) with headroom for months of growth. The buffer is only
  # allocated as the tar streams, so oversizing it costs nothing until a
  # backup actually runs.
  _state_ts="$source_dir/src/lib/state/sandbox.ts"
  if [[ -f "$_state_ts" ]]; then
    sed -i.bak \
      -e 's/maxBuffer: 256 \* 1024 \* 1024/maxBuffer: 8192 * 1024 * 1024/g' \
      "$_state_ts" && rm -f "${_state_ts}.bak"
  fi

  if [[ -z "${NVIDIA_INFERENCE_API_KEY:-}" && -n "${NVIDIA_API_KEY:-}" ]]; then
    export NVIDIA_INFERENCE_API_KEY="$NVIDIA_API_KEY"
  elif [[ -z "${NVIDIA_API_KEY:-}" && -n "${NVIDIA_INFERENCE_API_KEY:-}" ]]; then
    export NVIDIA_API_KEY="$NVIDIA_INFERENCE_API_KEY"
  fi

  if [[ -z "${NVIDIA_INFERENCE_API_KEY:-}" ]]; then
    warn "NVIDIA_INFERENCE_API_KEY is not set. NemoClaw may require it for non-local provider setup."
  fi

  log "Installing NemoClaw $NEMOCLAW_INSTALL_REF"
  (
    cd "$source_dir"
    NEMOCLAW_INSTALL_REF="$NEMOCLAW_INSTALL_REF" \
      NEMOCLAW_INSTALL_TAG="$NEMOCLAW_INSTALL_REF" \
      NEMOCLAW_ACCEPT_THIRD_PARTY_SOFTWARE="$NEMOCLAW_ACCEPT_THIRD_PARTY_SOFTWARE" \
      NEMOCLAW_NON_INTERACTIVE="$NEMOCLAW_NON_INTERACTIVE" \
      NEMOCLAW_EXPERIMENTAL="$NEMOCLAW_EXPERIMENTAL" \
      NEMOCLAW_PROVIDER="$NEMOCLAW_PROVIDER" \
      NVIDIA_INFERENCE_API_KEY="${NVIDIA_INFERENCE_API_KEY:-}" \
      NVIDIA_API_KEY="${NVIDIA_API_KEY:-}" \
      ./install.sh
  )

  log "Building NemoClaw stock base image with OpenClaw $OPENCLAW_VERSION"
  docker build \
    -f "$source_dir/Dockerfile.base" \
    -t "$NEMOCLAW_BASE_IMAGE" \
    --build-arg "OPENCLAW_VERSION=$OPENCLAW_VERSION" \
    "$source_dir"
}

echo -e "${GREEN}=== Versioned OpenShell/NemoClaw Installer ===${NC}"
echo "OpenShell: $OPENSHELL_VERSION"
echo "NemoClaw:  $NEMOCLAW_INSTALL_REF"
echo "OpenClaw:  $OPENCLAW_VERSION"
echo "Base image: $NEMOCLAW_BASE_IMAGE"
echo "Provider:   $NEMOCLAW_PROVIDER (experimental=$NEMOCLAW_EXPERIMENTAL)"
echo ""

if [[ "$SKIP_OPENSHELL" -eq 0 ]]; then
  install_openshell
else
  warn "Skipping OpenShell install"
fi

if [[ "$SKIP_NEMOCLAW" -eq 0 ]]; then
  install_nemoclaw
else
  warn "Skipping NemoClaw install"
fi

echo ""
echo -e "${GREEN}=== Versioned Install Complete ===${NC}"
echo "Run ./install.sh afterward to install or refresh the dashboard."
