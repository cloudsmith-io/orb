#!/usr/bin/env bash
set -euo pipefail

release_script="$(cd "$(dirname "$0")" && pwd)/release.sh"
test_root="$(mktemp -d)"
trap 'rm -rf "$test_root"' EXIT

git init -q --bare "$test_root/origin.git"
git init -q "$test_root/work"
cd "$test_root/work"
printf '## [3.1.0] - 2026-12-16\n' > CHANGELOG.md
git add CHANGELOG.md
git -c user.name=test -c user.email=test@example.com -c commit.gpgsign=false commit -q -m release
git -c tag.gpgsign=false tag v3.1.0
git remote add origin "$test_root/origin.git"
git push -q origin HEAD refs/tags/v3.1.0
GITHUB_SHA="$(git rev-parse HEAD)"
export GITHUB_SHA

mkdir "$test_root/bin"
cat > "$test_root/bin/gh" <<'EOF'
#!/usr/bin/env bash
echo "$*" >> "$GH_CALLS"
if [[ "$1 $2" == "release view" ]]; then
  [[ -f "$GH_RELEASE" ]] || exit 1
  if [[ "${4:-}" == --json ]]; then jq -r "$7" "$GH_RELEASE"; fi
fi
EOF
chmod +x "$test_root/bin/gh"
export PATH="$test_root/bin:$PATH" GH_CALLS="$test_root/calls" GH_RELEASE="$test_root/release.json"
assets='[{"name": "orb.yml"}, {"name": "attestation.json"}]'

# An interrupted gh release create leaves a draft, so delete it and create the release again.
echo "{\"isDraft\": true, \"assets\": $assets}" > "$GH_RELEASE"
bash "$release_script"
grep -qx 'release delete v3.1.0 --yes' "$GH_CALLS"
grep -q '^release create v3.1.0 ' "$GH_CALLS"

# A published release with both assets is complete.
rm "$GH_CALLS"
echo "{\"isDraft\": false, \"assets\": $assets}" > "$GH_RELEASE"
bash "$release_script"
if grep -q '^release \(create\|delete\)' "$GH_CALLS"; then exit 1; fi

echo "release tests passed"
