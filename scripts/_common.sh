#!/bin/bash

#=================================================
# COMMON VARIABLES AND CUSTOM HELPERS
#=================================================

# Layout of $install_dir (read-only for the app user at runtime):
#   $install_dir/app      upstream source tree (incl. the built dashboard)
#   $install_dir/python   standalone CPython 3.14
#   $install_dir/uv       uv binary used to build the venv
#   $install_dir/venv     Python virtualenv
#   $install_dir/hermes   CLI wrapper for admins
# Everything Hermes writes lives in $data_dir (HERMES_HOME).
hermes_build_home() { echo "$install_dir/.build-home"; }

# Make sure every setting used in templates has a value (old installs, restores)
hermes_init_settings() {
    ynh_app_setting_set_default --key=enable_dashboard --value=1
    if [ -z "${dashboard_token:-}" ]; then
        dashboard_token=$(ynh_string_random --length=48)
        ynh_app_setting_set --key=dashboard_token --value="$dashboard_token"
    fi
}

# Deploy upstream sources, uv and the standalone Python
hermes_setup_sources() {
    ynh_setup_source --dest_dir="$install_dir/app" --full_replace
    ynh_setup_source --dest_dir="$install_dir/uv" --source_id="uv" --full_replace
    ynh_setup_source --dest_dir="$install_dir/python" --source_id="python" --full_replace
}

# Build the Python environment and (optionally) the dashboard frontend.
# The build runs as the app user (never as root), with a throw-away HOME
# inside $install_dir so that no cache ends up in $data_dir.
hermes_build() {
    local build_home
    build_home="$(hermes_build_home)"

    ynh_safe_rm "$install_dir/venv"
    ynh_safe_rm "$build_home"
    mkdir -p "$build_home"
    chown -R "$app:$app" "$install_dir"

    pushd "$install_dir/app" >/dev/null || ynh_die "Could not enter $install_dir/app"
        ynh_hide_warnings ynh_exec_as_app \
            HOME="$build_home" \
            UV_NO_CONFIG=1 \
            UV_CACHE_DIR="$build_home/uv-cache" \
            UV_PROJECT_ENVIRONMENT="$install_dir/venv" \
            UV_PYTHON_DOWNLOADS=never \
            UV_LINK_MODE=copy \
            "$install_dir/uv/uv" sync --frozen --no-dev --compile-bytecode \
                --python "$install_dir/python/bin/python3" \
                --extra messaging --extra web

        # Pre-compile the (editable) source tree: at runtime it is read-only
        ynh_hide_warnings ynh_exec_as_app "$install_dir/venv/bin/python" -m compileall -q -j 0 \
            -x '(node_modules|/tests/|/tests-js/)' "$install_dir/app" || true

        if [ "$enable_dashboard" -eq 1 ]; then
            hermes_build_dashboard
        fi
    popd >/dev/null || ynh_die "popd failed"

    ynh_safe_rm "$build_home"
    hermes_lock_install_dir
}

# Build the dashboard SPA into $install_dir/app/hermes_cli/web_dist
hermes_build_dashboard() {
    local build_home pnpm_version
    build_home="$(hermes_build_home)"
    pnpm_version=$(jq -r '.packages.pnpm.version' "$install_dir/app/pm/lock.json")
    [[ "$pnpm_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || ynh_die "Could not read the pnpm version pinned by upstream (pm/lock.json)"

    # Node.js comes from the "nodejs" resource of the manifest (PATH already set)
    # Upstream refuses any pnpm other than the one pinned in pm/lock.json
    ynh_hide_warnings ynh_exec_as_app \
        HOME="$build_home" \
        npm_config_cache="$build_home/npm-cache" \
        npm_config_store_dir="$build_home/pnpm-store" \
        CI=1 \
        HERMES_WEB_BUILD_LIGHT=1 \
        npm exec --yes "pnpm@$pnpm_version" -- install --frozen-lockfile --filter "web..."
    ynh_hide_warnings ynh_exec_as_app \
        HOME="$build_home" \
        npm_config_cache="$build_home/npm-cache" \
        npm_config_store_dir="$build_home/pnpm-store" \
        CI=1 \
        HERMES_WEB_BUILD_LIGHT=1 \
        npm exec --yes "pnpm@$pnpm_version" -- --filter web run build

    [ -f "$install_dir/app/hermes_cli/web_dist/index.html" ] || ynh_die "The dashboard build did not produce hermes_cli/web_dist/index.html"

    hermes_patch_dashboard_subpath

    # Drop the build-only dependencies
    local node_modules_dir
    while IFS= read -r -d '' node_modules_dir; do
        ynh_safe_rm "$node_modules_dir"
    done < <(find "$install_dir/app" -type d -name node_modules -prune -print0)
}

# Sub-path installs (e.g. /hermes): Hermes rewrites the asset URLs of index.html and of the
# CSS from X-Forwarded-Prefix, but Vite's module-preload helper in the JS bundle still loads
# chunks from "/assets/...". Make that helper honour the prefix Hermes injects at runtime
# (window.__HERMES_BASE_PATH__, empty at the root), otherwise lazy pages such as the chat fail.
hermes_patch_dashboard_subpath() {
    local js patched=0
    # shellcheck disable=SC2016 # backticks are part of the JS pattern
    local helper='(`modulepreload`,[A-Za-z_$][A-Za-z0-9_$]*=function\(([A-Za-z_$]+)\)\{return)`/`\+\2\}'
    for js in "$install_dir/app/hermes_cli/web_dist/assets/"*.js; do
        if grep -qE "$helper" "$js"; then
            sed -i -E "s#$helper#\1(window.__HERMES_BASE_PATH__||\`\`)+\`/\`+\2}#" "$js"
            patched=1
        fi
    done
    if [ "$patched" -eq 0 ]; then
        ynh_print_warn "Could not adapt the dashboard's module preloading to sub-path installs: some dashboard pages may not load if Hermes is installed on a sub-path."
    fi
}

# Runtime: the app user can read but never modify its own code
hermes_lock_install_dir() {
    chown -R root:"$app" "$install_dir"
    chmod -R u=rwX,g=rX,o= "$install_dir"
}

# Private data: memory, skills, sessions, logs, .env, config.yaml
hermes_secure_data_dir() {
    mkdir -p "$data_dir"
    chown -R "$app:$app" "$data_dir"
    chmod 750 "$data_dir"
    find "$data_dir" -maxdepth 1 -type f \( -name '.env' -o -name 'auth.json' -o -name '*.token' -o -name 'config.yaml' \) \
        -exec chmod 600 {} +
}

# Seed .env and config.yaml on first install only: afterwards they belong to
# the admin and to Hermes itself (hermes setup / the dashboard edit them).
hermes_seed_config() {
    if [ ! -f "$data_dir/.env" ]; then
        install -o "$app" -g "$app" -m 600 /dev/null "$data_dir/.env"
        if [ -f "$install_dir/app/.env.example" ]; then
            cat "$install_dir/app/.env.example" > "$data_dir/.env"
        fi
    fi
    if [ ! -f "$data_dir/config.yaml" ]; then
        install -o "$app" -g "$app" -m 600 /dev/null "$data_dir/config.yaml"
    fi
    # 1.0.7~ynh1 kept the token in /etc/$app, which for app=hermes is Hermes' own managed scope
    # (/etc/hermes): an unreadable /etc/hermes makes Hermes refuse to start. Only remove it if it
    # is the directory this package created.
    if [ -f "/etc/$app/dashboard.env" ] && [ "$(find "/etc/$app" -mindepth 1 | wc -l)" -eq 1 ]; then
        ynh_safe_rm "/etc/$app"
    fi
    # Session token for the dashboard, read by systemd (root) before the sandbox starts.
    # Never /etc/$app: /etc/hermes is Hermes' managed configuration scope.
    mkdir -p "/etc/$app-ynh"
    chmod 700 "/etc/$app-ynh"
    install -o root -g root -m 600 /dev/null "/etc/$app-ynh/dashboard.env"
    echo "HERMES_DASHBOARD_SESSION_TOKEN=$dashboard_token" > "/etc/$app-ynh/dashboard.env"
}

# The CLI wrapper used by admins ("sudo /var/www/hermes/hermes setup")
hermes_add_cli_wrapper() {
    ynh_config_add --template="hermes-cli.sh" --destination="$install_dir/hermes"
    chmod 750 "$install_dir/hermes"
}

hermes_remove_dashboard_service() {
    if [ -e "/etc/systemd/system/$app-dashboard.service" ]; then
        yunohost service remove "$app-dashboard"
    fi
    ynh_config_remove_systemd "$app-dashboard"
}

# nginx: reverse proxy to the dashboard, or a static notice when it is disabled.
# The conf contains the dashboard session token, so it is readable by root only.
hermes_add_nginx_config() {
    local nginx_conf="/etc/nginx/conf.d/$domain.d/$app.conf"

    if [ "$enable_dashboard" -eq 1 ]; then
        ynh_config_add_nginx
    else
        ynh_config_add --template="nginx-disabled.conf" --destination="$nginx_conf"
        if [ "$path" != "/" ]; then
            ynh_replace --match="^#sub_path_only" --replace="" --file="$nginx_conf"
        fi
    fi
    chown root:root "$nginx_conf"
    chmod 600 "$nginx_conf"
    ynh_store_file_checksum "$nginx_conf"
    ynh_systemctl --service=nginx --action=reload
}

hermes_start_services() {
    ynh_systemctl --service="$app" --action=restart \
        --log_path="$data_dir/logs/gateway.log" --wait_until="Press Ctrl\\+C to stop" --timeout=300
    if [ "$enable_dashboard" -eq 1 ]; then
        ynh_systemctl --service="$app-dashboard" --action=restart \
            --log_path=systemd --wait_until="HERMES_DASHBOARD_READY" --timeout=300
    fi
}

hermes_stop_services() {
    ynh_systemctl --service="$app-dashboard" --action=stop --log_path=systemd
    ynh_systemctl --service="$app" --action=stop --log_path=systemd
}
