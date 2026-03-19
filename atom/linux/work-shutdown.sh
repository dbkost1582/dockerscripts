#!/bin/bash
pushd atom
COMPOSE_FILE="docker/docker-compose.dev.yml"

docker compose -f "$COMPOSE_FILE" down -v
popd
