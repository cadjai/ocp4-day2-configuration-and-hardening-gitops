#!/usr/bin/env bash
# Render every values-scenarios overlay to catch template/ownership regressions.
# Regenerates charts/*.tgz locally via helm dependency update (those archives are gitignored).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

helm dependency update >/dev/null
helm lint .

mapfile -t FILES < <(find values-scenarios -name '*.yaml' -type f | sort)
FILES+=("")  # default values

for f in "${FILES[@]}"; do
  if [[ -n "$f" ]]; then
    echo "==> helm template -f $f"
    helm template ci-release . -f "$f" >/dev/null
  else
    echo "==> helm template (defaults)"
    helm template ci-release . >/dev/null
  fi
done

echo "OK: ${#FILES[@]} renders succeeded"
