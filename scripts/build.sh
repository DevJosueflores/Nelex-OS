#!/usr/bin/env bash
# Nelex OS image build: preflight + kickstart render + livemedia-creator.
# Safety: never publishes anything, refuses to overwrite output, and aborts
# in preflight when any requirement is missing. Build host must match the
# target release.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="$ROOT/kickstart/nelex-os.ks.tmpl"
OVERLAY="$ROOT/overlay"
BUILD_DIR="$ROOT/build"
OUT_DIR="$ROOT/out"
BOOT_ISO=""
BOOT_ISO_SHA256=""
ACCEPT_BRAVE_REPO=0
CHECK_ONLY=0
NO_VIRT=0
KERNEL_ARGS_OK=0
FAILURES=()

usage() {
  cat <<'EOF'
Usage:
  scripts/build.sh --check-only
  scripts/build.sh --boot-iso PATH --boot-iso-sha256 HASH --accept-brave-repo
  scripts/build.sh --no-virt --accept-brave-repo   # CI/container (root, lorax-lmc-novirt)

  --check-only          Run preflight and render the kickstart; do not build.
  --boot-iso PATH       Official x86_64 boot ISO for the target release.
  --boot-iso-sha256 H   Expected SHA256 from the official CHECKSUM.
  --accept-brave-repo   Acknowledge Brave comes from Brave's own RPM repo
                        and is redistributed in the ISO.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --check-only) CHECK_ONLY=1; shift ;;
    --no-virt) NO_VIRT=1; shift ;;
    --boot-iso) BOOT_ISO="${2:-}"; shift 2 ;;
    --boot-iso-sha256) BOOT_ISO_SHA256="${2:-}"; shift 2 ;;
    --accept-brave-repo) ACCEPT_BRAVE_REPO=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

fail() { FAILURES+=("$1"); echo "PREFLIGHT FAIL: $1" >&2; }
ok()   { echo "preflight ok: $1"; }

# --- Scaffold integrity -----------------------------------------------------
[ -f "$TEMPLATE" ] || fail "kickstart template missing: $TEMPLATE"
[ -d "$OVERLAY" ] || fail "overlay missing: $OVERLAY"
grep -q '__NELEX_OVERLAY_B64__' "$TEMPLATE" 2>/dev/null \
  || fail "template has no __NELEX_OVERLAY_B64__ placeholder"
if python3 "$ROOT/scripts/validate.py"; then
  ok "scaffold validation (scripts/validate.py)"
else
  fail "scaffold validation failed; run: python3 scripts/validate.py"
fi

# --- Render kickstart with embedded overlay (always, even in check-only) ----
mkdir -p "$BUILD_DIR"
RENDERED="$BUILD_DIR/nelex-os.ks"
OVERLAY_B64="$(tar -czf - -C "$OVERLAY" . | base64 -w 76)"
export NELEX_OVERLAY_B64="$OVERLAY_B64"
python3 - "$TEMPLATE" "$RENDERED" <<'PYEOF'
import os, sys
template, rendered = sys.argv[1], sys.argv[2]
text = open(template).read()
open(rendered, "w").write(
    text.replace("__NELEX_OVERLAY_B64__", os.environ["NELEX_OVERLAY_B64"], 1))
PYEOF
unset NELEX_OVERLAY_B64
if grep -q '__NELEX_OVERLAY_B64__' "$RENDERED"; then
  fail "rendered kickstart still contains the overlay placeholder"
else
  ok "kickstart rendered with embedded overlay: build/nelex-os.ks"
fi

# --- Build-host requirements ------------------------------------------------
if [ -r /etc/os-release ]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  if [ "${ID:-}" = "fedora" ] && [ "${VERSION_ID:-0}" -ge 45 ] 2>/dev/null; then
    ok "build host matches target release ${VERSION_ID}"
  else
    fail "build host must match target release 45+ (found: ${PRETTY_NAME:-unknown}); lorax must match the target release"
  fi
else
  fail "cannot read /etc/os-release to verify the build host"
fi

if command -v livemedia-creator >/dev/null 2>&1; then
  ok "livemedia-creator present ($(command -v livemedia-creator))"
  if livemedia-creator --help 2>&1 | grep -q -- '--kernel-args'; then
    KERNEL_ARGS_OK=1
    ok "livemedia-creator supports --kernel-args (silent live boot)"
  else
    echo "preflight warn: livemedia-creator lacks --kernel-args; relying on kickstart bootloader args + Plymouth theme for silent boot" >&2
  fi
else
  fail "livemedia-creator not found (install lorax + lorax-lmc-virt on the build host)"
fi

if [ "$NO_VIRT" -eq 1 ]; then
  [ "$(id -u)" -eq 0 ] && ok "running as root (--no-virt)" \
    || fail "--no-virt requires root"
else
  command -v qemu-system-x86_64 >/dev/null 2>&1 \
    && ok "qemu-system-x86_64 present (virtualized build)" \
    || fail "qemu-system-x86_64 not found (needed for the virtualized build)"
fi

FREE_GB="$(df -BG --output=avail "$ROOT" | tail -1 | tr -dc '0-9')"
if [ "${FREE_GB:-0}" -ge 25 ]; then
  ok "disk space: ${FREE_GB} GB free (>= 25 GB)"
else
  fail "disk space: ${FREE_GB:-?} GB free (< 25 GB required)"
fi

# --- Inputs for a real build --------------------------------------------------
if [ "$CHECK_ONLY" -eq 0 ]; then
  if [ "$NO_VIRT" -eq 0 ]; then
    [ -n "$BOOT_ISO" ] || fail "--boot-iso is required (official boot ISO for the target release)"
    [ -n "$BOOT_ISO_SHA256" ] || fail "--boot-iso-sha256 is required (from the official CHECKSUM)"
  fi
  if [ -n "$BOOT_ISO" ] && [ -f "$BOOT_ISO" ]; then
    ACTUAL="$(sha256sum "$BOOT_ISO" | awk '{print $1}')"
    if [ "$ACTUAL" = "$BOOT_ISO_SHA256" ]; then
      ok "boot ISO SHA256 matches the expected official hash"
    else
      fail "boot ISO SHA256 mismatch (got $ACTUAL)"
    fi
  elif [ -n "$BOOT_ISO" ]; then
    fail "boot ISO not found: $BOOT_ISO"
  fi
  [ "$ACCEPT_BRAVE_REPO" -eq 1 ] \
    || fail "Brave repo not acknowledged; pass --accept-brave-repo after the redistribution decision"
  if [ -e "$OUT_DIR" ] && [ -n "$(ls -A "$OUT_DIR" 2>/dev/null)" ]; then
    fail "output dir $OUT_DIR is not empty; refusing to overwrite a previous build"
  fi
fi

if [ "${#FAILURES[@]}" -gt 0 ]; then
  echo >&2
  echo "Preflight failed with ${#FAILURES[@]} problem(s). Nothing was built." >&2
  exit 1
fi

if [ "$CHECK_ONLY" -eq 1 ]; then
  echo "Check-only: preflight passed, kickstart rendered. No ISO built."
  exit 0
fi

# --- Build (compatible host only; publishes nothing) -------------------------
echo "Building Nelex OS live ISO with livemedia-creator..."
LMC_ARGS=(
  --make-iso
  --ks "$RENDERED"
  --resultdir "$OUT_DIR"
  --project "Nelex OS"
  --releasever 45
  --volid "NELEXOS45"
  --iso-name "NelexOS-45.0-x86_64.iso"
  --logfile "$BUILD_DIR/livemedia-creator.log"
)
if [ "$NO_VIRT" -eq 1 ]; then
  LMC_ARGS+=(--no-virt)
else
  LMC_ARGS+=(--iso "$BOOT_ISO")
fi
if [ "$KERNEL_ARGS_OK" -eq 1 ]; then
  LMC_ARGS+=(--kernel-args "quiet splash loglevel=3 systemd.show_status=false rd.udev.log_level=3 vt.global_cursor_default=0")
fi
livemedia-creator "${LMC_ARGS[@]}" 

if [ -f "$OUT_DIR/images/boot.iso" ]; then
  mv "$OUT_DIR/images/boot.iso" "$OUT_DIR/NelexOS-45.0-x86_64.iso"
fi
echo "Build finished. Artifacts in $OUT_DIR (not published)."
ls -lh "$OUT_DIR"
ISO="$(find "$OUT_DIR" -name '*.iso' | head -1)"
if [ -n "$ISO" ]; then
  SIZE_BYTES="$(stat -c %s "$ISO")"
  echo "ISO size: $SIZE_BYTES bytes (project ceiling: 2000000000)"
  if [ "$SIZE_BYTES" -gt 2000000000 ]; then
    echo "WARNING: ISO exceeds the 2 GB project ceiling; see docs/ARCHITECTURE.md section 5." >&2
  fi
  sha256sum "$ISO"
fi
