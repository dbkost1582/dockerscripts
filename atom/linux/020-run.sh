#!/bin/bash
pushd atom
export COMPOSE_FILE="$PWD/docker/docker-compose.dev.yml"

docker compose up -d

echo wait vor atom to start
while true; do
    if docker compose ps atom | grep -q "Up"; then
	break
    fi
    echo "atom not ready yet..."
    sleep 5
done

echo "atom ist bereit"


# Wait for DB
until docker compose -f "$COMPOSE_FILE" exec -T percona mysqladmin ping -h"127.0.0.1" --silent; do
    echo "Waiting for Percona DB..."
    sleep 2
done

echo "Percona DB ist bereit!"

# Wait for Symfony
until docker compose exec -T atom php symfony -v >/dev/null 2>&1; do
    echo "Waiting for Symfony..."
    sleep 2
done

echo "Symfony is ready!"
# Execute the purge command in the running container
docker compose exec atom php -d memory_limit=-1 symfony tools:purge --demo	      
docker compose exec atom npm install
docker compose exec atom npm run build
docker compose restart atom_worker
 
popd
