#!/bin/bash
clab destroy

cd ./netbox
echo "Destroying netbox..."
docker compose down
echo "Done. Check no services are running with 'docker ps'."
