# Haftungsausschluss

Dies ist ein **inoffizielles** YunoHost-Paket von [Hermes Agent](https://github.com/NousResearch/hermes-agent). Es steht in keiner Verbindung zu Nous Research und wird von Nous Research nicht unterstützt.

- Hermes Agent ist ein **autonomer KI-Agent**. Er führt selbstständig Shell-Befehle aus, liest und schreibt Dateien, surft im Web und spricht mit externen Diensten – auf Grundlage der Ausgaben eines Sprachmodells. Sprachmodelle machen Fehler und lassen sich durch gelesene Inhalte manipulieren (Prompt Injection).
- Dieses Paket sperrt den Agenten in eine gehärtete systemd-Sandbox (kein sudo, schreibgeschützter Code, Schreibzugriff nur auf sein Datenverzeichnis). Das begrenzt den Schaden auf deinem Server, **macht die Handlungen des Agenten aber nicht sicher**: Er kann weiterhin das Netzwerk nutzen, in deinem Namen Nachrichten senden und Guthaben bei deinem LLM-Anbieter verbrauchen.
- Gib dem Agenten nur API-Keys und Messenger-Konten, die er auch wirklich nutzen darf, und beschränke das Dashboard auf Administratoren.
- Das Paket wird „wie besehen“ und ohne jede Gewährleistung bereitgestellt (siehe [LICENSE](LICENSE)). Hermes Agent selbst steht unter der MIT-Lizenz seiner Autoren.

Bekannte Einschränkungen unter YunoHost:

- `hermes update` und der Update-Knopf im Dashboard funktionieren nicht: Aktualisiert wird mit `yunohost app upgrade`.
- Browser-Automatisierung (Chromium) und Docker-basierte Terminal-Backends sind in der Sandbox nicht verfügbar.
- Upstream kennzeichnet das klassische Web-Dashboard als veraltet zugunsten der neuen „Webapp“. Das Paket zieht nach, sobald diese hinter einem Reverse Proxy stabil läuft.
