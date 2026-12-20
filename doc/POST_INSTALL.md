Hermes Agent is installed, but **it has no language model yet**. Choose one of the two ways below.

### Option 1: on the command line (always available)

Log in to your server via SSH and run the setup wizard. It runs as the app's own user, so all files end up in the right place:

```bash
sudo __INSTALL_DIR__/hermes setup            # full wizard: LLM provider, model, tools
sudo __INSTALL_DIR__/hermes model            # only change provider / model later
sudo __INSTALL_DIR__/hermes gateway setup    # connect Telegram, Discord, Slack, WhatsApp, Signal, …
sudo yunohost service restart __APP__        # apply messenger changes
```

You can also chat with the agent directly in the terminal with `sudo __INSTALL_DIR__/hermes`.

### Option 2: in the web dashboard (if enabled)

Open <https://__DOMAIN____PATH__> as a YunoHost administrator. Under **Models** and **Keys** you can select a provider and enter your API key. Under **Channels** you can connect messengers.

### Talking to the agent

Once a messenger is connected, write to your bot. The first time, Hermes asks you to **pair** your account: show pending requests with `sudo __INSTALL_DIR__/hermes pairing list` and approve one with `sudo __INSTALL_DIR__/hermes pairing approve <platform> <code>` (or in the dashboard under **Pairing**). Unknown users cannot talk to your agent.

### Where are my data?

| What | Where |
|---|---|
| Memory, user profile, skills, sessions, logs | `__DATA_DIR__` |
| API keys and tokens | `__DATA_DIR__/.env` (readable by the app user only) |
| Configuration | `__DATA_DIR__/config.yaml` |
| Gateway log | `__DATA_DIR__/logs/gateway.log` |
| Program code (replaced on every upgrade) | `__INSTALL_DIR__` |

Everything in `__DATA_DIR__` is kept on upgrades and included in YunoHost backups.
