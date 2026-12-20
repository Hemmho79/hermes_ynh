### How this package is built

| Path | Content | Owner / mode |
|---|---|---|
| `__INSTALL_DIR__/app` | Hermes source code (and the built dashboard) | `root:__APP__`, read-only for the app |
| `__INSTALL_DIR__/python` | Standalone CPython 3.14 | `root:__APP__`, read-only |
| `__INSTALL_DIR__/venv` | Python virtualenv | `root:__APP__`, read-only |
| `__INSTALL_DIR__/hermes` | CLI wrapper (runs `hermes` as the app user) | `root:__APP__` |
| `__DATA_DIR__` | `HERMES_HOME`: memory, skills, sessions, logs, `.env`, `config.yaml` | `__APP__`, private |

Services:

- `__APP__` — the gateway (`hermes gateway run`): messengers, cron jobs, kanban dispatcher
- `__APP__-dashboard` — the web dashboard on `127.0.0.1:__PORT__` (only if enabled during the installation)

Both run as the unprivileged user `__APP__` (no sudo) with `ProtectSystem=strict`, an empty `/home` except the data directory, `NoNewPrivileges`, no capabilities and a private `/tmp`. Commands the agent runs inherit this sandbox: they can only write to `__DATA_DIR__`.

### Useful commands

```bash
sudo __INSTALL_DIR__/hermes doctor               # diagnose the installation
sudo __INSTALL_DIR__/hermes status               # gateway / provider status
sudo yunohost service restart __APP__            # restart the gateway after config changes
sudo yunohost service log __APP__                # gateway logs
sudo tail -f __DATA_DIR__/logs/gateway.log
```

### Updates

`hermes update` and the update button of the dashboard are not used on YunoHost: the code is read-only for the agent. Upgrade with `sudo yunohost app upgrade __APP__`. Upgrades rebuild `__INSTALL_DIR__` and never modify `__DATA_DIR__`.

### Optional tools

The agent installs some optional tools and Python packages (e.g. extra messenger backends, text-to-speech) on first use. They go to `__DATA_DIR__/environments` and are kept across upgrades and in backups. Browser automation (Chromium) and Docker-based terminal backends are not available inside the sandbox.

### Dashboard access

The dashboard is protected by the YunoHost SSO and only the `admins` group may access it. nginx passes a fixed dashboard session token to these administrators, so no second login is needed. Do not add other groups to the `__APP__.main` permission: anyone with access can control the agent and read its API keys.
