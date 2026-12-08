#!/usr/bin/env bash
# Records one real run of the lab for the README's pictures: every line it prints, with the moment it came.
#
#   sudo tools/readme/record_lab.sh            writes tools/readme/lab-run.tsv (seconds, a tab, the line)
#                                              and docs/lab-run.txt (the lines alone)
#
# capture_demo.py plays the recording back into a terminal window and films it; the tiles show parts of it.
# A run that fails is not kept.

set -euo pipefail
export LC_ALL=C
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
new=$(mktemp)
start=${EPOCHREALTIME/./}
"$HERE/../../lab/lab.sh" "$@" 2>&1 | while IFS= read -r line; do
  t=$((${EPOCHREALTIME/./} - start))
  printf '%d.%02d\t%s\n' $((t / 1000000)) $((t / 10000 % 100)) "$line"
done > "$new"
cat "$new" > "$HERE/lab-run.tsv"
cut -f2- "$new" > "$HERE/../../docs/lab-run.txt"
rm -f "$new"
echo "recorded $(wc -l < "$HERE/lab-run.tsv") lines, $(tail -1 "$HERE/lab-run.tsv" | cut -f1) seconds"
