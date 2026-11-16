<<<<<<< HEAD
#!/usr/bin/env bash

logfile="${1:-}"

if [ ! -f "$logfile" ]; then
    echo "Hiba: A megadott logfájl nem található: $logfile" >&2
    exit 1
fi

awk '
{
    total++
    ip[$1]++
    status[$9]++
    if ($9 >= 400) errors[$7]++
    
    match($4, /:[0-9]{2}:/)
    hour=substr($4, RSTART+1, 2)
    hours[hour]++
    
    timesum += $10
    if ($9 == 200) { time200 += $10; c200++ }
    if ($9 >= 500) { time500 += $10; c500++ }
}
END {
    print "=== ÖSSZEFOGLALÓ ==="
    printf "Kérések száma összesen: %d\n", total
    printf "Egyedi IP címek száma: %d\n\n", length(ip)
    
    print "=== 10 LEGAKTÍVABB IP ==="
    for (i in ip) { print ip[i], i }
    
    print "\n=== STÁTUSZKÓD-MEGOSZLÁS ==="
    for (s in status) { 
        printf "%s: %d (%.1f%%)\n", s, status[s], (status[s]/total)*100
    }
    
    print "\n=== HIBÁS KÉRÉSEK (4xx/5xx) ==="
    for (e in errors) { printf "%4d db URL: %s\n", errors[e], e }
    
    print "\n=== ÓRÁNKÉNTI BONTÁS ==="
    for (h in hours) { printf "%s:00 óra: %d kérés\n", h, hours[h] }
    
    print "\n=== ÁTLAGOS VÁLASZIDŐ ==="
    printf "Összes kérésre: %.3f mp\n", (total>0 ? timesum/total : 0)
    printf "200-as kérésekre: %.3f mp\n", (c200>0 ? time200/c200 : 0)
    printf "500-as kérésekre: %.3f mp\n\n", (c500>0 ? time500/c500 : 0)
    
    max_ip=""
    max_v=0
    for (i in ip) { if (ip[i] > max_v) { max_v = ip[i]; max_ip = i } }
    printf "A legaktívabb IP a %s, ami az összes kérés %.1f%%-át adta.\n", max_ip, (max_v/total)*100
}' "$logfile" | column -t
=======
wc -l access.log
>>>>>>> 46fd09ac8982f940d10f07a8a5a130a5bfd269b6
