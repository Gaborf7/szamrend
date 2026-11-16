# REST API Napi Jelentés
## Hálózati szakadás kezelése
A curl timeoutjai (`--max-time`) és egy fallback `|| echo '{"hiba": "nem elérhető"}'` révén, ha a hálózat nincs, a script nem fagy le. Helyette a JSON-ben az adott API hibaüzenet-kulcsa keletkezik, a parser ezt észleli, és elegánsan kiírja, hogy "nem elérhető", miközben a többi adathalmazzal probléma nélkül dolgozik tovább (pl. ha a Frankfurter API nem elérhető, de a Weather API visszatér).

Kimeneti JSON érvényes marad hiba esetén is, mivel jq string-argumentumokkal rakjuk össze az adatot.
