# FastCGI C Microservice & Nginx Reverse Proxy (Docker)

[![CI](https://github.com/hulkar04/devops-nginx-docker/actions/workflows/ci.yml/badge.svg)](https://github.com/hulkar04/devops-nginx-docker/actions/workflows/ci.yml)

## Overview

A containerized DevOps project demonstrating how to compile and serve a minimal **C FastCGI** application behind **Nginx** using **spawn-fcgi**, hardened for production with a non-root container user, stripped SUID/SGID binaries, health checks, and a multi-container **Docker Compose** reverse-proxy topology.

## Architecture

```text
Client (:80)
   │
   ▼
[proxy: nginx:stable]  ──(proxy_pass http://app:81)──▶  [app: Nginx (:81) + spawn-fcgi (:8080) + C FastCGI binary]
```

## Tech Stack

- **Application:** C (`fcgi_stdio.h`), `spawn-fcgi`
- **Web Server / Proxy:** Nginx (`nginx:stable` & Debian Bookworm Slim)
- **Containerization:** Docker, Docker Compose
- **Linting & Verification:** Hadolint, Docker Compose validation, HTTP smoke tests
- **CI/CD:** GitHub Actions

## Project Structure

```text
devops-nginx-docker/
├── .github/workflows/ci.yml
├── .hadolint.yaml
├── .gitignore
├── Dockerfile                  # Standard single-container FastCGI + Nginx image
├── part5/
│   └── Dockerfile              # Hardened non-root image with HEALTHCHECK
├── docker-compose.yml          # Multi-container app + Nginx reverse proxy stack
├── proxy/
│   └── nginx.conf              # Reverse proxy config (port 8080 -> app:81)
└── server/
    ├── server.c                # Minimal FastCGI HTTP responder
    └── nginx/
        └── nginx.conf          # FastCGI upstream (:8080) & /status endpoint (:81)
```

## Security Hardening (`part5/Dockerfile`)

- Removes build-time toolchain packages (`gcc`, `libc6-dev`, `libfcgi-dev`) after compiling `server.c`.
- Creates and runs as a dedicated non-privileged system user (`appuser`).
- Strips SUID/SGID permission bits across the container filesystem.
- Defines an explicit Docker `HEALTHCHECK` probing Nginx `stub_status` on `/status`.

## How to Run / Test

Build and start the multi-container stack:

```bash
docker compose up -d --build
```

Verify the reverse proxy and FastCGI application response:

```bash
curl -i http://localhost:80/
```

Stop and clean up containers:

```bash
docker compose down
```

Build the standalone Docker images individually:

```bash
docker build -f Dockerfile -t fastcgi-nginx:standard .
docker build -f part5/Dockerfile -t fastcgi-nginx:hardened .
```

## CI Pipeline

The GitHub Actions workflow (`.github/workflows/ci.yml`) runs on every push and pull request to `main`:
1. **Lint:** Checks both Dockerfiles with Hadolint and validates `docker-compose.yml`.
2. **Build & Smoke Test:** Builds both Docker images, starts the Docker Compose stack, and verifies HTTP `200` with the expected `"Hello, World!"` payload.
