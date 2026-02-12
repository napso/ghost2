# Ghost CMS Template for Sitez Platform

A production-ready Ghost CMS template optimized for deployment on Google Cloud Run with MySQL database and Cloudflare R2 storage.

## Features

- Ghost 5.x on Alpine Linux (minimal image size)
- MySQL database connection via Ghost native env vars
- Cloudflare R2 storage adapter for media uploads
- Health check endpoint for Cloud Run
- Automatic database connection waiting
- Production-optimized configuration

## How Configuration Works

Ghost uses a double-underscore (`__`) convention to override nested config via environment variables. For example, `database__connection__host` maps to `config.database.connection.host`. The Sitez platform injects these env vars at deploy time — no config file templating needed.

The static `config.production.json` contains only defaults (server port, logging, pool sizes). All dynamic config (URL, database credentials, storage credentials) comes from env vars.

## Environment Variables

### Auto-injected by the Platform

These are set automatically when you create a Ghost app on Sitez:

| Variable | Description | Example |
|----------|-------------|---------|
| `url` | Full URL of your Ghost site | `https://myblog.nap.so` |
| `PORT` | Server port | `2368` |
| `NODE_ENV` | Node environment | `production` |
| `logging__transports` | Log output | `["stdout"]` |
| `logging__level` | Log verbosity | `info` |

### Database (auto-injected when MySQL is provisioned)

| Variable | Description | Example |
|----------|-------------|---------|
| `database__client` | Database client | `mysql` |
| `database__connection__host` | MySQL host | `10.0.0.1` |
| `database__connection__port` | MySQL port | `3306` |
| `database__connection__user` | MySQL username | `ghost_user` |
| `database__connection__password` | MySQL password | `secret123` |
| `database__connection__database` | MySQL database name | `ghost_db` |

### R2 Storage (auto-injected when storage is provisioned)

| Variable | Description | Example |
|----------|-------------|---------|
| `adapters__storage__active` | Storage adapter | `s3` |
| `adapters__storage__s3__accessKeyId` | R2 access key ID | `abc123...` |
| `adapters__storage__s3__secretAccessKey` | R2 secret access key | `xyz789...` |
| `adapters__storage__s3__bucket` | R2 bucket name | `my-ghost-media` |
| `adapters__storage__s3__region` | S3 region | `auto` |
| `adapters__storage__s3__endpoint` | R2 endpoint URL | `https://xxx.r2.cloudflarestorage.com` |
| `adapters__storage__s3__forcePathStyle` | Force path-style URLs | `true` |
| `adapters__storage__s3__assetHost` | Public URL for assets | `https://media.myblog.com` |

## Building Locally

```bash
docker build -t ghost-sitez .
```

## Running Locally

```bash
docker run -p 2368:2368 \
  -e url=http://localhost:2368 \
  -e database__connection__host=host.docker.internal \
  -e database__connection__user=ghost \
  -e database__connection__password=password \
  -e database__connection__database=ghost \
  ghost-sitez
```

## Cloud Run Deployment

This template is designed for automatic deployment via the Sitez platform. When you create a new app using this template:

1. A MySQL database is automatically provisioned
2. R2 storage bucket is created (if configured)
3. Environment variables are injected automatically using Ghost's native `__` format
4. The Ghost site is deployed to Cloud Run

## Health Check

The container includes a health check that verifies Ghost is responding:

```
GET /ghost/api/v4/admin/site/
```

Cloud Run uses this endpoint to determine container health.

## Storage

By default, Ghost stores media uploads in the container filesystem, which is ephemeral on Cloud Run. For production use, configure R2 storage to persist uploads.

The template includes `ghost-storage-adapter-s3` pre-installed and configured for Cloudflare R2 (S3-compatible).

## Database Migrations

Ghost automatically runs database migrations on startup. No manual intervention required.

## Customization

To customize your Ghost theme:

1. Fork this template repository
2. Add your theme to `content/themes/`
3. Deploy via Sitez

## Troubleshooting

### Container fails to start

Check that all required environment variables are set. The entrypoint script will wait up to 60 seconds for the database to become available.

### Media uploads fail

Ensure R2 credentials are correctly configured. Check that the R2 bucket exists and has proper CORS settings.

### Database connection errors

Verify the `database__connection__*` environment variables are set. Ensure the Cloud Run service has network access to the database.

## License

This template is part of the Sitez Platform. Ghost CMS is licensed under MIT.
