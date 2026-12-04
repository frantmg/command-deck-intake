#!/bin/sh
# Promote what is on GitHub's main to the release branch, which every installed
# deck skill reads on its next run. Fast-forward only: release can never be
# rewound or diverge from main. The push goes through the pre-push hook.
set -eu

remote=origin
git fetch --quiet "$remote"

main=$(git rev-parse "$remote/main")

# The starter, the version the instructions announce, and the downloadable
# skill must agree, or users would be told to update to a file that is wrong.
stop() { echo "Not promoting: $1" >&2; exit 1; }
starter_v=$(git show "$main:loader/deck/SKILL.md" | grep -o 'Starter version: [0-9]*' | grep -o '[0-9]*$' || true)
latest_v=$(git show "$main:loader/instructions.md" | grep -o 'Latest starter version: [0-9]*' | grep -o '[0-9]*$' || true)
[ -n "$starter_v" ] || stop "loader/deck/SKILL.md on main states no starter version."
[ "$starter_v" = "$latest_v" ] || stop "starter is version $starter_v but loader/instructions.md says the latest is ${latest_v:-missing}."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
git show "$main:dist/deck.skill" > "$tmp/deck.skill" 2>/dev/null || stop "dist/deck.skill is missing on main. Run scripts/build-skill.sh and commit it."
git show "$main:loader/deck/SKILL.md" > "$tmp/SKILL.md"
unzip -p "$tmp/deck.skill" deck/SKILL.md | cmp -s - "$tmp/SKILL.md" || stop "dist/deck.skill on main is out of date. Run scripts/build-skill.sh and commit it."

if git rev-parse --verify --quiet "$remote/release" >/dev/null; then
  release=$(git rev-parse "$remote/release")
  if [ "$release" = "$main" ]; then
    echo "release is already at main ($(git rev-parse --short "$main")). Nothing to promote."
    exit 0
  fi
  if ! git merge-base --is-ancestor "$release" "$main"; then
    echo "release is not behind main, so this would not be a fast-forward. Stopping." >&2
    exit 1
  fi
  echo "Promoting these commits to release:"
  git log --oneline "$release..$main"
else
  echo "Creating release at main:"
  git log --oneline -1 "$main"
fi

printf 'Every user gets this on their next run. Continue? [y/N] '
read -r answer
case "$answer" in
  y|Y|yes|YES) ;;
  *) echo "Cancelled."; exit 1 ;;
esac

git push "$remote" "$main:refs/heads/release"
echo "Done. release is now at $(git rev-parse --short "$main")."
