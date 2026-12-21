# Build stage
FROM node:20-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm install --no-audit --no-fund
COPY . .
RUN npm run build

# Runtime stage: only static assets and Nginx
FROM nginx:1.27-alpine AS runtime
RUN addgroup -S app && adduser -S app -G app \
    && mkdir -p /var/cache/nginx /var/run \
    && chown -R app:app /var/cache/nginx /var/run /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 8080
USER app
CMD ["nginx", "-g", "daemon off;"]
