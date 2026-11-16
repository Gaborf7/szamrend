# Logtool Parancssori Eszköz
A parancssori eszköz fejlett hibakezelést és argumentum-feldolgozást biztosít.

## Súgó
```text
Használat: ./logtool.sh -f FÁJL [-t TOP] [-s STATUSZ] [-o KIMENET] [-q]
Kapcsolók:
  -h, --help        Súgó megjelenítése
  -f, --file FÁJL   Feldolgozandó log (kötelező)
  -t, --top N       Toplista mérete (alap: 10)
  -s, --status KÓD  Csak az adott státuszkódú sorok
  -o, --output FÁJL Riport mentése fájlba
  -q, --quiet       Csak a végső összefoglaló
```
Két tesztfuttatás:
1) `./logtool.sh -f access.log -t 3 -q` => `Összes kérés: 4000, Egyedi IP-k: 245. Legaktívabb: 193.224.41.77 (18.2%)`
2) `./logtool.sh -f access.log -s 404` => Leszűri a találatokat kizárólag a 404-es kérésekre.
