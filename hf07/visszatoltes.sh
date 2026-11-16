#!/usr/bin/env bash
set -euo pipefail

cel_dir="${1:-}"
mentes_fajl="${2:-}"
proba=0

if [ "$cel_dir" == "--proba" ] || [ "$mentes_fajl" == "--proba" ] || [ "${3:-}" == "--proba" ]; then
    proba=1
    if [ "$cel_dir" == "--proba" ]; then cel_dir=$2; mentes_fajl=$3; fi
    if [ "$mentes_fajl" == "--proba" ]; then mentes_fajl=$3; fi
fi

if [ -z "$cel_dir" ]; then
    echo "Elérhető mentések:"
    ls -lh *.tar.gz 2>/dev/null | awk '{print $9, "-", $5}' || echo "Nincs mentés az aktuális mappában"
    echo "Használat: $0 <cél> <mentés_fajl|--legutobbi> [--proba]"
    exit 0
fi

if [ "$mentes_fajl" == "--legutobbi" ]; then
    mentes_fajl=$(ls -1 mentes-*.tar.gz 2>/dev/null | sort | tail -1)
fi

if [ ! -f "$mentes_fajl" ]; then
    echo "Hiba: A mentésfájl nem található: $mentes_fajl" >&2
    exit 1
fi

echo "Ellenőrzőösszeg vizsgálata..."
sha_file="${mentes_fajl}.sha256"
if [ ! -f "$sha_file" ]; then
    echo "Hiba: Nincs .sha256 fájl a mentéshez!" >&2
    exit 1
fi

elvart=$(cat "$sha_file")
aktualis=$(sha256sum "$mentes_fajl" | awk '{print $1}')
if [ "$elvart" != "$aktualis" ]; then
    echo "Hiba: Az archívum SÉRÜLT! Az ellenőrzőösszeg nem stimmel." >&2
    exit 1
fi
echo "Hash rendben."

if [ "$proba" -eq 1 ]; then
    echo "=== PRÓBA ÜZEM (semmi nem íródik) ==="
    echo "Ezt csomagolná ki ide: $cel_dir"
    tar -tzf "$mentes_fajl" | head -5
    echo "..."
    exit 0
fi

mkdir -p "$cel_dir"
tar -xzf "$mentes_fajl" -C "$cel_dir" --keep-newer-files
echo "Kicsomagolás sikeres ide: $cel_dir"
