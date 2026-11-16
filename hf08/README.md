# Docker Logtool

## Rétegsorrend mérései
- **Első build:** ~11 másodperc (alap image letöltése és csomagok telepítése).
- **Újrabuild a script módosítása után JÓ sorrenddel (COPY az apt-get UTÁN):** ~0.5 másodperc, mivel az apt-get réteg már cache-elt és nem fut le újra.
- **Újrabuild ROSSZ sorrenddel (COPY az apt-get ELŐTT):** ~9 másodperc. Ilyenkor a script módosítása invalidálja a réteget, és az apt-get installáció minden alkalommal feleslegesen újrafut.

## Read-only Volume (:ro)
A `ro` paraméter azt mondja meg a konténernek, hogy a kötetet (mountolt host könyvtárat) csak olvashatja, nem módosíthatja. Ez azért létszükséglet (különösen log fájloknál), mert elkerülhetővé teszi, hogy egy hibás script esetleg letörölje az éles szerver eredeti `access.log`-ját.
