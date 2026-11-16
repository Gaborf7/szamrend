# PowerShell LogRiport
## Felfedezés kérdései:
1. **Hány cmdlet neve kezdődik Get-tel?**
   Környezettől függően több ezer cmdlet, de lokális alap Windows futtatáson az ezer körüli nagyságrend.
2. **Hány property-je van a Get-Process kimenetének?**
   A System.Diagnostics.Process objektum közel 60 db Property-vel és Method-dal rendelkezik.
3. **CSV és JSON betöltő cmdletek:**
   CSV-t olvasni: `Import-Csv`. JSON-t alakítani: `ConvertFrom-Json`.
4. **Miért működik csak az egyik lekérdezés a Format-Table kapcsán?**
   A PowerShell pipe (csővezeték) objektumokat továbbít. Ha lefuttatjuk a `Format-Table Name,Id` parancsot, a kimenet már formázási objektummá válik, így utána a `Where-Object` elveszti a rálátást a `Id` tulajdonságra. A szűrést (`Where-Object`) mindig a stream legelején kell alkalmazni, és csak a legvégén formázni.
5. **Miért kapsz mást erre a kettőre: `"9" -lt "65"` és `[int]"9" -lt 65`?**
   A típusrendszer kikényszeríti, hogy az adat számmá váljon a második esetben (így 9 kisebb 65-nél, True). Az első viszont tiszta Lexikografikus, String összehasonlítás. Szövegként a "9" karakterkódja nagyobb a "6"-nál, ezért az első kifejezés False (Hamis) lesz.

Ami leginkább meglepett Bash után: hogy sokkal kevesebb parsert és reguláris kifejezést (grep, sed, awk láncok) kell faragni a pipe-ba, hiszen minden konkrét "kulcs=érték" attribútumként érkezik, melyre már OOP stílusban, tulajdonság alapú referenciával hivatkozhatunk (`$_.Id`).
