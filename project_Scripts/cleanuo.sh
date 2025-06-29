#!/bin/bash

BACKUP_DIR="./backupfiles"

echo "Stopping containers..."
docker stop proj-joomla proj-mysql

echo "Removing Joomla container..."
docker rm proj-joomla

echo "Removing MySQL container..."
docker rm proj-mysql

echo "Removing network ProjN..."
docker network rm ProjN

echo "Removing backup files..."
rm -rf "$BACKUP_DIR"

echo "Cleanup completed! Environment reset to initial state."
