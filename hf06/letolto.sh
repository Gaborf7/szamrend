#!/usr/bin/env bash
set -euo pipefail

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

file="${1:-urls.txt}"
if [ ! -f "$file" ]; then
    echo "Hiba: $file nem található!" >&2
    exit 1
fi

success=0
fail=0
log="letoltes.log"

while IFS= read -r url || [ -n "$url" ]; do
    [ -z "$url" ] && continue
    
    filename=$(basename "$url" | sed 's/[^a-zA-Z0-9.-]/_/g')
    [ -z "$filename" ] && filename="index.html"
    
    echo "$(date '+%Y-%m-%d %H:%M:%S') - START: $url" >> "$log"
    
    dl_ok=0
    wait_time=1
    for i in 1 2 3; do
        if curl -sSfL --max-time 15 "$url" -o "$tmpdir/$filename" 2>>"$log"; then
            dl_ok=1
            break
        else
            echo "$(date '+%Y-%m-%d %H:%M:%S') - HIBA ($i/3). Újrapróbálkozás $wait_time mp múlva..." >> "$log"
            sleep "$wait_time"
            wait_time=$((wait_time * 2))
        fi
    done
    
    if [ $dl_ok -eq 1 ] && [ -s "$tmpdir/$filename" ]; then
        mv "$tmpdir/$filename" "./$filename"
        echo "$(date '+%Y-%m-%d %H:%M:%S') - SIKERES: $url" >> "$log"
        success=$((success+1))
    else
        echo "$(date '+%Y-%m-%d %H:%M:%S') - SIKERTELEN: $url" >> "$log"
        rm -f "$tmpdir/$filename"
        fail=$((fail+1))
    fi
done < "$file"

echo "Kész. Sikeres: $success, Sikertelen: $fail."
[ "$fail" -eq 0 ] || exit 1
