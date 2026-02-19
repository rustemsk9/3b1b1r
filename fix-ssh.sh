#!/bin/bash
# Quick Fix Script - Rebuild and Restart Container
# Run this on your iMac to fix the SSH connection issue

set -e

echo "======================================"
echo "Manim Docker SSH - Quick Fix"
echo "======================================"
echo ""

CONTAINER_NAME="manim-server"
IMAGE_NAME="my-manim-ssh"

echo "This script will:"
echo "1. Stop the current container"
echo "2. Remove the current container"
echo "3. Rebuild the Docker image with fixes"
echo "4. Start a new container with correct port mapping"
echo ""
read -p "Continue? (y/n): " confirm

if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo "Aborted."
    exit 0
fi

echo ""
echo "Step 1: Stopping container..."
docker stop "$CONTAINER_NAME" 2>/dev/null || echo "Container not running"

echo ""
echo "Step 2: Removing container..."
docker rm "$CONTAINER_NAME" 2>/dev/null || echo "Container already removed"

echo ""
echo "Step 3: Rebuilding image with fixed SSH configuration..."
docker build -t "$IMAGE_NAME" --build-arg MANIM_PASS=manim123 .

echo ""
echo "Step 4: Starting new container with correct port mapping..."
docker run -d \
    --name "$CONTAINER_NAME" \
    --restart unless-stopped \
    -p 2727:22 \
    -v "/Users/rsatimov/Downloads/mnm:/home/manimuser/manim" \
    "$IMAGE_NAME"

echo ""
echo "Step 5: Waiting for container to start..."
sleep 3

echo ""
echo "Step 6: Checking container status..."
if docker ps | grep -q "$CONTAINER_NAME"; then
    echo "✓ Container is running!"
else
    echo "✗ Container failed to start"
    echo "Checking logs:"
    docker logs "$CONTAINER_NAME"
    exit 1
fi

echo ""
echo "Step 7: Verifying SSH daemon..."
sleep 2
docker exec "$CONTAINER_NAME" ps aux | grep sshd | grep -v grep

echo ""
echo "Step 8: Getting network info..."
IMAC_IP=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || echo "UNKNOWN")

echo ""
echo "======================================"
echo "Fix Complete!"
echo "======================================"
echo ""
echo "From your MacBook Pro, try connecting:"
echo "  ssh -p 2727 manimuser@$IMAC_IP"
echo ""
echo "Password: manim123"
echo ""
echo "Test command:"
echo "  ssh -p 2727 manimuser@$IMAC_IP 'manim --version'"
echo ""
