#!/bin/bash
# Hermes Agent command line for the YunoHost app "__APP__".
#
# Runs the `hermes` CLI as the app's system user, with the same environment as
# the services (HERMES_HOME = data dir). Usage (as root / with sudo):
#
#   __INSTALL_DIR__/hermes setup            # full setup wizard (LLM provider, tools, ...)
#   __INSTALL_DIR__/hermes model            # choose LLM provider and model
#   __INSTALL_DIR__/hermes gateway setup    # connect Telegram, Discord, Slack, ...
#   __INSTALL_DIR__/hermes                  # chat in the terminal
#
# After changing the messenger configuration, restart the gateway:
#   yunohost service restart __APP__

set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Please run this command as root (sudo __INSTALL_DIR__/hermes ...)." >&2
    exit 1
fi

case "${1:-}" in
    update|uninstall)
        echo "Hermes is managed by YunoHost on this server." >&2
        echo "Upgrade it with:  yunohost app upgrade __APP__" >&2
        echo "Remove it with:   yunohost app remove __APP__" >&2
        exit 1
        ;;
esac

umask 077
cd "__DATA_DIR__"
exec runuser -u "__APP__" -- env -i \
    HOME="__DATA_DIR__" \
    HERMES_HOME="__DATA_DIR__" \
    PATH="__INSTALL_DIR__/venv/bin:/usr/local/bin:/usr/bin:/bin" \
    PYTHONDONTWRITEBYTECODE=1 \
    HERMES_WEB_DIST="__INSTALL_DIR__/app/hermes_cli/web_dist" \
    TERM="${TERM:-xterm}" \
    LANG="${LANG:-C.UTF-8}" \
    "__INSTALL_DIR__/venv/bin/hermes" "$@"
