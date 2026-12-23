<div align="center">

<img src="frontend/public/favicon.svg" alt="ClusterGate Logo" width="96"/>

<br/>

**Kubernetes Routing Gateway Platform**

Expose internal Kubernetes services over public domains with a secure management UI.

<br/>

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Node.js](https://img.shields.io/badge/Node.js-22%2B-339933?logo=node.js&logoColor=white)](https://nodejs.org)
[![Next.js](https://img.shields.io/badge/Next.js-16-black?logo=next.js)](https://nextjs.org)
[![TypeScript](https://img.shields.io/badge/TypeScript-5-3178C6?logo=typescript&logoColor=white)](https://www.typescriptlang.org)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)](docker-compose.yml)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-Helm%20%2B%20kubectl-326CE5?logo=kubernetes&logoColor=white)](k8s/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org)

<br/>

[Quick Start](#quick-start-local) · [API Docs](#api-documentation) · [Report a Bug](https://github.com/No749ah/ClusterGate/issues/new?template=bug_report.md) · [Request a Feature](https://github.com/No749ah/ClusterGate/issues/new?template=feature_request.md)

</div>

---

```
clustergate.example.com/r/webhook/XYZ  →  http://n8n.default.svc.cluster.local/webhook/XYZ
clustergate.example.com/r/langflow     →  http://langflow.default.svc.cluster.local
clustergate.example.com/r/api/v1       →  http://myservice.production.svc.cluster.local/v1
```

---

## Features

- **Routing Gateway** — Transparent HTTP proxy for Kubernetes internal services under `/r/` prefix
- **Route Management** — Guided 7-step create/edit wizard with a built-in target reachability check; test, publish, version, duplicate, import/export routes via UI; **archived routes** with restore/permanent-delete (per-org permissions); **bulk actions** (publish/deactivate/delete, set environment, move to group, add tags); **Copy-as-cURL** + JSON export; keyboard shortcuts on the route list (`/` search, `n` new, Ctrl/Cmd+A/C/V, Ctrl/Cmd+K shortcuts, Del); **pinned routes** (inline pin icon on the detail header) and **recent items** for quick jump-back; **redirect-rewriting** keeps upstream 3xx Locations under `/r/…`
- **Readable URLs** — Routes, groups and organizations use auto-generated slugs (`/routes/docs-proxy` instead of `/routes/cm…cuid`); when a slug carries a disambiguating suffix it's hidden behind `?id=` so the path stays readable; old id-based URLs still resolve so bookmarks don't break
- **Navigation polish** — Browser tab title shows the current page/entity, list filters + active tab persist in the URL (bookmarkable, shareable), tag and environment chips filter the list on click, list pages have sticky headers, cached rows-per-page selection, and `X–Y of Z` pagination; dashboard tiles and analytics charts deep-link with the right filter pre-applied; smart 404 page suggests close matches
- **Honest error classification** — Status taxonomy splits into six buckets so 4xx/404 doesn't inflate your error rate: `success` · `client` (4xx) · `throttled` (429) · `maintenance` · `degraded` (circuit breaker) · `error` (upstream 5xx + proxy/SSL/network/gateway-auth failure). Used everywhere — dashboard Error Rate, route Success Rate, analytics charts, /activity filter
- **Activity log** — Free-text search across path/IP/error, date-range, **live tail** (2s auto-refresh), multi-select route + method filters, clickable status/method/route cells that toggle the filter, request/response detail as a modal
- **Environment Labels** — Tag routes as Production / Staging / Development with colored badges and a list filter
- **WebSocket Proxy** — Native WebSocket upgrade support via `http-proxy` for WS/WSS routes
- **Load Balancing** — Round-robin (shared across replicas), weighted, and failover strategies with multiple targets per route
- **Circuit Breaker** — Automatic failure detection (CLOSED/OPEN/HALF_OPEN) with configurable thresholds
- **Response & Request Streaming** — Per-route response streaming (SSE / chunked / n8n token streams) and optional unbuffered request streaming for large uploads; non-JSON bodies pass through unchanged
- **Per-Route API Keys** — Generate scoped (read-only/full), expiring keys with usage + last-IP tracking; revoke/regenerate; sent via `X-API-Key`. Optional global "require API key by default" policy
- **Upstream Authentication** — Forward a key/token the target needs (e.g. n8n) with a one-click connection test before saving; n8n targets are auto-detected (chatInput + sessionId)
- **Route Groups** — Organize routes with shared path prefixes and inherited default settings
- **Request/Response Transforms** — Set/remove headers, rewrite JSON bodies, map status codes, modify query params
- **Multi-Tenant** — Organizations with teams, role-based membership (Owner/Admin/Member), route + analytics scoping
- **Two-Factor Authentication** — TOTP-based 2FA with recovery codes, single-use login token, and per-user brute-force lockout
- **Analytics Dashboard** — Latency trends (p50/p95/p99), error rates, traffic heatmap, status distribution (org-scoped for non-admins)
- **Security** — JWT auth (httpOnly cookies), bcrypt, CSRF (double-submit cookie), **per-session management** (list active sessions with device/IP/last-seen, revoke individually or "sign out all others") plus global tokenVersion revocation, generated per-route API keys / Basic / Bearer, **route secrets encrypted at rest (AES-256-GCM)**, HA rate limiting, IP allowlists, **HMAC webhook signature verification** (`X-Hub-Signature-256` / `X-Webhook-Signature`), CORS, SSRF guard, password policy
- **Configurable Health Checks** — Per-route method/path/body and interval (5 min / 15 min / 1 h / 12 h / 24 h); POST + body and n8n auto-`chatInput`/`sessionId`; auto HTTPS→HTTP fallback
- **Deletion Safety** — Published routes can't be deleted (deactivate first); routes can be marked **Protected (production)** to require typing the exact name before deletion
- **Automatic Migrations** — Pending DB migrations applied on startup (Helm, raw manifests, and self-update)
- **Monitoring** — Paginated request logs (bodies redacted for VIEWER), error tracking, Prometheus metrics, **opt-in OpenTelemetry distributed tracing** (OTLP export, `traceparent` propagated to upstreams, trace IDs in logs), automated health checks, in-app notifications (dismissible) incl. API-key expiry warnings
- **Database Backups** — Create, download, restore, and manage backups from the UI (Prisma-based JSON export, no pg_dump needed)
- **API Documentation** — Interactive Swagger/OpenAPI docs at `/api/docs`
- **Incident Management** — Auto-detection from health checks and circuit breaker, timeline, severity levels, manual creation
- **Change Requests** — Approval workflow (PENDING → APPROVED → APPLIED or REJECTED), per-organization toggle
- **Achievement System** — 17 unlockable badges with rarity tiers (common/rare/epic/legendary)
- **Live Traffic Map** — Canvas-based Mercator projection with SSE real-time traffic visualization, GeoIP lookup
- **Request Sanitizer** — PII masking (emails, credit cards, SSNs, phone numbers, IBANs) with custom regex patterns
- **Route Version Diff** — Side-by-side comparison of route configuration changes
- **Org-Scoped Routes** — Routes belong to organizations; non-admin users only see their org's routes
- **Dark Mode UI** — Modern, responsive Next.js frontend with shadcn/ui, PWA installable
- **CI/CD** — GitHub Actions pipeline with type-check, Vitest tests (140+), Docker build validation, and a **security workflow** (npm audit, Trivy filesystem/secret scan, CodeQL)
- **Kubernetes-native** — Kubernetes manifests + Helm chart + HPE PCAI support

---

## Tech Stack

| Layer       | Technology                               |
|-------------|------------------------------------------|
| Frontend    | Next.js 16, TypeScript, Tailwind CSS, shadcn/ui, Recharts, TanStack Query |
| Backend     | Node.js 22, TypeScript, Express.js, Prisma |
| Database    | PostgreSQL 16                            |
| Auth        | JWT (httpOnly cookies, 7 days), bcrypt, TOTP 2FA, CSRF, session revocation |
| Proxy       | axios + http-proxy (WebSocket)           |
| Docs        | Swagger UI (swagger-jsdoc + swagger-ui-express) |
| Metrics     | Prometheus (prom-client)                 |
| Logging     | Winston + daily rotate                   |
| Infra       | Docker, Kubernetes, Helm                 |

---

## Quick Start (Local)

### Prerequisites
- Docker + Docker Compose
- Node.js 22+
- npm

### 1. Clone & configure

```bash
git clone https://github.com/No749ah/ClusterGate.git
cd ClusterGate

cp .env.example .env
# Edit .env — at minimum set:
#   JWT_SECRET (generate: openssl rand -base64 64)
#   POSTGRES_PASSWORD
```

### 2. Start with Docker Compose

```bash
docker compose up -d
```

> Database migrations run **automatically** on backend startup (`AUTO_MIGRATE=true`). To apply them manually instead, set `AUTO_MIGRATE=false` and run `docker compose exec backend npm run db:migrate`.

### 3. Open the UI

| Service       | URL                                    |
|---------------|----------------------------------------|
| Frontend      | http://localhost:3000                  |
| Backend API   | http://localhost:3001                  |
| API Docs      | http://localhost:3001/api/docs         |
| Health        | http://localhost:3001/api/health/ready |

### First-time Setup

On the first visit, a **Setup Wizard** will prompt you to create your administrator account. There are no default credentials — you choose your own email and password during setup.

---

## Local Development (without Docker)

### Backend

```bash
cd backend
npm install
cp ../.env.example .env.local   # set DATABASE_URL etc.

# Run migrations
npx prisma migrate dev
npx prisma generate

# Start dev server (hot reload)
npm run dev
```

### Frontend

```bash
cd frontend
npm install

# Start dev server
npm run dev
```

---

## Architecture

```
Internet
    |
    v
Ingress (nginx / Istio)
    |
    +---> /api/*  ---------> clustergate-backend:3001
    |                            |
    |                            +-- Auth API (login, 2FA, setup)
    |                            +-- Route Management API
    |                            +-- Analytics API
    |                            +-- Logs / Audit API
    |                            +-- Users / Notifications API
    |                            +-- Backup API
    |                            +-- Incidents / Change Requests API
    |                            +-- Traffic Map / Sanitizer API
    |                            +-- System / Update API
    |                            +-- Swagger UI (/api/docs)
    |
    +---> /r/*  -----------> clustergate-backend:3001
    |                            |
    |                            +-- Proxy Engine
    |                                   |
    |                                   v
    |                         Internal K8s Services
    |                         (*.svc.cluster.local)
    |
    +---> /*  -------------> clustergate-frontend:3000
                                (Next.js UI)
```

### Proxy Route Prefix

All proxy routes use the `/r/` prefix to cleanly separate proxied traffic from API and frontend routes:

- `/r/my-service/*` — proxied to the target Kubernetes service
- `/api/*` — backend API endpoints
- `/*` — frontend UI

This ensures correct routing through Kubernetes ingress, Istio, and enterprise security policies.

### Proxy Flow

```
Public Request
  clustergate.example.com/r/webhook/xyz
        |
        v
  Ingress routes /r/* to backend
        |
        v
  Match route by path prefix (longest match)
        |
        +-- Check: isActive, status=PUBLISHED
        +-- Check: circuit breaker state (CLOSED/OPEN/HALF_OPEN)
        +-- Check: maintenance mode
        +-- Check: IP allowlist
        +-- Check: rate limit (if enabled)
        +-- Enforce: route-level auth (generated API key / Basic / Bearer)
        +-- Validate: webhook secret (if configured)
        +-- Apply: request transforms (headers, query params, body)
        +-- Apply: header add/remove rules
        +-- Inject: upstream auth (decrypted at use)
        +-- Apply: path rewrite rules
        +-- Select target (load balancer: round-robin/weighted/failover)
        +-- Forward to target URL — buffered or streamed (or WebSocket upgrade)
              |
              v
        n8n.default.svc.cluster.local/webhook/xyz
              |
              v
        Apply: response transforms (headers, status codes, body)
              |
              v
        Return response + update circuit breaker state
```

---

## Configuration

### Environment Variables (Backend)

| Variable                | Required | Default   | Description                          |
|-------------------------|----------|-----------|--------------------------------------|
| `DATABASE_URL`          | Yes      | —         | PostgreSQL connection string         |
| `JWT_SECRET`            | Yes      | —         | JWT signing secret (min 32 chars)    |
| `JWT_EXPIRES_IN`        | No       | `7d`      | JWT token lifetime                   |
| `ENCRYPTION_KEY`        | Yes (production) | dev only: derived from `JWT_SECRET` | Key for encrypting route secrets at rest (AES-256-GCM), min 32 chars. Required when `NODE_ENV=production` — the backend refuses to start without it. Keep stable; required to restore secret backups across instances |
| `PORT`                  | No       | `3001`    | Backend HTTP port                    |
| `NODE_ENV`              | No       | `development` | Environment                     |
| `ALLOWED_ORIGINS`       | No       | `http://localhost:3000` | CORS origins (comma-sep) |
| `TRUST_PROXY`           | No       | `1`       | Trusted proxy hops, or `false` for direct internet exposure (prevents `X-Forwarded-For` spoofing of IP allowlists / rate limits) |
| `AUTO_MIGRATE`          | No       | `true`    | Apply pending DB migrations on startup |
| `PROXY_TIMEOUT`         | No       | `30000`   | Proxy timeout in ms                  |
| `PROXY_BODY_LIMIT`      | No       | `50mb`    | Max proxied request body size (raw passthrough) |
| `PROXY_STREAM_REQUESTS` | No       | `false`   | Stream request bodies unbuffered to the target (large uploads) |
| `API_CLIENT_TOKEN_REQUIRED` | No   | `true`    | Require the UI client token on cookie-authenticated API calls, so apps exposed under `/r/` on the same host cannot use the admin session. Only set `false` for debugging |
| `LOG_LEVEL`             | No       | `info`    | Winston log level                    |
| `METRICS_ENABLED`       | No       | `true`    | Enable Prometheus metrics            |
| `METRICS_SECRET`        | No       | —         | Secret for /metrics endpoint         |
| `RATE_LIMIT_WINDOW_MS`  | No       | `60000`   | Global API rate-limit window         |
| `RATE_LIMIT_MAX`        | No       | `100`     | Global API requests per window       |
| `AUTH_RATE_LIMIT_MAX`   | No       | `10`      | Auth endpoint requests per window    |
| `LOG_RETENTION_DAYS`    | No       | `90`      | Days to keep request logs            |
| `LOG_BODY_LIMIT`        | No       | `65536`   | Max characters of a request/response body kept per log entry |
| `LOG_STREAM_BODY_LIMIT` | No       | `262144`  | Same for streamed responses (SSE/NDJSON frames carry protocol overhead) |
| `BACKUP_CRON_ENABLED`   | No       | `false`   | Enable scheduled DB backups          |
| `BACKUP_CRON_SCHEDULE`  | No       | `0 3 * * *` | Backup cron schedule               |
| `BACKUP_RETENTION_COUNT`| No       | `10`      | Backups to retain                    |
| `OTEL_ENABLED`          | No       | `false`   | Enable OpenTelemetry distributed tracing |
| `OTEL_SERVICE_NAME`     | No       | `clustergate-backend` | Service name reported in traces |
| `OTEL_EXPORTER_OTLP_ENDPOINT` | No | `http://localhost:4318` | OTLP/HTTP collector base URL (SDK appends `/v1/traces`) |
| `TARGET_DENY_DEFAULTS`  | No       | `true`    | Block route targets on loopback, the Kubernetes API and ClusterGate's own database |
| `TARGET_DENY_EXTRA`     | No       | —         | Extra blocked route targets (comma-sep hosts, `*.suffix`, IPs, CIDRs) |
| `CLUSTER_DOMAIN`        | No       | `cluster.local` | Cluster DNS domain used to recognise `svc.namespace.svc.<domain>` targets |

> Per-route rate limiting is backed by Postgres so limits are correct across replicas (HA). Route secrets (auth values, upstream credentials, webhook secrets) are encrypted at rest.

---

## Route Configuration Reference

### Basic Route

```json
{
  "name": "n8n Webhooks",
  "publicPath": "/r/webhook",
  "targetUrl": "http://n8n.default.svc.cluster.local/webhook",
  "methods": ["POST"],
  "status": "PUBLISHED",
  "isActive": true
}
```

### Advanced Route with Headers & Auth

```json
{
  "name": "Protected Internal API",
  "publicPath": "/r/api/v1",
  "targetUrl": "http://myservice.production.svc.cluster.local/v1",
  "methods": ["GET", "POST", "PUT", "DELETE"],
  "timeout": 15000,
  "retryCount": 3,
  "retryDelay": 1000,
  "stripPrefix": false,
  "addHeaders": {
    "X-Forwarded-By": "ClusterGate",
    "X-Internal-Auth": "my-internal-token"
  },
  "removeHeaders": ["X-User-Id"],
  "requireAuth": true,
  "authType": "BEARER",
  "authValue": "my-api-token",
  "ipAllowlist": ["10.0.0.0/8", "192.168.1.100"],
  "corsEnabled": true,
  "corsOrigins": ["https://app.example.com"],
  "webhookSecret": "wh_secret_abc123",
  "status": "PUBLISHED",
  "isActive": true,
  "tags": ["production", "v1"]
}
```

---

## API Documentation

ClusterGate provides interactive API documentation via Swagger UI:

- **Swagger UI**: `/api/docs` — interactive API explorer
- **OpenAPI JSON**: `/api/docs.json` — raw OpenAPI spec

### API Endpoints Overview

#### Authentication
```
GET  /api/auth/setup-status       Check if initial setup is complete
POST /api/auth/setup              Create first admin account (first-run only)
POST /api/auth/login              Login with email/password
POST /api/auth/2fa/verify         Verify 2FA code during login
POST /api/auth/2fa/setup          Initiate 2FA setup (authenticated)
POST /api/auth/2fa/enable         Verify and enable 2FA (authenticated)
POST /api/auth/2fa/disable        Disable 2FA (requires password)
POST /api/auth/logout             Logout (revokes the current session)
GET  /api/auth/me                 Get current user
POST /api/auth/change-password    Change password
GET  /api/auth/sessions           List active sessions (device/IP/last-seen)
DELETE /api/auth/sessions/:id     Revoke a specific session
POST /api/auth/sessions/revoke-others  Sign out all other sessions
```

#### Routes
```
GET    /api/routes                 List routes (with filters, pagination, tag search)
POST   /api/routes                 Create route
GET    /api/routes/:id             Get route details
PUT    /api/routes/:id             Update route
DELETE /api/routes/:id             Delete route (soft)
POST   /api/routes/:id/publish     Publish route
POST   /api/routes/:id/deactivate  Deactivate route
POST   /api/routes/:id/duplicate   Duplicate route
POST   /api/routes/:id/test        Test route (with optional auth skip)
GET    /api/routes/:id/health      Check target health
GET    /api/routes/:id/versions    Version history
POST   /api/routes/:id/versions/:vId/restore  Restore version
GET    /api/routes/:id/logs        Request logs for route
GET    /api/routes/:id/stats       Stats for route
GET    /api/routes/:id/uptime      Uptime statistics
POST   /api/routes/bulk/publish    Bulk publish routes
POST   /api/routes/bulk/deactivate Bulk deactivate routes
POST   /api/routes/bulk/update     Bulk set environment / move to group / add tags
POST   /api/routes/bulk/delete     Bulk delete routes
POST   /api/routes/import          Import routes JSON
GET    /api/routes/export          Export routes JSON
GET    /api/routes/check-path      Check if public path is available
POST   /api/routes/test-connection Probe a target before saving (n8n-aware)
GET    /api/routes/api-key-policy   Get global "require API key" policy
PUT    /api/routes/api-key-policy   Set global "require API key" policy (admin)
```

#### Analytics
```
GET /api/analytics/overview            Overview metrics (p50/p95/p99, error rate)
GET /api/analytics/latency-trend       Latency time-series
GET /api/analytics/error-trend         Error rate time-series
GET /api/analytics/heatmap             Traffic heatmap (day x hour)
GET /api/analytics/slowest             Slowest routes
GET /api/analytics/status-distribution Status code distribution
```

#### Logs
```
GET    /api/logs                All logs (filterable)
GET    /api/logs/errors         Recent errors
DELETE /api/logs/cleanup        Cleanup old logs (admin)
```

#### Users
```
GET    /api/users               List users (active + inactive) (admin)
POST   /api/users               Create user (admin)
PUT    /api/users/:id           Update user (admin)
DELETE /api/users/:id           Soft-delete user (admin)
POST   /api/users/:id/restore   Restore inactive user (admin)
POST   /api/users/:id/disable-2fa  Disable user's 2FA (admin)
POST   /api/users/:id/reset-password  Reset password (admin)
```

#### Audit Logs
```
GET    /api/audit                Audit log entries (admin, filterable)
```

#### Route Targets (Load Balancing)
```
GET    /api/routes/:id/targets           List targets for route
POST   /api/routes/:id/targets           Add target
PUT    /api/routes/:id/targets/:tid      Update target
DELETE /api/routes/:id/targets/:tid      Delete target
```

#### Transform Rules
```
GET    /api/routes/:id/transforms        List transform rules for route
POST   /api/routes/:id/transforms        Create transform rule
PUT    /api/routes/:id/transforms/:rid   Update transform rule
DELETE /api/routes/:id/transforms/:rid   Delete transform rule
```

#### Route Groups
```
GET    /api/route-groups                 List route groups
GET    /api/route-groups/:id             Get route group
POST   /api/route-groups                 Create route group
PUT    /api/route-groups/:id             Update route group
DELETE /api/route-groups/:id             Delete route group
POST   /api/route-groups/:id/routes/:rid Assign route to group
DELETE /api/route-groups/:id/routes/:rid Remove route from group
```

#### Organizations & Teams
```
GET    /api/organizations                List organizations
GET    /api/organizations/:id            Get organization details
POST   /api/organizations                Create organization
PUT    /api/organizations/:id            Update organization
DELETE /api/organizations/:id            Delete organization
POST   /api/organizations/:id/members    Add member
PUT    /api/organizations/:id/members/:uid  Update member role
DELETE /api/organizations/:id/members/:uid  Remove member
GET    /api/organizations/:id/teams      List teams
POST   /api/organizations/:id/teams      Create team
PUT    /api/organizations/:oid/teams/:tid   Update team
DELETE /api/organizations/:oid/teams/:tid   Delete team
POST   /api/organizations/:oid/teams/:tid/members      Add team member
DELETE /api/organizations/:oid/teams/:tid/members/:uid  Remove team member
```

#### API Keys
```
GET    /api/routes/:id/api-keys          List API keys (with usage + scope)
POST   /api/routes/:id/api-keys          Create API key (name, expiry, scope)
POST   /api/routes/:id/api-keys/:kid/revoke  Revoke API key
DELETE /api/routes/:id/api-keys/:kid     Delete API key
```
Generated keys are hashed at rest, scoped (`READ`/`FULL`), optionally expiring, and authenticate inbound proxy requests via the `X-API-Key` header.

#### Backups
```
POST   /api/backups                  Create backup
GET    /api/backups                  List backups
POST   /api/backups/:name/restore    Restore backup
GET    /api/backups/:name/download   Download backup
DELETE /api/backups/:name            Delete backup
```

#### Incidents
```
GET    /api/incidents                List incidents (filter by status, routeId)
GET    /api/incidents/:id            Get incident details with timeline
POST   /api/incidents                Create incident manually
PATCH  /api/incidents/:id/status     Update incident status
PATCH  /api/incidents/:id/dismiss    Dismiss incident (false positive)
DELETE /api/incidents/:id            Delete incident (admin)
POST   /api/incidents/:id/events     Add timeline event/note
```

#### Change Requests
```
GET    /api/change-requests              List change requests
GET    /api/change-requests/pending-count Pending count
GET    /api/change-requests/check/:routeId Check if route has pending CR
GET    /api/change-requests/:id          Get change request details
POST   /api/change-requests              Create change request
POST   /api/change-requests/:id/approve  Approve and apply
POST   /api/change-requests/:id/reject   Reject with comment
DELETE /api/change-requests/:id          Delete a resolved change request (admin)
```

#### Achievements
```
GET    /api/achievements             List all achievements with unlock status
GET    /api/achievements/count       Total achievement count
POST   /api/achievements/party       Trigger party mode achievement
```

#### Traffic & Sanitizer
```
GET    /api/traffic/live             SSE stream of live traffic with GeoIP data
GET    /api/traffic/map              Aggregated traffic by country/city
GET    /api/traffic/sanitizer        Get sanitizer configuration (admin)
PUT    /api/traffic/sanitizer        Update sanitizer configuration (admin)
POST   /api/traffic/sanitizer/test   Test sanitizer on sample text (admin)
```

#### Notifications
```
GET    /api/notifications            List notifications
GET    /api/notifications/count      Unread notification count
POST   /api/notifications/:id/read   Mark notification as read
POST   /api/notifications/read-all   Mark all as read
DELETE /api/notifications/:id        Dismiss a notification
DELETE /api/notifications            Clear all read notifications
```

#### System
```
GET  /api/system/update-status        Check for updates (cached)
POST /api/system/update-check         Force update check
POST /api/system/update               Apply update (SSE streaming progress)
GET  /api/system/release-notes        Fetch GitHub release notes for a tag
POST /api/system/health-check         Trigger manual health check
POST /api/system/cleanup-logs         Cleanup old request logs
POST /api/system/cleanup-health-checks  Cleanup old health checks
POST /api/system/cleanup-audit-logs   Cleanup old audit logs
POST /api/system/force-logout-all     Revoke all sessions (admin)
```

#### Health & Metrics
```
GET /api/health/live    Liveness probe (always 200)
GET /api/health/ready   Readiness probe (checks DB)
GET /api/health/status  System status (version, uptime, memory, routes)
GET /metrics            Prometheus metrics
```

---

## Kubernetes Deployment

### Using kubectl

```bash
# 1. Create namespace
kubectl apply -f k8s/namespace.yaml

# 2. Configure secrets (IMPORTANT: update values first!)
vi k8s/secrets.yaml
kubectl apply -f k8s/secrets.yaml

# 3. Apply ConfigMap
kubectl apply -f k8s/configmap.yaml

# 4. Deploy PostgreSQL
kubectl apply -f k8s/postgres/
kubectl wait --for=condition=ready pod -l app=postgres -n clustergate --timeout=120s

# 5. Run database migrations (one-time job)
kubectl run migrate \
  --image=ghcr.io/no749ah/clustergate-backend:latest \
  --namespace=clustergate \
  --env="DATABASE_URL=$(kubectl get secret clustergate-secrets -n clustergate -o jsonpath='{.data.DATABASE_URL}' | base64 -d)" \
  --command -- npm run db:migrate
# 6. Deploy backend + frontend
kubectl apply -f k8s/backend/
kubectl apply -f k8s/frontend/

# 7. Apply RBAC
kubectl apply -f k8s/rbac.yaml

# 8. Configure ingress (update host in ingress.yaml first)
vi k8s/ingress/ingress.yaml
kubectl apply -f k8s/ingress/

# 9. Watch rollout
kubectl rollout status deployment/clustergate-backend -n clustergate
kubectl rollout status deployment/clustergate-frontend -n clustergate
```

### Using Helm

```bash
# 1. Create the encryption key once, and back it up (see "Encryption key" below)
kubectl create namespace clustergate
kubectl create secret generic clustergate-encryption -n clustergate \
  --from-literal=ENCRYPTION_KEY="$(openssl rand -hex 32)"

# 2. Install
helm upgrade --install clustergate ./helm/clustergate \
  --namespace clustergate \
  --set ingress.host=clustergate.example.com \
  --set backend.secrets.existingEncryptionKeySecret.name=clustergate-encryption \
  --set backend.secrets.jwtSecret=$(openssl rand -base64 64) \
  --set backend.secrets.metricsSecret=$(openssl rand -base64 32) \
  --set postgres.credentials.password=$(openssl rand -base64 32) \
  --wait

# Check status
helm status clustergate -n clustergate
```

#### Encryption key

The backend encrypts route secrets with `ENCRYPTION_KEY` and does not start in production without it. The chart ships no default and never generates a key: if none is configured, the installation stops with an error. Configure it in one of two ways:

| Value | Use |
| ----- | --- |
| `backend.secrets.existingEncryptionKeySecret.name` / `.key` | A Secret you created in the release namespace (recommended, also for Sealed Secrets, External Secrets and Argo CD). `.key` defaults to `ENCRYPTION_KEY` |
| `backend.secrets.encryptionKey` | The key itself. The chart stores it in the immutable Secret `<release>-encryption-key`, which is kept on `helm uninstall`, like the database volume |

Generate a key with `openssl rand -hex 32` (at least 32 characters) and **store a copy outside the cluster**. Without it, stored secrets cannot be read, not even from a backup.

**Upgrades never change the key.** The chart looks up the key the running installation uses, keeps it when nothing is configured, and refuses the upgrade when a different one is configured. This also works for keys that were set by hand before the chart supported them: in `backend.env`, on the Deployment, or in a Secret or ConfigMap the Deployment refers to.

Things to know:

- **Argo CD, `helm template` and client-side dry runs** cannot look into the cluster. The key has to be configured there, and it must be the one already in use. The chart cannot detect a different one if the key was set by hand before.
- **Helm 4** may stop with `conflict with "kubectl-set"` when the key was added to the Deployment with kubectl. Nothing has changed at that point. Run the upgrade again with `--force-conflicts`; the key stays the same.
- **Your own Secret** is not protected by the chart if you edit its content. Set `immutable: true` on it.
- **Installations without `ENCRYPTION_KEY`** that hold encrypted secrets (v1.8.3 or later, running before v1.9.0 or with `NODE_ENV` other than `production`) use `JWT_SECRET` as the key. Carry that value over, exactly as it is stored, *before* changing `JWT_SECRET`:

  ```bash
  kubectl create secret generic clustergate-encryption -n clustergate \
    --from-file=ENCRYPTION_KEY=<(kubectl get secret clustergate-secrets -n clustergate -o jsonpath='{.data.JWT_SECRET}' | base64 -d)
  ```

- **Replacing the key on purpose** (for example after a leak) loses all stored route secrets; they have to be entered again. Stored values are not re-encrypted. Delete the backend Deployment and every Secret that holds the old key, then upgrade with the new one.

---

## Security

### Two-Factor Authentication

ClusterGate supports TOTP-based two-factor authentication:

1. Enable 2FA from **Settings** — scan QR code with any authenticator app (Google Authenticator, Authy, 1Password, etc.)
2. 10 recovery codes are generated (shown once, store them safely)
3. Login requires both password and 6-digit TOTP code
4. Recovery codes can be used as fallback (each code is single-use)
5. Disable 2FA requires password confirmation
6. Admins can disable 2FA for any user via the Users page

### Session Security

- **Per-session management** — Each login is tracked as a session (device/user-agent, IP, created + last-seen). From **Account → Active Sessions** you can see every signed-in device and revoke one individually or "sign out all other sessions". The session id is carried in the JWT (`sid` claim) and validated on every request; expired/revoked sessions are pruned by a daily cron.
- **Global revocation** — Password change, admin reset, and force-logout-all still invalidate *all* of a user's sessions via `tokenVersion`
- **CSRF protection** — Double-submit cookie pattern (`cg_csrf` cookie + `X-CSRF-Token` header) on all state-changing requests
- **Same-origin isolation** — UI, `/api` and exposed apps under `/r/` can share one host. Cookie-authenticated API calls additionally need a client token (`X-CG-Client-Token`) that only the UI ever holds: it comes from the login response or from `/api/auth/resume`, a top-level navigation (verified via `Sec-Fetch-*`) that redirects into the UI with the token in the URL fragment. The UI keeps it in memory only and runs with `Cross-Origin-Opener-Policy: same-origin` and no framing, so scripts of an exposed app can neither fetch the token nor reach into a UI window. Proxied responses never carry a COOP or `Service-Worker-Allowed` header and cannot set `cg_*` cookies. Bearer-token API clients are unaffected
- **Per-route sandbox** — *Sandbox Pages* serves a route's pages with `Content-Security-Policy: sandbox …` (opaque origin), isolating them from ClusterGate and from other routes. Use it for untrusted apps; apps that need their own cookies, local storage, service workers or same-origin API calls will break under it
- **Password policy** — Min 12 chars, uppercase, lowercase, number, special character (enforced on all forms)
- **API versioning** — `X-API-Version: 1` header on all responses

### Webhook Signature Verification

Routes can require an HMAC-SHA256 signature on incoming requests. Set a **Webhook Secret** on the route (a "Generate" button creates a strong one), and ClusterGate validates the `X-Hub-Signature-256` (GitHub-style `sha256=<hmac>`) or `X-Webhook-Signature` header against the raw request body using a timing-safe comparison before proxying. Requests with a missing or invalid signature are rejected with `401`.

### Route Target Restrictions

Every route target (and every load-balancing target) is checked when a route is created or edited, when a change request is filed and applied, and on connection tests:

- **Always blocked:** cloud metadata endpoints, loopback (`localhost`, `127.0.0.0/8`, `::1`, `0.0.0.0`), the Kubernetes API (`kubernetes.default.svc…` and `KUBERNETES_SERVICE_HOST`) and ClusterGate's own database (the `DATABASE_URL` host and its addresses). Hostnames are resolved and every address is checked, and the proxy re-checks resolved IPs on every connection (HTTP and WebSocket), so DNS rebinding can't get around it. Add more with `TARGET_DENY_EXTRA` (for example your API server's node IPs or `10.0.0.0/8`); `TARGET_DENY_DEFAULTS=false` turns the built-in rules off.
- **Per organization:** a system admin can switch on *Allowed route targets* on an organization's page. Routes in that org may then only point at Kubernetes services in the listed namespaces (`svc.namespace.svc` or `svc.namespace.svc.cluster.local`) or at listed hosts (exact host, `*.example.com`, IP or CIDR; a hostname matches a CIDR only if all of its addresses are inside it). Moving a route into a restricted org re-checks its targets. Org owners can see the list but not change it. Existing routes keep running when the list is tightened; they are re-checked the next time their target is edited.

### Secrets at Rest

Route secrets — inbound auth values, upstream credentials, and webhook secrets — are encrypted with **AES-256-GCM** before being stored, using `ENCRYPTION_KEY` and decrypted only at point of use. `ENCRYPTION_KEY` is mandatory in production (the backend refuses to start without it); only in development is a key derived from `JWT_SECRET` as a fallback. Generated API keys are stored as SHA-256 hashes. Keep `ENCRYPTION_KEY` stable: changing it makes existing secrets unreadable, and the same value is required to restore a backup containing secrets onto a different instance (undecryptable secrets are cleared on restore with a warning). For Helm, see [Encryption key](#encryption-key).

### Production Checklist

- [ ] Create a strong admin password via the setup wizard
- [ ] Enable 2FA for all admin accounts
- [ ] Set a strong `JWT_SECRET` (min 64 chars, random)
- [ ] Set a dedicated `ENCRYPTION_KEY` (kept stable; same value needed to restore secret backups elsewhere)
- [ ] Set `TRUST_PROXY=false` if ClusterGate is exposed directly to the internet (no ingress/LB in front)
- [ ] Set a strong `POSTGRES_PASSWORD`
- [ ] Enable TLS via cert-manager or bring your own certs
- [ ] Apply NetworkPolicies (`k8s/ingress/networkpolicy.yaml`)
- [ ] Keep the per-IP rate limits on the ingress (`limit-rps`, `limit-connections`) and put a CDN/WAF in front for public exposure — application-level limits alone don't stop distributed or volumetric DDoS
- [ ] Apply RBAC (`k8s/rbac.yaml`)
- [ ] Configure `ALLOWED_ORIGINS` to your exact frontend URL
- [ ] Use Sealed Secrets or External Secrets Operator instead of plain k8s Secrets
- [ ] Enable audit logging (enabled by default)
- [ ] Set up monitoring alerts on error rate metrics
- [ ] Review IP allowlists for sensitive routes
- [ ] Mark critical/production routes as **Protected** so they can't be deleted by accident
- [ ] Enable route-level auth (API key / Basic / Bearer) for sensitive endpoints
- [ ] Enable webhook secrets for webhook routes
- [ ] Set up regular database backups

### Secret Management Recommendations

For production, use one of:
- **Sealed Secrets** (`kubeseal`) — encrypt secrets into Git
- **External Secrets Operator** — pull from Vault, AWS SSM, GCP Secret Manager
- **Vault Agent Injector** — inject secrets as files

---

## Monitoring

### Prometheus Metrics

Available at `/metrics` (protect with `METRICS_SECRET` header or IP allowlist):

| Metric                            | Type      | Description                    |
|-----------------------------------|-----------|--------------------------------|
| `http_requests_total`             | Counter   | HTTP requests by method/status |
| `http_request_duration_seconds`   | Histogram | HTTP request duration          |
| `proxy_requests_total`            | Counter   | Proxy requests by route/status |
| `proxy_request_duration_seconds`  | Histogram | Proxy request duration         |
| `active_routes_total`             | Gauge     | Active published routes        |

### Distributed Tracing (OpenTelemetry)

Tracing is **opt-in** and a complete no-op unless enabled. Set `OTEL_ENABLED=true` and point `OTEL_EXPORTER_OTLP_ENDPOINT` at an OTLP/HTTP collector (e.g. an OpenTelemetry Collector, Grafana Tempo, Jaeger, or Honeycomb):

```bash
OTEL_ENABLED=true
OTEL_SERVICE_NAME=clustergate-backend
OTEL_EXPORTER_OTLP_ENDPOINT=http://otel-collector:4318
```

When enabled, ClusterGate auto-instruments HTTP/Express, exports spans over OTLP, propagates the W3C `traceparent` header to proxied upstreams (so a request can be followed end-to-end across ClusterGate and the services it fronts), and attaches `trace_id` / `span_id` to every structured log line for log↔trace correlation.

### Analytics Dashboard

The built-in Analytics page provides:
- **Latency trends** — p50/p95/p99 percentiles over time
- **Error rate trends** — hourly error rate visualization
- **Traffic heatmap** — 7-day x 24-hour request volume matrix
- **Status distribution** — 2xx/3xx/4xx/5xx breakdown
- **Slowest routes** — ranked by average and p95 response time

Filter by specific route and time period (7/14/30 days).

---

## Directory Structure

```
clustergate/
+-- backend/                    # Express.js backend
|   +-- src/
|   |   +-- app.ts              # Application entry point
|   |   +-- config/             # Configuration
|   |   +-- cron/               # Scheduled jobs (health checks, updates, log cleanup)
|   |   +-- lib/                # Utilities (logger, jwt, metrics, swagger)
|   |   +-- middleware/         # Express middleware (auth, rate limit, audit, CSRF)
|   |   +-- prisma/             # Schema, migrations, seed
|   |   +-- proxy/              # Proxy handler (/r/ prefix)
|   |   +-- routes/             # API route handlers
|   |   +-- services/           # Business logic (analytics, backup, 2FA, etc.)
|   +-- Dockerfile
|   +-- package.json
|   +-- tsconfig.json
|
+-- frontend/                   # Next.js frontend
|   +-- src/
|   |   +-- app/                # Next.js App Router pages
|   |   |   +-- (auth)/         # Login page
|   |   |   +-- (dashboard)/    # Dashboard, Routes, Analytics, Settings, etc.
|   |   +-- components/         # React components
|   |   |   +-- ui/             # shadcn/ui base components
|   |   |   +-- layout/         # Sidebar, Header, CommandPalette
|   |   |   +-- routes/         # Route management (form, test panel, etc.)
|   |   |   +-- dashboard/      # Dashboard widgets
|   |   |   +-- common/         # Shared components
|   |   +-- hooks/              # Custom React hooks (TanStack Query)
|   |   +-- lib/                # API client, utilities
|   |   +-- types/              # TypeScript types
|   +-- Dockerfile
|   +-- package.json
|   +-- next.config.ts
|
+-- k8s/                        # Kubernetes manifests
|   +-- namespace.yaml
|   +-- configmap.yaml
|   +-- secrets.yaml
|   +-- rbac.yaml
|   +-- postgres/
|   +-- backend/
|   +-- frontend/
|   +-- ingress/
|
+-- helm/                       # Helm chart
|   +-- clustergate/
|       +-- Chart.yaml
|       +-- values.yaml
|       +-- templates/
|
+-- docker-compose.yml          # Local development
+-- .env.example                # Environment template
+-- .github/workflows/          # CI/CD (type-check, test, build, Docker)
+-- LICENSE                     # MIT License
+-- docs/                 # Project docs (contributing, security policy, code of conduct)
+-- README.md
```

---

## Development

### Database Commands

```bash
cd backend

# Create new migration
npx prisma migrate dev --name your-migration-name

# Apply migrations
npm run db:migrate

# Open Prisma Studio (DB browser)
npm run db:studio

# Regenerate Prisma client (after schema changes)
npm run db:generate
```

### Building for Production

```bash
# Backend
cd backend && npm run build

# Frontend
cd frontend && npm run build
```

### Building Docker Images

```bash
# Backend
docker build -t ghcr.io/no749ah/clustergate-backend:latest ./backend --target production

# Frontend
docker build -t ghcr.io/no749ah/clustergate-frontend:latest ./frontend --target production

# Push
docker push ghcr.io/no749ah/clustergate-backend:latest
docker push ghcr.io/no749ah/clustergate-frontend:latest
```

---

## Contributing

Contributions are welcome! Please read the [Contributing Guide](docs/CONTRIBUTING.md) before opening an issue or pull request.

[![Open Issues](https://img.shields.io/github/issues/No749ah/ClusterGate?color=ef4444)](https://github.com/No749ah/ClusterGate/issues)
[![Open PRs](https://img.shields.io/github/issues-pr/No749ah/ClusterGate?color=3b82f6)](https://github.com/No749ah/ClusterGate/pulls)

---

## Security Policy

Found a vulnerability? Please **do not** open a public issue. Follow the [Security Policy](docs/SECURITY.md) to report it privately.

---

## Code of Conduct

This project follows the [Contributor Covenant Code of Conduct](docs/CODE_OF_CONDUCT.md). By participating, you agree to uphold it.

---

## License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
