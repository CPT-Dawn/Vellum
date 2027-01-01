# shellcheck shell=bash disable=SC2034
# What is particular to Vellum in an automatic or prepared release.
# Sourced by release_lib.sh.

APP=Vellum
# The workspace: both of its programs ship.
SHIPPED_CRATE=Cargo.toml
BUILD_WORKFLOW=release.yml
# The AUR packages a release updates. vellum-git follows main by itself.
AUR_PACKAGES=(vellum vellum-bin)
VERSIONED_DOCS=(docs/cli.md)
# Changes to these never reach a package.
UNSHIPPED=(.github docs assets bench '*.md' 'crates/*/tests' deny.toml)
KEEP_UNRELEASED=no

release_subject() { echo "chore(release): v$1"; }

# The changelog section of an automatic release. FIXES holds one advisory per
# line: id, title, crate, old version, new version. Empty when undoing.
automatic_section() { # VERSION FIXES
  echo "## [$1] - $(date -u +%F)"
  echo
  if [ ! -s "$2" ]; then
    echo "${BAD:?} is withdrawn: this is ${GOOD:?} again."
    return
  fi
  echo "An automatic security release. Nothing to change in your Config."
  echo
  echo "### Security"
  echo
  awk -F'\t' '{ printf "- %s moves to %s (%s: %s).\n", $3, $5, $1, $2 }' "$2"
}

# The section of an ordinary release: what Unreleased says, else the updates.
prepared_section() { # VERSION UNRELEASED UPDATES
  echo "## [$1] - $(date -u +%F)"
  echo
  if [ -s "$2" ]; then
    cat "$2"
  else
    echo "### Changed"
    echo
    if [ -s "$3" ]; then
      echo "- A maintenance release with updated dependencies: $(cat "$3")."
    else
      echo "- A maintenance release: changes to the code only."
    fi
  fi
}

link_changelog() { # FILE NEW PREVIOUS
  sed -i "s|^\[$3\]: .*|[$2]: https://github.com/CPT-Dawn/Vellum/compare/v$3...v$2\n&|" "$1"
}

# What makes a release a major one besides a breaking commit: returns 0 for yes
# and 1 for no, and anything else stops the release. BASE is the last release,
# HEAD is main. Vellum has no such rule: only its own two
# programs speak PROTOCOL_VERSION, and they ship together.
also_major() { false; } # BASE
