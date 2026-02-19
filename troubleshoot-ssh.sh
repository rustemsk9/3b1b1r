#!/bin/bash
# SSH Troubleshooting Script - Run on iMac

echo "======================================"
echo "SSH Connection Troubleshooting"
echo "======================================"
echo ""

CONTAINER_NAME="manim-server"

echo "1. Checking if container is running..."
echo "--------------------------------------"
if docker ps | grep -q "$CONTAINER_NAME"; then
    echo "✓ Container is running"
    docker ps | grep "$CONTAINER_NAME"
else
    echo "✗ Container is not running!"
    echo "Checking stopped containers:"
    docker ps -a | grep "$CONTAINER_NAME"
    echo ""
    echo "Try starting it with: docker start $CONTAINER_NAME"
    exit 1
fi

echo ""
echo "2. Checking container logs..."
echo "--------------------------------------"
docker logs --tail 50 "$CONTAINER_NAME"

echo ""
echo "3. Checking SSH daemon status inside container..."
echo "--------------------------------------"
docker exec "$CONTAINER_NAME" ps aux | grep sshd

echo ""
echo "4. Testing SSH configuration..."
echo "--------------------------------------"
docker exec "$CONTAINER_NAME" /usr/sbin/sshd -t

echo ""
echo "5. Checking port mapping..."
echo "--------------------------------------"
docker port "$CONTAINER_NAME"

echo ""
echo "6. Checking if SSH is listening on port 2727..."
echo "--------------------------------------"
docker exec "$CONTAINER_NAME" netstat -tlnp 2>/dev/null | grep 2727 || \
docker exec "$CONTAINER_NAME" ss -tlnp 2>/dev/null | grep 2727 || \
echo "netstat/ss not available, checking processes..."

echo ""
echo "7. Checking file permissions..."
echo "--------------------------------------"
docker exec "$CONTAINER_NAME" ls -la /home/manimuser/.ssh/ 2>/dev/null || echo "No .ssh directory"

echo ""
echo "8. Attempting to restart SSH daemon..."
echo "--------------------------------------"
docker exec "$CONTAINER_NAME" pkill sshd
sleep 1
docker exec "$CONTAINER_NAME" /usr/sbin/sshd -D -e &
sleep 2

echo ""
echo "9. Checking if SSH is now running..."
echo "--------------------------------------"
docker exec "$CONTAINER_NAME" ps aux | grep sshd

echo ""
echo "======================================"
echo "Diagnostics Complete"
echo "======================================"
echo ""
echo "If SSH daemon is not running, try:"
echo "  docker restart $CONTAINER_NAME"
echo ""
echo "Or rebuild container:"
echo "  docker stop $CONTAINER_NAME"
echo "  docker rm $CONTAINER_NAME"
echo "  ./setup-ssh.sh"
