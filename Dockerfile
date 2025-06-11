# Stage 1: Build the application
FROM node:20-alpine AS builder
WORKDIR /app/CesiZen-Client
COPY CesiZen-Client/package*.json ./
RUN npm install
COPY CesiZen-Client ./
RUN npm run build -- --configuration production

# Stage 2: Optimized production image
FROM nginx:alpine
# Remove default config
RUN rm -f /etc/nginx/conf.d/default.conf
# Configure environment
ENV NGINX_ROOT_PATH=/etc/nginx
ENV APP_ROOT_PATH=/usr/share/nginx/html
ENV NGINX_LOG_PATH=/var/log/nginx
ENV NGINX_CONF_PATH=$NGINX_ROOT_PATH/conf.d
# Copy nginx configuration
COPY nginx/nginx.conf $NGINX_ROOT_PATH/
COPY nginx/default.conf $NGINX_CONF_PATH/
# Copy build artifacts from builder
COPY --from=builder /app/CesiZen-Client/dist $APP_ROOT_PATH

# Security hardening
RUN mkdir -p /var/cache/nginx /var/run \
    && chown -R nginx:nginx $APP_ROOT_PATH /var/cache/nginx /var/run $NGINX_LOG_PATH \
    && chmod -R 755 $APP_ROOT_PATH /var/cache/nginx /var/run $NGINX_LOG_PATH \
    && find $APP_ROOT_PATH -type f -exec chmod 644 {} \;

USER nginx

♦HEALTHCHECK --interval=30s --timeout=3s \
  CMD curl -f http://localhost/ || exit 1