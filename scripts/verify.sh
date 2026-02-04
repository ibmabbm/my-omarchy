#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"

echo "== my-omarchy verify =="

echo
echo "==> Checking for tracked secret-ish paths..."
SECRETS_REGEX='(^|/)\.ssh/|(^|/)\.gnupg/|(^|/)\.aws/|(^|/)\.kube/|(^|/)\.pki/|(^|/)\.password-store/|(^|/)\.config/(gh|gcloud)/'
if git ls-files | grep -E "$SECRETS_REGEX" >/dev/null 2>&1; then
  echo "WARNING: some secret-ish paths are tracked:"
  git ls-files | grep -E "$SECRETS_REGEX"
else
  echo "OK: no obvious secret paths tracked."
fi

echo
echo "==> Checking for large tracked files (>2MB)..."
LARGE="$(git ls-files -z | xargs -0 -I{} bash -lc 'test -f "$1" && test $(stat -c%s "$1") -gt 2097152 && echo "$1"' _ {} || true)"
if [[ -n "${LARGE}" ]]; then
  echo "WARNING: large files tracked:"
  echo "$LARGE"
else
  echo "OK: no large tracked files."
fi

echo
echo "==> Checking symlinks in dotfiles/..."
BROKEN=0
OUTSIDE=0

while IFS= read -r -d '' L; do
  TARGET="$(readlink "$L" || true)"
  if [[ -z "$TARGET" ]]; then
    continue
  fi

  # Resolve where the symlink points
  # If absolute path: could be fine on your machine, but might not exist on new machines
  if [[ "$TARGET" = /* ]]; then
    if [[ ! -e "$TARGET" ]]; then
      echo "BROKEN (absolute target missing): $L -> $TARGET"
      BROKEN=$((BROKEN+1))
    else
      echo "WARN (absolute symlink; may not exist on new machine): $L -> $TARGET"
      OUTSIDE=$((OUTSIDE+1))
    fi
  else
    # Relative: check if it resolves to an existing path from the symlink's directory
    RESOLVED="$(cd "$(dirname "$L")" && realpath -m "$TARGET")"
    if [[ ! -e "$RESOLVED" ]]; then
      echo "BROKEN: $L -> $TARGET (resolves to $RESOLVED)"
      BROKEN=$((BROKEN+1))
    fi
  fi
done < <(find dotfiles -type l -print0)

echo
echo "Symlink summary: broken=$BROKEN, absolute_targets=$OUTSIDE"
if (( BROKEN > 0 )); then
  echo "Fix broken symlinks before relying on this repo."
  exit 1
fi

echo "OK: verify complete."
