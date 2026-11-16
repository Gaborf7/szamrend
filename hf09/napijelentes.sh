#!/usr/bin/env bash
set -euo pipefail

form="szoveg"
frissit=0

while [ $# -gt 0 ]; do
    case "$1" in
        --formatum) form="$2"; shift 2 ;;
        --frissits) frissit=1; shift ;;
        *) echo "Ismeretlen: $1" >&2; exit 1 ;;
    esac
done

cache="/tmp/napij_cache.json"
now=$(date +%s)

cache_time=0
if [ -f "$cache" ]; then
    cache_time=$(stat -c %Y "$cache" 2>/dev/null || echo 0)
fi

if [ "$frissit" -eq 1 ] || [ ! -f "$cache" ] || [ $((now - cache_time)) -gt 3600 ]; then
    arf=$(curl -sSfL --max-time 10 "https://api.frankfurter.dev/v1/latest?base=EUR&symbols=HUF,USD" || echo '{"hiba": "nem elérhető"}')
    wea=$(curl -sSfL --max-time 10 "https://api.open-meteo.com/v1/forecast?latitude=47.5&longitude=19.05&daily=temperature_2m_max,temperature_2m_min&timezone=Europe%2FBudapest" || echo '{"hiba": "nem elérhető"}')
    hol=$(curl -sSfL --max-time 10 "https://date.nager.at/api/v3/PublicHolidays/2026/HU" || echo '{"hiba": "nem elérhető"}')
    
    if ! echo "$arf" | jq -e . >/dev/null 2>&1; then arf='{"hiba": "nem elérhető"}'; fi
    if ! echo "$wea" | jq -e . >/dev/null 2>&1; then wea='{"hiba": "nem elérhető"}'; fi
    if ! echo "$hol" | jq -e . >/dev/null 2>&1; then hol='{"hiba": "nem elérhető"}'; fi

    jq -n --argjson a "$arf" --argjson w "$wea" --argjson h "$hol" '{arfolyam: $a, weather: $w, holidays: $h}' > "$cache"
fi

adat=$(cat "$cache")
if [ "$form" == "json" ]; then
    echo "$adat" | jq .
else
    echo "=== NAPI JELENTÉS ==="
    if [ "$(echo "$adat" | jq -r '.arfolyam.hiba // empty')" ]; then
        echo "Árfolyam: nem elérhető"
    else
        date_val=$(echo "$adat" | jq -r '.arfolyam.date')
        huf=$(echo "$adat" | jq -r '.arfolyam.rates.HUF')
        usd=$(echo "$adat" | jq -r '.arfolyam.rates.USD')
        echo "Árfolyam ($date_val): 1 EUR = $huf HUF, 1 EUR = $usd USD"
    fi

    if [ "$(echo "$adat" | jq -r '.weather.hiba // empty')" ]; then
        echo "Időjárás: nem elérhető"
    else
        echo "Időjárás (Budapest):"
        echo "  Ma: Min $(echo "$adat" | jq -r '.weather.daily.temperature_2m_min[0]') °C, Max $(echo "$adat" | jq -r '.weather.daily.temperature_2m_max[0]') °C"
        echo "  Holnap: Min $(echo "$adat" | jq -r '.weather.daily.temperature_2m_min[1]') °C, Max $(echo "$adat" | jq -r '.weather.daily.temperature_2m_max[1]') °C"
    fi

    if [ "$(echo "$adat" | jq -r '.holidays.hiba // empty')" ]; then
        echo "Ünnepnapok: nem elérhető"
    else
        today=$(date +%Y-%m-%d)
        next_hol=$(echo "$adat" | jq -r --arg t "$today" '.holidays[] | select(.date >= $t) | "\(.date)|\(.localName)"' | head -1)
        if [ -n "$next_hol" ]; then
            hdate="${next_hol%|*}"
            hname="${next_hol#*|}"
            diff=$(( ($(date -d "$hdate" +%s 2>/dev/null || echo 0) - $(date -d "$today" +%s 2>/dev/null || echo 0)) / 86400 ))
            echo "Következő ünnep: $hname ($hdate), $diff nap múlva."
        else
            echo "Idén már nincs több ünnep."
        fi
    fi
fi
