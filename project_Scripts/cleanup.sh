#!/bin/bash

echo "Starting cleanup process..."

# Stop containers if running
echo "Stopping containers if they exist..."
docker stop proj-joomla proj-mysql 2>/dev/null || true

# Remove containers if they exist
echo "Removing containers..."
docker rm proj-joomla proj-mysql 2>/dev/null || true

echo "Removing related Docker volumes..."
docker volume rm proj-mysql-data proj-joomla-data 2>/dev/null || true

# Remove Docker network if it exists
echo "Removing Docker network ProjN..."
docker network rm ProjN 2>/dev/null || true

echo "Cleanup completed! Backup files are preserved."

