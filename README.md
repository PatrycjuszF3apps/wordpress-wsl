# Wordpress WSL boilerplate

A simple, easy-to-configure local WordPress development environment with a focus on seamless operation under WSL2.

> **Early-stage project.** Updates may introduce breaking changes. Use experimentally — not for production.

## Requirements

- Docker + Docker Compose
- [Task](https://taskfile.dev/docs/installation) (recommended)
- WSL2 (Windows) or Linux

## Quick start

1. Copy the configuration sample and adjust it to your needs:

   ```bash
   cp docker-compose.override.yml.sample docker-compose.override.yml
   ```

   Edit `docker-compose.override.yml` to set ports, WordPress credentials, server name, and database settings. Set `UID`/`GID` to match your WSL2 user (`id -u`, `id -g`). This file is gitignored and will not be committed.

2. Build images and install WordPress:

   ```bash
   task runtime:setup
   ```

## Access modes

Configure `ports` and `APP_PORT` to the same value in `docker-compose.override.yml`:

| `ports` | `APP_PORT` | `SERVER_NAME` | WordPress URL |
|---|---|---|---|
| `80:80` | `80` | `wp-site.local` | `http://wp-site.local` |
| `80:80` | `80` | _(empty)_ | `http://localhost` |
| `8282:8282` | `8282` | _(empty)_ | `http://localhost:8282` |

Apache listens on `APP_PORT` inside the container, so the port is consistent end-to-end — no URL rewriting needed.

## Common tasks

| Command | Description |
|---|---|
| `task runtime:setup` | Full setup from scratch — build images and install WordPress |
| `task runtime:build` | Rebuild all images and recreate containers |
| `task runtime:up` | Start all services |
| `task runtime:down` | Stop and remove all containers |
| `task runtime:restart` | Recreate and restart all services (picks up config changes) |
| `task runtime:wipe` | **Destructive** — remove all containers and volumes |
| `task shell:app` | Open shell in the app container |
| `task shell:db` | Open shell in the db container |
| `task wp:create` | Fresh WordPress setup (download core, config, install) |

Run `task --list` for the full list.

## When to use which runtime command

- **Config change** (`docker-compose.yaml`, ports, env, volumes) → `runtime:restart`
- **Image change** (`./docker/**`, Dockerfile, PHP/Apache config) → `runtime:build`

## License

MIT License

Copyright (c) 2026 Patrycjusz Marciniak

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
