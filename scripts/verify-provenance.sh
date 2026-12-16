#!/usr/bin/env bash
# Copyright 2026 Cloudsmith Ltd
set -euo pipefail

# The local reusable signer and the source must both come from this revision.
test -s dist/orb.yml
gh attestation verify dist/orb.yml --bundle proof/attestation.json \
  --repo "$GITHUB_REPOSITORY" --deny-self-hosted-runners \
  --signer-workflow "$GITHUB_REPOSITORY/.github/workflows/provenance.yml" \
  --signer-digest "$GITHUB_SHA" --source-digest "$GITHUB_SHA" --source-ref "$GITHUB_REF"
