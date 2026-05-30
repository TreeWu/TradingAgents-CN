Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RootDir = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $RootDir

$EnvFile = if ($env:ENV_FILE) { $env:ENV_FILE } else { ".env.external" }
$ComposeFile = if ($env:COMPOSE_FILE) { $env:COMPOSE_FILE } else { "docker-compose.external.yml" }

docker --version | Out-Null
docker compose version | Out-Null

if (-not (Test-Path $EnvFile)) {
    Copy-Item ".env.external.example" $EnvFile
    Write-Host "Created $EnvFile from .env.external.example"
    Write-Host "Edit $EnvFile for your external MongoDB/Redis/OpenResty domain, then rerun this script."
    exit 1
}

New-Item -ItemType Directory -Force -Path "logs", "data" | Out-Null

docker compose --env-file $EnvFile -f $ComposeFile build --pull
docker compose --env-file $EnvFile -f $ComposeFile up -d --remove-orphans --force-recreate
docker compose --env-file $EnvFile -f $ComposeFile ps

$FrontendPort = if ($env:FRONTEND_PORT) { $env:FRONTEND_PORT } else { "3000" }
$BackendPort = if ($env:BACKEND_PORT) { $env:BACKEND_PORT } else { "8000" }

Write-Host ""
Write-Host "Deployment complete."
Write-Host "Frontend: http://127.0.0.1:$FrontendPort"
Write-Host "Backend:  http://127.0.0.1:$BackendPort"
Write-Host "Configure OpenResty to proxy / to the frontend port and /api to the backend port."
