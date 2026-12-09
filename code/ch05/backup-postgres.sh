#!/bin/sh
# Back up the taskboard PostgreSQL database with pg_dump.
# Usage: ./backup-postgres.sh [output-file]
# The dump file is written on the machine running this script.
set -e

NAMESPACE="${NAMESPACE:-taskboard}"
OUTPUT="${1:-taskboard-backup-$(date +%Y%m%d%H%M).sql}"

kubectl exec -n "$NAMESPACE" postgres-0 --   sh -c 'export PGPASSWORD="$POSTGRES_PASSWORD"; pg_dump -U "$POSTGRES_USER" -d taskboard'   > "$OUTPUT"

echo "Backup written to $OUTPUT"
ls -lh "$OUTPUT"
