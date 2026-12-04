#!/bin/sh
# Build dist/deck.skill, the file users download and upload to Claude, from
# loader/deck/SKILL.md. The archive is reproducible: the same SKILL.md always
# gives the same bytes, so dist/deck.skill only changes when the starter does.
set -eu
cd "$(dirname "$0")/.."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/deck"
cp loader/deck/SKILL.md "$tmp/deck/SKILL.md"
TZ=UTC touch -t 202601010000 "$tmp/deck" "$tmp/deck/SKILL.md"

mkdir -p dist
rm -f dist/deck.skill
out="$PWD/dist/deck.skill"
(cd "$tmp" && TZ=UTC zip -q -X -r "$out" deck)
echo "Built dist/deck.skill (starter version $(grep -o 'Starter version: [0-9]*' loader/deck/SKILL.md | grep -o '[0-9]*$'))."
