# QuickChart with Nginx and Cloudflare Tunnel

A Docker Compose setup for running [QuickChart](https://quickchart.io/) behind an Nginx proxy, with optional Cloudflare Tunnel for secure public access.

## Features

- **QuickChart**: Generate charts programmatically via API.
- **Nginx Proxy**: Handles API key authentication, caching, rate limiting, and request routing.
- **Cloudflare Tunnel**: Optional secure tunneling for production deployment (commented out by default).
- **No Custom Builds**: Uses official images with runtime configuration templating.

## Prerequisites

- Docker
- Docker Compose
- (For Cloudflare Tunnel) Cloudflare account and `cloudflared` CLI

## Quick Start

1. **Clone or download** this repository.

2. **Configure environment**:
   ```bash
   cp .env.example .env
   ```
   Edit `.env` and set:
   - `DOMAIN`: Your domain (e.g., `localhost` for local testing, or your public domain).
   - `API_KEY`: A secure API key for authentication.
   - `TUNNEL_TOKEN`: (Optional) Cloudflare tunnel token for production.

3. **Start the stack**:
   ```bash
   docker-compose up -d
   ```

4. **Test locally** (nginx port 8080):

   **Using bash/curl (Linux/macOS/WSL):**
   ```bash
   curl -H "X-API-Key: your_api_key" "http://localhost:8080/healthcheck"
   curl -H "X-API-Key: your_api_key" "http://localhost:8080/chart?c=%7Btype:%27bar%27,data:%7Blabels:%5B%27A%27%5D,datasets:%5B%7Bdata:%5B1%5D%7D%5D%7D%7D" -o chart.png
   ```

   **Using PowerShell:**
   ```powershell
   Invoke-WebRequest -Headers @{ "X-API-Key" = "your_api_key" } -Uri "http://localhost:8080/healthcheck"
   Invoke-WebRequest -Headers @{ "X-API-Key" = "your_api_key" } -Uri "http://localhost:8080/chart?c=%7Btype:%27bar%27,data:%7Blabels:%5B%27A%27%5D,datasets:%5B%7Bdata:%5B1%5D%7D%5D%7D%7D" -OutFile chart.png
   ```

## Configuration

### Environment Variables (.env)

- `DOMAIN`: Server name for nginx (e.g., `localhost` or `yourdomain.com`).
- `API_KEY`: API key for authentication.
- `TUNNEL_TOKEN`: Cloudflare tunnel token (leave empty for local-only).

### Nginx Configuration

- Main config: `nginx/nginx.conf`
- Template: `nginx/conf.d/quickchart.conf.template` (rendered at startup with env vars).
- Features: API key auth, caching, rate limiting.

### Cloudflare Tunnel (Optional)

1. Install `cloudflared` and login:
   ```bash
   cloudflared login
   ```

2. Create a tunnel:
   ```bash
   cloudflared tunnel create my-quickchart-tunnel
   ```

3. Copy credentials:
   ```bash
   cp ~/.cloudflared/<TUNNEL_ID>.json ./cloudflared/
   ```

4. Edit `cloudflared/config.yml` with your tunnel ID and domain.

5. Uncomment the `cloudflared` service in `docker-compose.yaml`.

6. Set `TUNNEL_TOKEN` in `.env` or use the credentials file.

## Usage

- **Chart Generation**: POST/GET to `/chart` with chart config in `c` parameter.
- **Health Check**: GET `/healthcheck` (requires API key).
- **Authentication**: Use `X-API-Key` header or `api_key` query param.

Example chart URL:
```
http://localhost:8080/chart?c={"type":"bar","data":{"labels":["A"],"datasets":[{"data":[1]}]}}
```

## Security Notes

- Keep `.env` and Cloudflare credentials out of version control.
- Use header-based auth for better cache efficiency.
- Consider Docker secrets or external auth for production.

## Troubleshooting

- Check logs: `docker-compose logs`
- Ensure QuickChart is healthy: `docker-compose ps`
- For 404s, verify nginx config rendering.

## Contributing

Feel free to open issues or PRs for improvements.