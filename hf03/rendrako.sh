#!/usr/bin/env bash

dir="${1:-}"
rendez=0

if [ "$dir" == "--rendezd" ]; then
    rendez=1
    dir="${2:-.}"
elif [ "${2:-}" == "--rendezd" ]; then
    rendez=1
elif [ -z "$dir" ]; then
    dir="."
fi

if [ ! -d "$dir" ]; then
    echo "Hiba: $dir nem egy létező könyvtár!" >&2
    exit 1
fi

echo "=== JELENTÉS: $dir ==="
fajlok=$(find "$dir" -type f | wc -l)
mappak=$(find "$dir" -type d | wc -l)
echo "Fájlok száma: $fajlok"
echo "Könyvtárak száma: $mappak"

echo -e "\nLegnagyobb 5 fájl:"
find "$dir" -type f -exec du -ah {} + 2>/dev/null | sort -rh | head -5

regi=$(find "$dir" -type f -mtime +30 2>/dev/null | wc -l)
echo -e "\n30 napnál régebben módosított fájlok száma: $regi"

echo -e "\nÜres fájlok:"
find "$dir" -type f -empty

echo -e "\nFájlok megoszlása kiterjesztés szerint:"
find "$dir" -type f | sed -n 's/.*\.\([a-zA-Z0-9_-]*\)$/\1/p' | sort | uniq -c | sort -rn

echo -e "\nMindenki számára írható fájlok (-perm -o+w):"
find "$dir" -type f -perm -o+w

if [ "$rendez" -eq 1 ]; then
    echo -e "\n=== RENDRAKÁS ==="
    mkdir -p "$dir/_rendezett" "$dir/_egyeb"

    find "$dir" -type f -perm -o+w -print0 | while IFS= read -r -d '' f; do
        chmod o-w "$f"
        echo "Jog elvéve: $f"
    done

    find "$dir" -maxdepth 1 -type f -print0 | while IFS= read -r -d '' f; do
        filename=$(basename "$f")
        ext="${filename##*.}"
        if [ "$ext" == "$filename" ]; then
            cp "$f" "$dir/_egyeb/$filename"
        else
            mkdir -p "$dir/_rendezett/$ext"
            cp "$f" "$dir/_rendezett/$ext/$filename"
        fi
    done
    echo "Fájlok átmásolva a megfelelő könyvtárakba."
fi
exit 0
