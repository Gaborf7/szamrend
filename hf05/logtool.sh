#!/usr/bin/env bash
readonly EX_OK=0 EX_USAGE=2 EX_NOFILE=3

usage() {
    echo "Használat: $0 -f FÁJL [-t TOP] [-s STATUSZ] [-o KIMENET] [-q]"
    echo "Kapcsolók:"
    echo "  -h, --help        Súgó megjelenítése"
    echo "  -f, --file FÁJL   Feldolgozandó log (kötelező)"
    echo "  -t, --top N       Toplista mérete (alap: 10)"
    echo "  -s, --status KÓD  Csak az adott státuszkódú sorok"
    echo "  -o, --output FÁJL Riport mentése fájlba"
    echo "  -q, --quiet       Csak a végső összefoglaló"
    exit "$1"
}

parse_args() {
    FILE=""
    TOP=10
    STATUS=""
    OUTFILE=""
    QUIET=0

    while [ $# -gt 0 ]; do
        case "$1" in
            -h|--help) usage "$EX_OK" ;;
            -f|--file) FILE="$2"; shift 2 ;;
            -t|--top) TOP="$2"; shift 2 ;;
            -s|--status) STATUS="$2"; shift 2 ;;
            -o|--output) OUTFILE="$2"; shift 2 ;;
            -q|--quiet) QUIET=1; shift ;;
            *) echo "Hiba: Ismeretlen kapcsoló: $1" >&2; usage "$EX_USAGE" ;;
        esac
    done
}

ellenoriz_bemenet() {
    if [ -z "$FILE" ]; then
        echo "Hiba: A -f / --file megadása kötelező!" >&2
        usage "$EX_USAGE"
    fi
    if [ ! -f "$FILE" ]; then
        echo "Hiba: A megadott logfájl nem található: $FILE" >&2
        exit "$EX_NOFILE"
    fi
}

alap_adatok() {
    local f="$1"
    local s="$2"
    awk -v stat="$s" '
    BEGIN { tot=0; max_v=0; max_ip="" }
    {
        if (stat != "" && $9 != stat) next
        tot++
        ip[$1]++
    }
    END {
        for (i in ip) { if (ip[i] > max_v) { max_v = ip[i]; max_ip = i } }
        print tot, length(ip), max_ip, (tot>0 ? (max_v/tot)*100 : 0)
    }' "$f"
}

top_ip() {
    local f="$1"
    local s="$2"
    local t="$3"
    echo "=== TOP $t IP ==="
    awk -v stat="$s" '{if(stat=="" || $9==stat) ip[$1]++} END {for (i in ip) print ip[i], i}' "$f" | sort -rn | head -n "$t" | column -t
}

statusz_megoszlas() {
    local f="$1"
    echo "=== STÁTUSZKÓD-MEGOSZLÁS ==="
    awk '{st[$9]++} END {for (i in st) print i, st[i]}' "$f" | sort -rn | column -t
}

osszefoglalo() {
    local f="$1"
    local stat="$2"
    local top="$3"
    local q="$4"
    
    local adat
    adat=$(alap_adatok "$f" "$stat")
    local tot egyedi_ip m_ip m_p
    read -r tot egyedi_ip m_ip m_p <<< "$adat"

    if [ "$q" -eq 1 ]; then
        printf "Összes kérés: %d, Egyedi IP-k: %d. Legaktívabb: %s (%.1f%%)\n" "$tot" "$egyedi_ip" "$m_ip" "$m_p"
        return
    fi

    echo "=== ALAP ==="
    echo "Összes kérés: $tot"
    echo "Egyedi IP-k: $egyedi_ip"
    echo ""
    top_ip "$f" "$stat" "$top"
    echo ""
    if [ -z "$stat" ]; then
        statusz_megoszlas "$f"
        echo ""
    fi
    printf "A legaktívabb IP a %s, ami a kérések %.1f%%-át adta.\n" "$m_ip" "$m_p"
}

parse_args "$@"
ellenoriz_bemenet

if [ -n "$OUTFILE" ]; then
    osszefoglalo "$FILE" "$STATUS" "$TOP" "$QUIET" > "$OUTFILE"
else
    osszefoglalo "$FILE" "$STATUS" "$TOP" "$QUIET"
fi
