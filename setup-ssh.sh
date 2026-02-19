#!/bin/bash
# Manim Docker SSH Setup Script
# Run this on your iMac to set up the container

set -e

echo "======================================"
echo "Manim Docker SSH Setup"
echo "======================================"
echo ""

# Configuration
IMAGE_NAME="my-manim-ssh"
CONTAINER_NAME="manim-server"
SSH_PORT="2727"
VOLUME_PATH="/Users/rsatimov/Downloads/mnm"

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker Desktop."
    exit 1
fi

echo "Step 1: Building Docker image..."
echo "--------------------------------------"

# Ask if user wants to use SSH key
read -p "Do you want to use SSH key authentication? (y/n): " use_key

if [ "$use_key" = "y" ] || [ "$use_key" = "Y" ]; then
    if [ -f "$HOME/.ssh/id_rsa.pub" ]; then
        echo "Using SSH public key from ~/.ssh/id_rsa.pub"
        SSH_PUB_KEY=$(cat "$HOME/.ssh/id_rsa.pub")
        docker build -t "$IMAGE_NAME" \
            --build-arg MANIM_PASS=manim123 \
            --build-arg SSH_PUB_KEY="$SSH_PUB_KEY" .
    else
        echo "Warning: SSH key not found. Falling back to password authentication."
        docker build -t "$IMAGE_NAME" --build-arg MANIM_PASS=manim123 .
    fi
else
    # Ask for custom password
    read -p "Enter password for manimuser (or press Enter for default 'manim123'): " custom_pass
    if [ -z "$custom_pass" ]; then
        custom_pass="manim123"
    fi
    
    docker build -t "$IMAGE_NAME" --build-arg MANIM_PASS="$custom_pass" .
fi

echo ""
echo "Step 2: Stopping old container (if exists)..."
echo "--------------------------------------"
docker stop "$CONTAINER_NAME" 2>/dev/null || true
docker rm "$CONTAINER_NAME" 2>/dev/null || true

echo ""
echo "Step 3: Starting new container..."
echo "--------------------------------------"
docker run -d \
    --name "$CONTAINER_NAME" \
    --restart unless-stopped \
    -p "$SSH_PORT:22" \
    -v "$VOLUME_PATH:/home/manimuser/manim" \
    "$IMAGE_NAME"

echo ""
echo "Step 4: Verifying container is running..."
echo "--------------------------------------"
sleep 2
if docker ps | grep -q "$CONTAINER_NAME"; then
    echo "✓ Container is running successfully!"
else
    echo "✗ Container failed to start. Check logs with: docker logs $CONTAINER_NAME"
    exit 1
fi

echo ""
echo "Step 5: Getting network information..."
echo "--------------------------------------"

# Get iMac IP addresses
echo "Your iMac's IP addresses:"
echo "  Ethernet: $(ipconfig getifaddr en0 2>/dev/null || echo 'Not connected')"
echo "  Wi-Fi:    $(ipconfig getifaddr en1 2>/dev/null || echo 'Not connected')"
echo ""

# Determine which IP to use
IMAC_IP=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || echo "UNKNOWN")

if [ "$IMAC_IP" = "UNKNOWN" ]; then
    echo "⚠ Warning: Could not determine IP address automatically."
    echo "Please check your network settings and find your iMac's IP address."
    echo ""
else
    echo "======================================"
    echo "Setup Complete!"
    echo "======================================"
    echo ""
    echo "Container Name: $CONTAINER_NAME"
    echo "Image Name: $IMAGE_NAME"
    echo "SSH Port: $SSH_PORT"
    echo "Volume Path: $VOLUME_PATH"
    echo ""
    echo "From your MacBook Pro, connect using:"
    echo "  ssh -p $SSH_PORT manimuser@$IMAC_IP"
    echo ""
    if [ "$use_key" = "y" ] || [ "$use_key" = "Y" ]; then
        echo "Authentication: SSH Key"
    else
        echo "Authentication: Password (default: manim123)"
    fi
    echo ""
    echo "Quick test:"
    echo "  ssh -p $SSH_PORT manimuser@$IMAC_IP 'manim --version'"
    echo ""
    echo "Add to your MacBook's ~/.ssh/config:"
    echo "  Host imac-manim"
    echo "      HostName $IMAC_IP"
    echo "      User manimuser"
    echo "      Port $SSH_PORT"
    echo ""
    echo "Then connect with: ssh imac-manim"
    echo ""
fi

echo "Useful commands:"
echo "  - View container logs: docker logs $CONTAINER_NAME"
echo "  - Stop container: docker stop $CONTAINER_NAME"
echo "  - Start container: docker start $CONTAINER_NAME"
echo "  - Restart container: docker restart $CONTAINER_NAME"
echo "  - Access container shell: docker exec -it $CONTAINER_NAME bash"
echo ""
echo "See info-ssh.md for complete documentation."
