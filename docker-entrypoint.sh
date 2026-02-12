#!/bin/bash
set -e

# Sitez Platform Ghost Entrypoint Script
# Ghost reads dynamic config (url, database, storage) from env vars using
# its native double-underscore override mechanism (e.g. database__connection__host).

# Wait for database to be ready
DB_HOST="${database__connection__host}"
DB_PORT="${database__connection__port:-3306}"

if [ -n "$DB_HOST" ]; then
    echo "Waiting for database at $DB_HOST:$DB_PORT..."

    max_attempts=30
    attempt=1

    while [ $attempt -le $max_attempts ]; do
        if nc -z "$DB_HOST" "$DB_PORT" 2>/dev/null; then
            echo "Database is ready!"
            break
        fi

        echo "Attempt $attempt/$max_attempts: Database not ready, waiting..."
        sleep 2
        attempt=$((attempt + 1))
    done

    if [ $attempt -gt $max_attempts ]; then
        echo "Warning: Could not connect to database, proceeding anyway..."
    fi
fi

# Ensure content directory has correct permissions
chown -R node:node /var/lib/ghost/content 2>/dev/null || true

# Run Ghost as node user
exec su-exec node "$@"
