# PostgreSQL is a vendor-maintained runtime image; no application compilation is needed.
FROM postgres:16-alpine
COPY init.sql /docker-entrypoint-initdb.d/001-init.sql
