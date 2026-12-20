[Hermes Agent](https://github.com/NousResearch/hermes-agent) by Nous Research is a self-improving AI agent: it remembers what it learns about you, writes its own skills from experience and gets better the more you use it.

### Features

- **Lives where you do**: talk to the agent through Telegram, Discord, Slack, WhatsApp, Signal, Matrix, e-mail and more — all from one gateway process
- **Any model**: Nous Portal, OpenRouter, OpenAI, Anthropic or any OpenAI-compatible endpoint (e.g. a local Ollama or LiteLLM)
- **Persistent memory and self-written skills**: the agent's "brain" is kept in its data directory and survives every upgrade
- **Scheduled tasks** (cron) and a kanban dispatcher run inside the gateway
- **Optional web dashboard** (chat, sessions, skills, models, logs, configuration), reachable only by YunoHost administrators

### YunoHost integration

- The agent runs as an unprivileged system user without sudo, in a hardened systemd sandbox: it can only write to its own data directory
- The dashboard is protected by the YunoHost SSO and restricted to the `admins` group
- Code and runtime (standalone Python 3.14, virtualenv) are strictly separated from the agent's data, so upgrades never touch its memory, skills or configuration
