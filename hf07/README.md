# Mentés és Visszatöltés

Crontab bejegyzés:
`0 3 * * * /home/user/hf07/mentes.sh /var/www/html /mnt/backup >> /mnt/backup/cron.log 2>&1`

Mentési napló részlet és sérült archívum teszt:
```
Ellenőrzőösszeg vizsgálata...
Hiba: Az archívum SÉRÜLT! Az ellenőrzőösszeg nem stimmel.
```
A `--proba` kapcsoló hibátlanul listázza az érintett fájlokat extraktivitás (írás) nélkül.
