#!/usr/bin/env bash
# Cloudflare Pages build command: bash scripts/cloudflare-build.sh
set -euo pipefail

# renovate: datasource=github-releases depName=jdx/mise
MISE_VERSION=v2026.12.13

release_url="https://github.com/jdx/mise/releases/download/$MISE_VERSION"
asset="mise-$MISE_VERSION-linux-x64"
mise_dir="$(mktemp -d)"
(
  cd "$mise_dir"
  curl -fsSLO "$release_url/$asset"
  curl -fsSL "$release_url/SHASUMS256.txt" | sha256sum -c --ignore-missing
  mv "$asset" mise
  chmod +x mise
)
export PATH="$mise_dir:$PATH"

# Use only the mise configuration in this repository.
empty_config="$(mktemp -d)/config.toml"
touch "$empty_config"
export MISE_GLOBAL_CONFIG_FILE="$empty_config"
export MISE_SYSTEM_CONFIG_FILE="$empty_config"
export MISE_CEILING_PATHS="$(dirname "$PWD")"

mise trust
mise install --locked

if [ "$CF_PAGES_BRANCH" = main ]; then
  mise exec -- zola build
else
  mise exec -- zola build --base-url "$CF_PAGES_URL"
fi
