#!/bin/sh
# Promote what is on GitHub's main to the release branch, which every installed
# deck skill reads on its next run. Fast-forward only: release can never be
# rewound or diverge from main. The push goes through the pre-push hook.
set -eu

remote=origin
git fetch --quiet "$remote"

main=$(git rev-parse "$remote/main")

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
