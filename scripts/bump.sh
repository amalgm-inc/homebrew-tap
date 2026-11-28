#!/bin/bash
# bump.sh: points Formula/amalgm.rb at an npm build of amalgm, with its exact version and sha256.
# Usage: scripts/bump.sh [version]   (default: whatever npm's `latest` tag names now)
# Prints the version it pinned; exits 0 without changes when the formula already has it.
set -euo pipefail
cd "$(dirname "$0")/.."
FORMULA=Formula/amalgm.rb
VERSION=${1:-$(curl -fsSL https://registry.npmjs.org/amalgm/latest | perl -MJSON::PP -0e 'print decode_json(<STDIN>)->{version}')}
[[ $VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]] || { echo "not a version: $VERSION" >&2; exit 2; }
URL="https://registry.npmjs.org/amalgm/-/amalgm-$VERSION.tgz"
if grep -qF "  url \"$URL\"" "$FORMULA"; then echo "$VERSION (unchanged)"; exit 0; fi
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
curl -fsSL "$URL" -o "$TMP/amalgm.tgz"
# The registry's own sha512 must match what we downloaded before we trust its sha256.
WANT=$(curl -fsSL "https://registry.npmjs.org/amalgm/$VERSION" | perl -MJSON::PP -0e 'print decode_json(<STDIN>)->{dist}{integrity}')
GOT="sha512-$(openssl dgst -sha512 -binary "$TMP/amalgm.tgz" | openssl base64 -A)"
[ "$WANT" = "$GOT" ] || { echo "integrity mismatch for $VERSION" >&2; exit 1; }
SHA=$(shasum -a 256 "$TMP/amalgm.tgz" 2>/dev/null || sha256sum "$TMP/amalgm.tgz"); SHA=${SHA%% *}
URL="$URL" VERSION="$VERSION" SHA="$SHA" perl -pi -e '
  s{^(  url )"[^"]*"}{$1"$ENV{URL}"};
  s{^(  version )"[^"]*"}{$1"$ENV{VERSION}"};
  s{^(  sha256 )"[^"]*"}{$1"$ENV{SHA}"};
' "$FORMULA"
echo "$VERSION"
