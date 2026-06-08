# Task reference

Run any task with `task <name>`. List all tasks with `task --list`.

---

## Runtime

### When to use which command

| Situation | Command |
|---|---|
| Fresh clone or after `runtime:wipe` | `runtime:setup` |
| Changed `docker-compose.yaml` or `docker-compose.override.yml` (ports, env, volumes) | `runtime:restart` |
| Changed anything in `./docker/` (Dockerfile, PHP/Apache/MySQL config, entrypoint) | `runtime:build` |

### Commands

| Task | Description |
|---|---|
| `runtime:setup` | Full setup from scratch — builds images and installs WordPress. Use after a fresh clone or `runtime:wipe`. |
| `runtime:build` | Rebuild all images from scratch (`--no-cache`) and recreate containers. |
| `runtime:up` | Start all services. |
| `runtime:up:app` | Start the `app` service only. |
| `runtime:up:db` | Start the `app-db` service only. |
| `runtime:down` | Stop and remove all containers. |
| `runtime:down:app` | Stop the `app` service only. |
| `runtime:down:db` | Stop the `app-db` service only. |
| `runtime:restart` | Recreate and restart all services. Picks up changes from compose files. |
| `runtime:restart:app` | Recreate and restart the `app` service only. |
| `runtime:restart:db` | Recreate and restart the `app-db` service only. |
| `runtime:wipe` | **Destructive.** Removes all containers and volumes (`docker compose down -v`). Prompts for confirmation. |

---

## Shell

| Task | Description |
|---|---|
| `shell:app` | Open an interactive bash shell in the `app` container (as root). |
| `shell:db` | Open an interactive bash shell in the `app-db` container. |

---

## IDE

| Task | Description |
|---|---|
| `ide:datasource` | Generate `.idea/dataSources.xml` and `.idea/dataSources.local.xml` from the running `app-db` container. PhpStorm picks these up automatically. |

---

## WP-CLI

| Task | Description |
|---|---|
| `wp:create` | Full WordPress setup on an empty database — runs `wp:core:download`, `wp:core:config`, `wp:core:install`, `wp:configure` in sequence. |
| `wp:core:download` | Download WordPress core files to `/var/www/html`. |
| `wp:core:config` | Generate `wp-config.php` using database credentials read from the `app-db` container. |
| `wp:core:install` | Run the WordPress installer using `WP_ENV_*` and `SERVER_NAME` environment variables defined in `docker-compose.override.yml`. |
| `wp:configure` | Post-install configuration that `wp core install` can't do itself — runs `docker/app/scripts/wp-cli/configure.sh` in the container, passing `WP_ENV_LANG` to install and activate the requested language pack (skipped for the default `en_US`). |
| `wp:info` | Print WP-CLI version, PHP version, and paths. |
