# Hibatűrő Letöltő
- `set -e`: A script azonnal leáll bármilyen parancs sikertelensége (nem 0 exit kód) esetén.
- `set -u`: Hibaüzenettel leáll, ha definiálatlan (üres) változót használunk.
- `set -o pipefail`: Pipe (`|`) láncok esetén a pipe kilépési kódja az utolsó hibás parancs kódja lesz, nem automatikusan az utolsó sikeresé.
- **Hogyan kerültem meg a `set -e` csapdáját?**
A `curl` meghívása egy `if` feltétel részeként történt: `if curl -sSfL ...; then`. A bash logikája alapján a `set -e` megszakítása nem lép érvénybe, ha az adott sikertelen (hibás) parancs éppen egy `if` feltételének vagy egy logikai `&&` / `||` kiértékelésnek a része.
