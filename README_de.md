# Hermes Agent für YunoHost

> Die englische `README.md` wird automatisch vom [YunoHost-README-Generator](https://github.com/YunoHost/apps_tools/tree/main/readme_generator) aus `manifest.toml` und `doc/` erzeugt und darf nicht von Hand bearbeitet werden. Diese deutsche Übersicht wird von Hand gepflegt.

[Hermes Agent](https://github.com/NousResearch/hermes-agent) von Nous Research ist ein selbstlernender KI-Agent mit dauerhaftem Gedächtnis und selbstgeschriebenen Skills, erreichbar über Telegram, Discord, Slack, WhatsApp, Signal, Matrix, E-Mail und ein optionales Web-Dashboard.

![Screenshot des Dashboards](./doc/screenshots/dashboard.jpg)

## Installation

```bash
sudo yunohost app install https://github.com/hemmho79/hermes_ynh
```

Bei der Installation werden Domain, Pfad (Standard `/hermes`) und die Frage nach dem **Web-Dashboard** gestellt. Ein Sprachmodell wird erst danach eingerichtet:

```bash
sudo /var/www/hermes/hermes setup          # LLM-Anbieter, Modell, Tools
sudo /var/www/hermes/hermes gateway setup  # Messenger verbinden
sudo yunohost service restart hermes
```

Die vollständigen Hinweise stehen in [`doc/POST_INSTALL_de.md`](doc/POST_INSTALL_de.md) und [`doc/ADMIN_de.md`](doc/ADMIN_de.md). Bitte lies vorher den [Haftungsausschluss](DISCLAIMER_de.md).

## Überblick

| | |
|---|---|
| Architekturen | amd64, arm64 |
| Multi-Instanz | ja |
| SSO / LDAP | Dashboard hinter dem YunoHost-SSO, nur Gruppe `admins`; kein LDAP-Login |
| Programmcode | `/var/www/hermes` (für den Agenten schreibgeschützt) |
| Daten („Gehirn“) | `/home/yunohost.app/hermes` (`HERMES_HOME`, bleibt bei Upgrades erhalten) |
| Dienste | `hermes` (Gateway), `hermes-dashboard` (optional) |
| Upstream-Updates | täglicher Autoupdate-Workflow öffnet einen Pull Request pro neuem Release |

## Entwicklung

- Regeln und Architektur für Beiträge: [`CLAUDE.md`](CLAUDE.md)
- Prüfung: [`package_linter`](https://github.com/YunoHost/package_linter) läuft per GitHub Action bei jedem Push
- Upstream: <https://github.com/NousResearch/hermes-agent>
