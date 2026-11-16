#!/usr/bin/env bash
set -euo pipefail
exec 9>"/tmp/mentes.lock"
if ! flock -n 9; then
    echo "A mentés már fut egy másik példányban!"
    exit 0
fi

forras="${1:-}"
cel="${2:-}"
[ -z "$forras" ] || [ -z "$cel" ] && { echo "Használat: $0 <forrás> <cél>" >&2; exit 1; }

mkdir -p "$cel"
datum=$(date +%Y-%m-%d-%H%M)
archiv="$cel/mentes-$datum.tar.gz"
log="$cel/mentes.log"

echo "$(date) - Mentés indul: $forras -> $archiv" >> "$log"

if tar -czf "$archiv" -C "$forras" . 2>>"$log"; then
    sha=$(sha256sum "$archiv" | awk '{print $1}')
    echo "$sha" > "${archiv}.sha256"
    meret=$(du -h "$archiv" | awk '{print $1}')
    fajlok=$(tar -tzf "$archiv" | wc -l)
    
    cat <<EOF > "${archiv}.meta"
Ideje: $datum
Meret: $meret
Fajlok_szama: $fajlok
EOF
    echo "$(date) - Mentés sikeres." >> "$log"
else
    echo "$(date) - Mentés HIBÁS!" >> "$log"
    exit 1
fi

# Retenció (7 legújabb marad)
ls -1 "$cel"/mentes-*.tar.gz 2>/dev/null | sort | head -n -7 | while read -r f; do
    rm -f "$f" "${f%.tar.gz}.sha256" "${f%.tar.gz}.meta"
    echo "$(date) - Törölve régi mentés: $f" >> "$log"
done
