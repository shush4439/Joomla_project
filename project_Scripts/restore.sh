#!/bin/bash

BACKUP_DIR="./backupfiles"

echo "Starting restore process..."

DB_GZ_FILE=$(ls -t $BACKUP_DIR/db_backup_*.sql.gz | head -n 1)
if [ -z "$DB_GZ_FILE" ]; then
  echo "No database backup file found!"
  exit 1
fi
echo "Using database backup: $DB_GZ_FILE"

DB_SQL_FILE="${DB_GZ_FILE%.gz}"
gunzip -c "$DB_GZ_FILE" > "$DB_SQL_FILE"
if [ $? -ne 0 ]; then
  echo "Failed to extract database backup!"
  exit 1
fi

echo "Restoring database..."
docker exec -i proj-mysql sh -c 'exec mysql -uroot -p"my-secret-pw" proj_sql' < "$DB_SQL_FILE"
if [ $? -ne 0 ]; then
  echo "Database restore failed!"
  exit 1
fi

LATEST_JOOMLA_DIR=$(ls -dt $BACKUP_DIR/joomla_files_* | head -n 1)
if [ -z "$LATEST_JOOMLA_DIR" ]; then
  echo "No Joomla files backup directory found!"
  exit 1
fi
echo "Restoring Joomla files from $LATEST_JOOMLA_DIR ..."
docker cp "$LATEST_JOOMLA_DIR/." proj-joomla:/var/www/html
if [ $? -ne 0 ]; then
  echo "Joomla files restore failed!"
  exit 1
fi

echo "Fixing file permissions..."
docker exec proj-joomla chown -R www-data:www-data /var/www/html

echo "Cleaning up temporary files..."
rm "$DB_SQL_FILE"

echo "Removing installation folder if it exists..."
docker exec proj-joomla rm -rf /var/www/html/installation

echo "Restore completed successfully!"

