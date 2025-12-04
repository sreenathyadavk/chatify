#!/bin/bash

# Update and install dependencies
sudo apt update
sudo apt install -y docker.io docker-compose

# Build and run containers
docker compose up -d --build

echo "Deployment complete! Access the application at http://<YOUR_IP>"
