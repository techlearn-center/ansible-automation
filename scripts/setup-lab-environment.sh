#!/bin/bash
echo "Setting up Ansible Lab Environment..."
echo ""

# Check Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker Desktop first."
    exit 1
fi

echo "✅ Docker found: $(docker --version)"

# Start containers
echo ""
echo "Starting lab containers..."
docker compose up -d --build

echo ""
echo "Waiting for containers to be ready..."
sleep 5

# Verify
echo ""
echo "Verifying containers..."
docker compose ps

echo ""
echo "✅ Lab environment is ready!"
echo ""
echo "Connect to the control node:"
echo "  docker exec -it control-node bash"
