#!/bin/bash

BACKUP_DIR="./backupfiles"
LATEST_DB=$(ls -t $BACKUP_DIR/db_backup_*.sql.gz 2>/dev/null | head -1)
LATEST_FILES=$(ls -td $BACKUP_DIR/joomla_files_* 2>/dev/null | head -1)

if [ -z "$LATEST_DB" ] || [ -z "$LATEST_FILES" ]; then
  echo "Backup files not found!"
  exit 1
fi

echo "Stopping containers..."
docker stop proj-joomla proj-mysql

echo "Restoring MySQL database..."
gunzip < "$LATEST_DB" | docker exec -i proj-mysql sh -c 'mysql -uroot -p"my-secret-pw" proj_sql'

echo "Restoring Joomla files..."
docker cp "$LATEST_FILES" proj-joomla:/var/www/html

echo "Starting containers..."
docker start proj-mysql proj-joomla

echo "Restore completed!"

