# Ghost CMS Docker image for Sitez Platform
# Optimized for Cloud Run deployment with MySQL and R2 storage

FROM ghost:5-alpine

# Install dependencies for health check and process management
RUN apk add --no-cache curl su-exec

# Set working directory
WORKDIR /var/lib/ghost

# Install ghost-storage-adapter-s3 for Cloudflare R2 support
RUN su-exec node npm install ghost-storage-adapter-s3

# Create storage adapter directory and link
RUN mkdir -p /var/lib/ghost/content/adapters/storage && \
    ln -s /var/lib/ghost/node_modules/ghost-storage-adapter-s3 /var/lib/ghost/content/adapters/storage/s3

# Copy custom entrypoint script
COPY docker-entrypoint.sh /usr/local/bin/sitez-entrypoint.sh
RUN chmod +x /usr/local/bin/sitez-entrypoint.sh

# Copy production configuration (static defaults only — dynamic config comes from env vars)
COPY config.production.json /var/lib/ghost/config.production.json

# Health check endpoint
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:2368/ghost/api/v4/admin/site/ || exit 1

# Expose Ghost port
EXPOSE 2368

# Use custom entrypoint
ENTRYPOINT ["/usr/local/bin/sitez-entrypoint.sh"]
CMD ["node", "current/index.js"]
