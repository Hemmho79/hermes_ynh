### Aufbau des Pakets

| Pfad | Inhalt | Besitzer / Rechte |
|---|---|---|
| `__INSTALL_DIR__/app` | Hermes-Quellcode (und das gebaute Dashboard) | `root:__APP__`, für die App nur lesbar |
| `__INSTALL_DIR__/python` | Eigenständiges CPython 3.14 | `root:__APP__`, nur lesbar |
| `__INSTALL_DIR__/venv` | Python-Virtualenv | `root:__APP__`, nur lesbar |
| `__INSTALL_DIR__/hermes` | CLI-Wrapper (startet `hermes` als App-Benutzer) | `root:__APP__` |
| `__DATA_DIR__` | `HERMES_HOME`: Gedächtnis, Skills, Sessions, Logs, `.env`, `config.yaml` | `__APP__`, privat |

Dienste:

- `__APP__` – das Gateway (`hermes gateway run`): Messenger, Cron-Jobs, Kanban-Dispatcher
- `__APP__-dashboard` – das Web-Dashboard auf `127.0.0.1:__PORT__` (nur wenn bei der Installation aktiviert)

Beide laufen als unprivilegierter Benutzer `__APP__` (ohne sudo) mit `ProtectSystem=strict`, einem leeren `/home` außer dem Datenverzeichnis, `NoNewPrivileges`, ohne Capabilities und mit privatem `/tmp`. Befehle, die der Agent ausführt, erben diese Sandbox: Sie können nur in `__DATA_DIR__` schreiben.

### Nützliche Befehle

```bash
sudo __INSTALL_DIR__/hermes doctor               # Installation prüfen
sudo __INSTALL_DIR__/hermes status               # Status von Gateway / Anbieter
sudo yunohost service restart __APP__            # Gateway nach Konfigurationsänderungen neu starten
sudo yunohost service log __APP__                # Gateway-Logs
sudo tail -f __DATA_DIR__/logs/gateway.log
```

### Updates

`hermes update` und der Update-Knopf im Dashboard werden unter YunoHost nicht verwendet: Der Code ist für den Agenten schreibgeschützt. Aktualisiert wird mit `sudo yunohost app upgrade __APP__`. Upgrades bauen `__INSTALL_DIR__` neu und verändern `__DATA_DIR__` nie.

### Optionale Werkzeuge

Manche optionalen Werkzeuge und Python-Pakete (z. B. weitere Messenger-Backends, Sprachausgabe) installiert der Agent bei der ersten Nutzung selbst. Sie landen in `__DATA_DIR__/environments`, bleiben bei Upgrades erhalten und sind in Backups enthalten. Browser-Automatisierung (Chromium) und Docker-basierte Terminal-Backends sind in der Sandbox nicht verfügbar.

### Zugriff auf das Dashboard

Das Dashboard ist durch das YunoHost-SSO geschützt, nur die Gruppe `admins` hat Zugriff. nginx reicht diesen Administratoren ein festes Dashboard-Sitzungstoken durch, ein zweiter Login ist also nicht nötig. Füge der Berechtigung `__APP__.main` keine weiteren Gruppen hinzu: Wer Zugriff hat, kann den Agenten steuern und seine API-Keys lesen.
