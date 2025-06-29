#!/bin/bash

NETWORK_NAME="ProjN"

# Create network if it doesn't exist
if ! docker network ls | grep -q "$NETWORK_NAME"; then
  docker network create "$NETWORK_NAME"
  echo "Network $NETWORK_NAME created."
else
  echo "Network $NETWORK_NAME already exists."
fi

# Run MySQL container
if ! docker ps -a --format '{{.Names}}' | grep -q "^proj-mysql$"; then
  docker run --name proj-mysql \
    --network "$NETWORK_NAME" \
    -e MYSQL_ROOT_PASSWORD=my-secret-pw \
    -e MYSQL_DATABASE=proj_sql \
    -e MYSQL_USER=proj_user \
    -e MYSQL_PASSWORD=proj_pass123 \
    -d mysql:5.7
  echo "MySQL container started."
else
  echo "MySQL container already exists."
fi

# Run Joomla container
if ! docker ps -a --format '{{.Names}}' | grep -q "^proj-joomla$"; then
  docker run --name proj-joomla \
    --network "$NETWORK_NAME" \
    -p 8080:80 \
    -d joomla
  echo "Joomla container started."
else
  echo "Joomla container already exists."
fi
