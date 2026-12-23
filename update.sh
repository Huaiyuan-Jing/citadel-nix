#!/usr/bin/env bash
# Point source.json at upstream's latest stable release.
# Run from the repository root: nix run .#update
set -euo pipefail

repo=everydaythingssoftware/citadel

if [ ! -f source.json ]; then
  echo "Run this from the repository root." >&2
  exit 1
fi

auth=()
if [ -n "${GITHUB_TOKEN:-}" ]; then
  auth=(--header "Authorization: Bearer $GITHUB_TOKEN")
fi

# "latest" excludes drafts and prereleases, which is how upstream marks nightlies.
release=$(curl --fail --silent --show-error --location "${auth[@]}" \
  "https://api.github.com/repos/$repo/releases/latest")

tag=$(jq --exit-status --raw-output .tag_name <<<"$release")
if [[ ! $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Unexpected release tag: $tag" >&2
  exit 1
fi
version=${tag#v}
current=$(jq --exit-status --raw-output .version source.json)

# Never move backwards, for example when upstream withdraws a release.
newest=$(printf '%s\n%s\n' "$current" "$version" | sort --version-sort | tail --lines=1)
if [ "$version" = "$current" ] || [ "$newest" != "$version" ]; then
  echo "Staying at $current (upstream's latest stable release is $version)."
  exit 0
fi

asset="Citadel_${version}_amd64.deb"
digest=$(jq --raw-output --arg name "$asset" \
  '.assets[] | select(.name == $name) | .digest // empty' <<<"$release")
if [[ ! $digest =~ ^sha256:[0-9a-f]{64}$ ]]; then
  echo "Release $tag has no $asset with a published SHA-256 digest." >&2
  exit 1
fi
hash=$(nix hash convert --hash-algo sha256 --to sri "${digest#sha256:}")

jq --null-input --arg version "$version" --arg hash "$hash" \
  '{version: $version, hash: $hash}' >source.json
echo "Updated $current -> $version."
