#!/usr/bin/env bash
# Points Formula/genie.rb at a Genie Code CLI release.
#
# Usage: update-genie-formula.sh <version>
#
# Reads each package's checksum from the release's .sha256 asset, checks it against GitHub's
# digest for the package, and rewrites the formula's version and checksums. Needs gh with read
# access to the public release (any token works). Runs on macOS's bash 3.2 and BSD sed too.

set -euo pipefail

version="${1:?usage: update-genie-formula.sh <version>}"
version="${version#v}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
  echo "Not a stable release version: ${version}" >&2
  exit 1
}

repo="databricks/genie-code-cli"
formula="Formula/genie.rb"
tag="v${version}"

# Formula variable name:package target.
pairs=(
  darwin_x86_64_sha:x86_64-apple-darwin
  darwin_aarch64_sha:aarch64-apple-darwin
  linux_x86_64_sha:x86_64-unknown-linux-musl
  linux_aarch64_sha:aarch64-unknown-linux-musl
)

digests="$(gh api "repos/${repo}/releases/tags/${tag}" --jq '.assets[] | "\(.name) \(.digest)"')"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

sed_args=(-E -e "s/^  version \"[^\"]*\"/  version \"${version}\"/")
for pair in "${pairs[@]}"; do
  var="${pair%%:*}"
  package="genie-package-${pair#*:}.tar.gz"
  gh release download "$tag" --repo "$repo" --pattern "${package}.sha256" --dir "$tmp"
  sha="$(tr -d '[:space:]' < "${tmp}/${package}.sha256")"
  [[ "$sha" =~ ^[0-9a-f]{64}$ ]] || {
    echo "${package}.sha256 does not hold a SHA-256: ${sha}" >&2
    exit 1
  }
  digest="$(awk -v name="$package" '$1 == name { print $2 }' <<< "$digests")"
  [[ "$digest" == "sha256:${sha}" ]] || {
    echo "${package}: .sha256 asset says ${sha}, GitHub's digest is ${digest:-missing}" >&2
    exit 1
  }
  sed_args+=(-e "s/^  ${var} = \"[0-9a-f]*\"/  ${var} = \"${sha}\"/")
done

# Not `sed -i`, whose syntax differs between GNU and BSD sed. The formula is replaced only
# after the checks pass. Writing back through the existing file keeps its mode.
updated="${tmp}/genie.rb"
sed "${sed_args[@]}" "$formula" > "$updated"

grep -q "^  version \"${version}\"$" "$updated" || {
  echo "Could not set the version in ${formula}" >&2
  exit 1
}
for pair in "${pairs[@]}"; do
  var="${pair%%:*}"
  grep -Eq "^  ${var} = \"[0-9a-f]{64}\"$" "$updated" || {
    echo "Could not set ${var} in ${formula}" >&2
    exit 1
  }
done
cat "$updated" > "$formula"
echo "Updated ${formula} to ${version}"
