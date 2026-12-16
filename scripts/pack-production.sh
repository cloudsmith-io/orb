#!/usr/bin/env bash
# Copyright 2026 Cloudsmith Ltd
set -euo pipefail

# Match the version used for the CircleCI integration tests.
tools=$(mktemp -d)
trap 'rm -rf "$tools"' EXIT
(
  cd "$tools"
  curl -fsSL https://github.com/CircleCI-Public/circleci-cli/releases/download/v1.23.0/circleci-cli_1.23.0_linux_amd64.tar.gz -o cli.tar.gz
  echo '263a30dec51382018aec019ea0a67a0cb5b6bc263a4a9589a4422461ccdd6e99  cli.tar.gz' | sha256sum -c -
  tar -xzf cli.tar.gz circleci
)
mkdir -p dist
"$tools/circleci" orb pack --skip-update-check src > dist/orb.yml
test -s dist/orb.yml
