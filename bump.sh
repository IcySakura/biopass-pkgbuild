#!/usr/bin/env bash
# bump.sh latest        print the newest stable release that is at least COOLDOWN_DAYS old
# bump.sh set VERSION   point the package at that release
set -euo pipefail
cd "$(dirname "$0")/biopass"
REPO=phucvinh57/biopass
COOLDOWN_DAYS=${COOLDOWN_DAYS:-3}

case ${1:-} in
latest)
  curl -fsSL "https://api.github.com/repos/$REPO/releases?per_page=50" |
    jq -r --argjson d "$COOLDOWN_DAYS" '.[]
      | select((.draft or .prerelease) | not)
      | select((.published_at | fromdate) <= now - $d * 86400)
      | .tag_name | select(test("^[0-9]+(\\.[0-9]+)+$"))' | sort -V | tail -1
  ;;
set)
  v=${2:?version}
  [[ $v =~ ^[0-9]+(\.[0-9]+)+$ ]] || { echo "bad version: $v" >&2; exit 1; }
  # The second line (tag^{}) exists for annotated tags and is the real commit.
  c=$(git ls-remote "https://github.com/$REPO" "refs/tags/$v" "refs/tags/$v^{}" | tail -1 | cut -f1)
  [[ $c =~ ^[0-9a-f]{40}$ ]] || { echo "no tag $v" >&2; exit 1; }
  old=$(sed -n 's/^_commit=//p' PKGBUILD)
  sed -i "s/^pkgver=.*/pkgver=$v/; s/^pkgrel=.*/pkgrel=1/; s/^_commit=.*/_commit=$c/" PKGBUILD
  sed -i "s/^\tpkgver = .*/\tpkgver = $v/; s/^\tpkgrel = .*/\tpkgrel = 1/; s/$old/$c/" .SRCINFO
  ;;
*) sed -n 2,3p "$0"; exit 1 ;;
esac
