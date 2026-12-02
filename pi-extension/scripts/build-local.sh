#!/usr/bin/env bash
#
# Build the extension for a *local* `pi install`, e.g.
#
#   ./scripts/build-local.sh
#   pi install /media/storage/code/remote_pi/pi-extension    # once
#
# Why this exists instead of a bare `pnpm build`:
#
# The `@earendil-works/*` and `typebox` packages are host-provided. Pi maps them
# to its own copies at load time, but a physical copy in this package's
# `node_modules` shadows that mapping in compiled ESM, and this package builds
# against 0.79.x while the host runs 1.7.x. The result is duplicate TUI classes
# and a stale SettingsManager, with no error until something renders. Pi avoids
# this for npm-managed packages by suppressing peer installs; for a local path
# it does not, so the copies are pruned here after the build that needs them as
# types.
#
# Re-running `pnpm install` restores them. Re-run this script (not just
# `pnpm build`) before reloading a local install.

set -euo pipefail

cd "$(dirname "$0")/.."

# pnpm-workspace.yaml here is config-only (overrides, allowBuilds), which pnpm
# 10 accepts and pnpm 9 rejects with "packages field missing or empty". Fall
# back to a pinned 10 via npx rather than editing that file.
PNPM=pnpm
if [ "$(pnpm --version | cut -d. -f1)" -lt 10 ]; then
  PNPM="npx --yes pnpm@10"
fi

# Leave peer installs to the host; see the header.
[ -f .npmrc ] || printf 'auto-install-peers=false\n' > .npmrc

$PNPM install --prefer-offline
$PNPM run build

rm -rf node_modules/@earendil-works node_modules/typebox

echo "built dist/ and pruned host-provided packages from node_modules"
