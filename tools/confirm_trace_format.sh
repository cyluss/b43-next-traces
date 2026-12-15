#!/usr/bin/env bash
# Checks every trace file in the repo. Exit 0 = all good, 1 = a bad file.
# Checks: gzip integrity, path pattern <chip>-rev<N>/<device>/<area>/<set>/<name>.gz,
# size limit, and no empty file.
set -euo pipefail

cd "$(dirname "$0")/.."

limit_bytes=$((50 * 1024 * 1024))
pattern='^[a-z0-9]+-rev[0-9]+/[a-z0-9-]+/[a-z0-9-]+/[a-z0-9-]+/[a-z0-9._-]+\.gz$'
fail_count=0
file_count=0

while IFS= read -r -d '' f; do
    rel=${f#./}
    file_count=$((file_count + 1))
    if ! [[ $rel =~ $pattern ]]; then
        echo "FAIL path: $rel does not match <chip>-rev<N>/<device>/<area>/<set>/<name>.gz"
        fail_count=$((fail_count + 1))
        continue
    fi
    size_bytes=$(stat -c %s "$f")
    if (( size_bytes > limit_bytes )); then
        echo "FAIL size: $rel is $size_bytes bytes, limit $limit_bytes"
        fail_count=$((fail_count + 1))
    fi
    if ! gzip -t "$f"; then
        echo "FAIL gzip: $rel"
        fail_count=$((fail_count + 1))
        continue
    fi
    first_line=$(gzip -dc "$f" | head -n 1 || true)
    if [[ -z $first_line ]]; then
        echo "FAIL empty: $rel"
        fail_count=$((fail_count + 1))
    fi
    echo "ok $rel ($size_bytes bytes)"
done < <(find . -path ./.git -prune -o -name '*.gz' -print0)

echo "checked $file_count files, $fail_count failures"
if (( file_count == 0 )); then
    echo "FAIL: no trace files found"
    exit 1
fi
(( fail_count == 0 ))
