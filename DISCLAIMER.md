# Disclaimer

This is an **unofficial** YunoHost package of [Hermes Agent](https://github.com/NousResearch/hermes-agent). It is not affiliated with or endorsed by Nous Research.

- Hermes Agent is an **autonomous AI agent**. It runs shell commands, reads and writes files, browses the web and talks to external services on its own, based on the output of a language model. Language models make mistakes and can be manipulated by content they read (prompt injection).
- This package confines the agent with a hardened systemd sandbox (no sudo, read-only code, writes only to its data directory). This limits the damage on your server but **does not make the agent's actions safe**: it can still use the network, send messages in your name and spend money on your LLM provider account.
- Only give the agent API keys and messenger accounts you are willing to let it use, and keep the dashboard restricted to administrators.
- The package is provided "as is", without warranty of any kind (see [LICENSE](LICENSE)). Hermes Agent itself is licensed under the MIT license by its authors.

Known limitations on YunoHost:

- `hermes update` and the dashboard's update button do not work: upgrade with `yunohost app upgrade`.
- Browser automation (Chromium) and Docker-based terminal backends are not available inside the sandbox.
- Upstream marks the classic web dashboard as deprecated in favour of its new "Webapp". The package will follow once that is stable behind a reverse proxy.
