# Docker Compose deployment with external Redis, MongoDB, and OpenResty

This branch adds a lightweight compose path for servers that already provide:

- MongoDB
- Redis
- OpenResty or another public HTTP reverse proxy

The compose file starts only the application containers:

- `backend`: FastAPI on container port `8000`
- `frontend`: static Vue build on container port `80`

By default both services bind to `127.0.0.1` on the host, so OpenResty remains
the only public entrypoint.

## First deployment

```bash
git checkout codex-external-services-docker-deploy
cp .env.external.example .env.external
vi .env.external
./scripts/deploy_external.sh
```

The first run of `deploy_external.sh` also creates `.env.external` if it is
missing and stops so you can edit secrets and service addresses.

Important fields in `.env.external`:

```env
MONGODB_HOST=host.docker.internal
MONGODB_PORT=27017
MONGODB_USERNAME=admin
MONGODB_PASSWORD=change_me
MONGODB_DATABASE=tradingagentscn
MONGODB_AUTH_SOURCE=admin

REDIS_HOST=host.docker.internal
REDIS_PORT=6379
REDIS_PASSWORD=change_me
REDIS_DB=0

BACKEND_BIND_HOST=127.0.0.1
BACKEND_PORT=8000
FRONTEND_BIND_HOST=127.0.0.1
FRONTEND_PORT=3000
```

Use `host.docker.internal` when MongoDB/Redis run directly on the Docker host.
Use a LAN IP or DNS name if they run on another server.

## Rebuild and redeploy every time

After pulling new code on the server:

```bash
git pull
./scripts/deploy_external.sh
```

The script runs:

```bash
docker compose --env-file .env.external -f docker-compose.external.yml build --pull
docker compose --env-file .env.external -f docker-compose.external.yml up -d --remove-orphans --force-recreate
```

## OpenResty example

Keep the frontend API base empty:

```env
VITE_API_BASE_URL=
```

Then proxy `/api` to the backend and everything else to the frontend:

```nginx
server {
    listen 80;
    server_name your-domain.com;

    location /api/ {
        proxy_pass http://127.0.0.1:8000/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

If you access the frontend container directly without OpenResty, set
`VITE_API_BASE_URL` before building, for example:

```env
VITE_API_BASE_URL=http://127.0.0.1:8000
```
