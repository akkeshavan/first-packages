#!/usr/bin/env bash
# Publish a first-package release.
#
# Usage:
#   ./scripts/publish.sh <package-name> <version>
#   ./scripts/publish.sh first-sqlite 0.1.1
#
# What this does:
#   1. Validates you are on main with a clean tree
#   2. Updates the version in <package>/fir.json and packages.json
#   3. Commits the version bump
#   4. Pushes to main
#   5. Creates and pushes the release tag (e.g. first-sqlite-v0.1.1)
#      → This triggers the GitHub Actions release-package.yml workflow
#        which builds .fpkg bundles for all 4 platforms and creates
#        a GitHub Release automatically.
#
# Optional: build Mac binary locally first (skips CI for darwin-arm64):
#   ./scripts/publish.sh first-sqlite 0.1.1 --local-mac
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${REPO_DIR}"

usage() {
    echo "Usage: $0 <package> <version> [--local-mac]"
    echo "  Example: $0 first-sqlite 0.1.1"
    exit 1
}

[[ $# -ge 2 ]] || usage
PKG="$1"
VER="$2"
LOCAL_MAC=false
[[ "${3:-}" == "--local-mac" ]] && LOCAL_MAC=true

PKG_DIR="${REPO_DIR}/${PKG}"
TAG="${PKG}-v${VER}"

# ── Validate ──────────────────────────────────────────────────────────────────
if [[ ! -d "${PKG_DIR}" ]]; then
    echo "error: package directory not found: ${PKG_DIR}"
    exit 1
fi
if [[ ! -f "${PKG_DIR}/fir.json" ]]; then
    echo "error: no fir.json in ${PKG_DIR}"
    exit 1
fi

# Check clean working tree
if [[ -n "$(git status --porcelain)" ]]; then
    echo "error: working tree is dirty. Commit or stash changes first."
    git status --short
    exit 1
fi

# Check on main
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
if [[ "${BRANCH}" != "main" ]]; then
    echo "error: not on main (on '${BRANCH}'). Publish from main."
    exit 1
fi

# Check tag doesn't already exist
if git rev-parse "${TAG}" &>/dev/null; then
    echo "error: tag '${TAG}' already exists."
    exit 1
fi

echo "Publishing ${PKG} @ ${VER} ..."
echo ""

# ── Bump version in fir.json ──────────────────────────────────────────────────
echo "[1] Updating ${PKG}/fir.json ..."
# Use Python for reliable JSON editing
python3 - "${PKG_DIR}/fir.json" "${VER}" <<'PYEOF'
import sys, json
path, ver = sys.argv[1], sys.argv[2]
with open(path) as f:
    d = json.load(f)
d["version"] = ver
with open(path, "w") as f:
    json.dump(d, f, indent=2)
    f.write("\n")
print(f"  version → {ver}")
PYEOF

# ── Bump version in packages.json ─────────────────────────────────────────────
echo "[2] Updating packages.json ..."
python3 - "${REPO_DIR}/packages.json" "${PKG}" "${VER}" <<'PYEOF'
import sys, json
path, pkg, ver = sys.argv[1], sys.argv[2], sys.argv[3]
with open(path) as f:
    d = json.load(f)
if pkg in d.get("packages", {}):
    d["packages"][pkg]["version"] = ver
    with open(path, "w") as f:
        json.dump(d, f, indent=2)
        f.write("\n")
    print(f"  packages.json: {pkg} version → {ver}")
else:
    print(f"  warning: {pkg} not found in packages.json (skipped)")
PYEOF

# ── Optional: build Mac .fpkg locally ────────────────────────────────────────
if $LOCAL_MAC; then
    echo "[3] Building darwin-arm64 .fpkg locally ..."
    cd "${PKG_DIR}"
    fir publish --platform darwin-arm64
    echo "  created: $(ls *.fpkg)"
    cd "${REPO_DIR}"
fi

# ── Commit version bump ───────────────────────────────────────────────────────
echo "[${$LOCAL_MAC && echo 4 || echo 3}] Committing version bump ..."
git add "${PKG_DIR}/fir.json" "${REPO_DIR}/packages.json"
$LOCAL_MAC && git add "${PKG_DIR}"/*.fpkg 2>/dev/null || true
git commit -m "${PKG}: bump version to ${VER}"

# ── Tag and push ──────────────────────────────────────────────────────────────
echo "[4] Tagging ${TAG} ..."
git tag "${TAG}"

echo "[5] Pushing main + tag → triggering GitHub Actions ..."
git push origin main
git push origin "${TAG}"

echo ""
echo "✓ Tag '${TAG}' pushed."
echo ""
echo "GitHub Actions will now build .fpkg bundles for all 4 platforms"
echo "and create a GitHub Release automatically."
echo ""
echo "Watch CI progress:"
echo "  https://github.com/akkeshavan/first-packages/actions"
echo ""
echo "Release (once complete):"
echo "  https://github.com/akkeshavan/first-packages/releases/tag/${TAG}"
