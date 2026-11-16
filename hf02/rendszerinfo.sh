#!/usr/bin/env bash
# Rendszerinformációs script
# Használat: ./rendszerinfo.sh [kimeneti_fájl]
# Rövid összefoglalót ír ki a rendszerről (képernyőre, vagy fájlba).

kimenet="${1:-/dev/stdout}"

if [ "$kimenet" != "/dev/stdout" ]; then
    if ! touch "$kimenet" 2>/dev/null; then
        echo "Hiba: Nem tudom írni a célfájlt: $kimenet" >&2
        exit 1
    fi
fi

{
    printf '%-20s %s\n' "Hosztnév:" "$(hostname)"
    printf '%-20s %s\n' "Kernelverzió:" "$(uname -r)"
    printf '%-20s %s\n' "Uptime:" "$(uptime -p 2>/dev/null || uptime)"
    printf '%-20s %s\n' "Felhasználó:" "$(whoami)"
    printf '%-20s %s\n' "Home mérete:" "$(du -sh "$HOME" 2>/dev/null | awk '{print $1}')"
    printf '%-20s %s\n' "Szabad lemezhely (/):" "$(df -h / | awk 'NR==2 {print $4}')"
    printf '%-20s %s\n' "Futó folyamatok:" "$(ps -e | wc -l)"
} > "$kimenet"

exit 0
