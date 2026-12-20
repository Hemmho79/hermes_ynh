Hermes Agent ist installiert, hat aber **noch kein Sprachmodell**. Wähle einen der beiden Wege.

### Weg 1: auf der Kommandozeile (immer verfügbar)

Melde dich per SSH an deinem Server an und starte den Einrichtungsassistenten. Er läuft als eigener Benutzer der App, damit alle Dateien am richtigen Ort landen:

```bash
sudo __INSTALL_DIR__/hermes setup            # kompletter Assistent: LLM-Anbieter, Modell, Tools
sudo __INSTALL_DIR__/hermes model            # später nur Anbieter / Modell wechseln
sudo __INSTALL_DIR__/hermes gateway setup    # Telegram, Discord, Slack, WhatsApp, Signal, … verbinden
sudo yunohost service restart __APP__        # Messenger-Änderungen übernehmen
```

Mit `sudo __INSTALL_DIR__/hermes` kannst du auch direkt im Terminal mit dem Agenten chatten.

### Weg 2: im Web-Dashboard (falls aktiviert)

Öffne <https://__DOMAIN____PATH__> als YunoHost-Administrator. Unter **Models** und **Keys** wählst du einen Anbieter und trägst deinen API-Key ein. Unter **Channels** verbindest du Messenger.

### Mit dem Agenten sprechen

Sobald ein Messenger verbunden ist, schreibst du deinem Bot. Beim ersten Mal bittet Hermes dich, dein Konto zu **koppeln** (Pairing): Offene Anfragen zeigt `sudo __INSTALL_DIR__/hermes pairing list`, bestätigt wird mit `sudo __INSTALL_DIR__/hermes pairing approve <plattform> <code>` (oder im Dashboard unter **Pairing**). Unbekannte Benutzer können nicht mit deinem Agenten sprechen.

### Wo liegen meine Daten?

| Was | Wo |
|---|---|
| Gedächtnis, Nutzerprofil, Skills, Sessions, Logs | `__DATA_DIR__` |
| API-Keys und Tokens | `__DATA_DIR__/.env` (nur für den App-Benutzer lesbar) |
| Konfiguration | `__DATA_DIR__/config.yaml` |
| Gateway-Log | `__DATA_DIR__/logs/gateway.log` |
| Programmcode (wird bei jedem Upgrade ersetzt) | `__INSTALL_DIR__` |

Alles in `__DATA_DIR__` bleibt bei Upgrades erhalten und ist in den YunoHost-Backups enthalten.
