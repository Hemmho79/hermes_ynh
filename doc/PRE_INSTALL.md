**Hermes Agent is an autonomous AI agent: it executes shell commands, reads and writes files and talks to external services on its own.** On YunoHost it runs in a sandbox and can only write to its data directory, but it can still use the network and spend money on your LLM provider account. Only connect it to accounts and chats you trust.

- **No LLM is configured during the installation.** After the installation, set up a provider (Nous Portal, OpenRouter, OpenAI, Anthropic, a local Ollama, …) on the command line or in the dashboard — see the instructions shown after the installation.
- The installation downloads a standalone **Python 3.14** and all Python dependencies, and — if the web dashboard is enabled — **Node.js** and the JavaScript dependencies to build the dashboard. Expect **5–20 minutes** and about **2 GB of RAM** during the build (more time on a Raspberry Pi). Swap helps on small machines.
- The **web dashboard** is only reachable for members of the YunoHost `admins` group. If you disable it, Hermes is used through messengers and the command line only.
- Supported architectures: **amd64** and **arm64**.
