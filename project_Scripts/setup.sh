#!/bin/bash

NETWORK_NAME="ProjN"
MYSQL_VOLUME="mysql_data"

if ! docker network ls | grep -q "$NETWORK_NAME"; then
  docker network create "$NETWORK_NAME"
  echo "Network $NETWORK_NAME created."
else
  echo "Network $NETWORK_NAME already exists."
fi

if ! docker volume ls | grep -q "$MYSQL_VOLUME"; then
  docker volume create "$MYSQL_VOLUME"
  echo "Docker volume $MYSQL_VOLUME created."
else
  echo "Docker volume $MYSQL_VOLUME already exists."
fi

run_or_start_container() {
  CONTAINER_NAME=$1
  RUN_COMMAND=$2

  if ! docker ps -a --format '{{.Names}}' | grep -q "^$CONTAINER_NAME$"; then
    echo "Starting container $CONTAINER_NAME..."
    eval "$RUN_COMMAND"
  else
    STATUS=$(docker inspect -f '{{.State.Status}}' $CONTAINER_NAME)
    if [ "$STATUS" != "running" ]; then
      echo "Starting existing container $CONTAINER_NAME..."
      docker start $CONTAINER_NAME
    else
      echo "Container $CONTAINER_NAME already running."
    fi
  fi
}

run_or_start_container "proj-mysql" "docker run --name proj-mysql --network $NETWORK_NAME \
  -v $MYSQL_VOLUME:/var/lib/mysql \
  -e MYSQL_ROOT_PASSWORD=my-secret-pw \
  -e MYSQL_DATABASE=proj_sql \
  -e MYSQL_USER=proj_user \
  -e MYSQL_PASSWORD=proj_pass123 \
  -d mysql:8.0"

docker run --name proj-joomla --network $NETWORK_NAME \
  -p 8080:80 \
  -e JOOMLA_DB_HOST=proj-mysql \
  -e JOOMLA_DB_USER=proj_user \
  -e JOOMLA_DB_PASSWORD=proj_pass123 \
  -e JOOMLA_DB_NAME=proj_sql \
  -d joomla

