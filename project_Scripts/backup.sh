#!/bin/bash
BACKUP_DIR="./backupfiles"
DATE=$(date +"%Y%m%d_%H%M%S")
mkdir -p "$BACKUP_DIR"
echo "Backing up MySQL database..."
docker exec proj-mysql sh -c 'exec mysqldump -uroot -p"my-secret-pw" proj_sql' | gzip > "$BACKUP_DIR/db_backup_$DATE.sql.gz"
echo "Backing up Joomla files..."
docker cp proj-joomla:/var/www/html "$BACKUP_DIR/joomla_files_$DATE"
echo "Backup completed!"
echo "Backup files are located at: $BACKUP_DIR"
