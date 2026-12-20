[Hermes Agent](https://github.com/NousResearch/hermes-agent) von Nous Research ist ein selbstlernender KI-Agent: Er merkt sich, was er über dich lernt, schreibt aus Erfahrung eigene Skills und wird mit jeder Nutzung besser.

### Funktionen

- **Dort, wo du bist**: Sprich mit dem Agenten über Telegram, Discord, Slack, WhatsApp, Signal, Matrix, E-Mail und mehr – alles über einen einzigen Gateway-Prozess
- **Beliebige Modelle**: Nous Portal, OpenRouter, OpenAI, Anthropic oder jeder OpenAI-kompatible Endpunkt (z. B. ein lokales Ollama oder LiteLLM)
- **Dauerhaftes Gedächtnis und selbstgeschriebene Skills**: Das „Gehirn“ des Agenten liegt in seinem Datenverzeichnis und übersteht jedes Upgrade
- **Geplante Aufgaben** (Cron) und ein Kanban-Dispatcher laufen im Gateway
- **Optionales Web-Dashboard** (Chat, Sessions, Skills, Modelle, Logs, Konfiguration), nur für YunoHost-Administratoren erreichbar

### YunoHost-Integration

- Der Agent läuft als unprivilegierter Systembenutzer ohne sudo in einer gehärteten systemd-Sandbox: Er kann nur in sein eigenes Datenverzeichnis schreiben
- Das Dashboard ist durch das YunoHost-SSO geschützt und auf die Gruppe `admins` beschränkt
- Code und Laufzeit (eigenständiges Python 3.14, Virtualenv) sind strikt von den Daten des Agenten getrennt, Upgrades berühren also nie sein Gedächtnis, seine Skills oder seine Konfiguration
