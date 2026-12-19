# Velloo container deployment

This fork packages Velloo for a single-host deployment behind the host's Nginx:

- Canvas: `https://desgin.by9700.dev` (HTTP Basic Auth at Nginx)
- Render origin: `https://desgin.by9700.dev:4401` (a separate browser origin)
- Remote MCP for a local Windows/macOS/Linux agent: `https://desgin.by9700.dev/mcp`
  (dedicated bearer token at Nginx)
- Loopback upstreams: canvas `127.0.0.1:4400`, render server `127.0.0.1:4402`,
  MCP `127.0.0.1:4403`
- Persistent project data: Docker volume `velloo_velloo-data`

The public-origin mode is opt-in through `VELLOO_PUBLIC_ORIGIN`,
`VELLOO_PUBLIC_RENDER_ORIGIN`, and `VELLOO_RENDER_PORT`. Without those
variables Velloo retains its upstream loopback-only behavior.

## GitHub Actions release

`.github/workflows/container-release.yml` type checks and tests the public-origin
changes, builds the image, smoke-tests the container, and attaches a signed
checksum plus the compressed Docker image to a GitHub Release:

- `velloo-image-linux-amd64.tar.gz`
- `velloo-image-linux-amd64.tar.gz.sha256`

## Server layout

Copy `docker-compose.yml`, `deploy.sh`, and `nginx/desgin.by9700.dev.conf` into
`/opt/velloo-deploy`, create `/opt/velloo-deploy/.htpasswd`, install the Nginx
site, then run `./deploy.sh`.

