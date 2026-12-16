# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [3.1.0] - 2026-12-16

### Added

- Sign SLSA build provenance for the packed production orb. The release includes `orb.yml` and the `attestation.json` bundle. See [Verify a production orb](README.md#verify-a-production-orb).

### Changed

- Change the default `cli-version` from `latest` to a pinned Cloudsmith CLI release. Set `cli-version: latest` to install the newest release.

## [3.0.0] - 2026-07-30

### Changed

- Install the standalone Cloudsmith CLI and authenticate with CLI-native OIDC.
