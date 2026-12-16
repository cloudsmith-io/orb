#!/usr/bin/env bash
# Copyright 2026 Cloudsmith Ltd
set -euo pipefail

# This job uses the Linux Arm64 CircleCI CLI executor. Bootstrap a pinned
# verifier without handing the CircleCI publishing token to another service.
[[ "$CIRCLE_TAG" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
[[ "$CIRCLE_SHA1" =~ ^[0-9a-f]{40}$ ]]
tools=$(mktemp -d)
trap 'rm -rf "$tools"' EXIT
(
  cd "$tools"
  curl -fsSL https://github.com/cli/cli/releases/download/v2.107.0/gh_2.107.0_linux_arm64.tar.gz -o gh.tar.gz
  echo '2aa49071b5cc4665ae6f3af7d513f874fa9a648daf0aa4107f0630444ffbca1f  gh.tar.gz' | sha256sum -c -
  tar -xzf gh.tar.gz gh_2.107.0_linux_arm64/bin/gh
)
export PATH="$tools/gh_2.107.0_linux_arm64/bin:$PATH"
export GITHUB_REPOSITORY=cloudsmith-io/orb GITHUB_REF=refs/heads/master GITHUB_SHA="$CIRCLE_SHA1"
release="https://github.com/$GITHUB_REPOSITORY/releases/download/$CIRCLE_TAG"
mkdir -p dist proof
# release.sh pushes the tag before it uploads these assets, so wait for them.
fetch=(curl -fsSL --retry 20 --retry-delay 15 --retry-all-errors)
"${fetch[@]}" "$release/orb.yml" -o dist/orb.yml
"${fetch[@]}" "$release/attestation.json" -o proof/attestation.json
bash scripts/verify-provenance.sh
