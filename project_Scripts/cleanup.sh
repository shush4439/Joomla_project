#!/bin/bash

echo "Starting cleanup process..."

# Stop containers if running
echo "Stopping containers if they exist..."
docker stop proj-joomla proj-mysql 2>/dev/null || true

# Remove containers if they exist
echo "Removing containers..."
docker rm proj-joomla proj-mysql 2>/dev/null || true

# Remove Docker network if it exists
echo "Removing Docker network ProjN..."
docker network rm ProjN 2>/dev/null || true

# Optional: remove uncompressed DB SQL files (but not .gz backups!)
echo "Cleaning up temporary SQL files (not gzipped backups)..."
find ./backupfiles -type f -name "*.sql" -delete

# Optional: remove other temporary files (add more patterns if needed)
# find ./backupfiles -type f -name "*.tmp" -delete

echo "Cleanup completed! Backup files are preserved."

