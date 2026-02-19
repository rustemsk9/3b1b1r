# Manim Docker SSH Setup - Command Reference

## Overview
This setup allows you to SSH from your MacBook Pro to a Docker container running on your iMac with the Manim Community Edition image.

---

## Initial Setup (One-time on iMac)

### 1. Build the Docker Image with SSH Support
```bash
cd /Users/rsatimov/Downloads/mnm

# Build with default password (manim123)
docker build -t my-manim-ssh .

# OR build with custom password
docker build -t my-manim-ssh --build-arg MANIM_PASS=YourSecurePassword .

# OR build with SSH key authentication (recommended for security)
docker build -t my-manim-ssh --build-arg SSH_PUB_KEY="$(cat ~/.ssh/id_rsa.pub)" .
```

### 2. Run the Container with SSH and Volume Mounting
```bash
# Run container in detached mode with:
# - Port mapping: host 2727 -> container 22 (SSH standard port)
# - Volume mount: local mnm folder -> container /home/manimuser/manim
# - Auto-restart on reboot
# - Named container for easy reference
docker run -d \
  --name manim-server \
  --restart unless-stopped \
  -p 2727:22 \
  -v "/Users/rsatimov/Downloads/mnm:/home/manimuser/manim" \
  my-manim-ssh

# Verify container is running
docker ps
```

### 3. Get iMac's Local IP Address
```bash
# Find your iMac's local network IP
ifconfig | grep "inet " | grep -v 127.0.0.1

# Or use this simpler command
ipconfig getifaddr en0  # for Ethernet
# OR
ipconfig getifaddr en1  # for Wi-Fi
```

**Example output:** `192.168.1.100` (your iMac's IP will be different)

---

## SSH Connection from MacBook Pro

### Option 1: Password-based SSH
```bash
# SSH into the container from your MacBook Pro
# Replace 192.168.1.100 with your iMac's actual IP
ssh -p 2727 manimuser@192.168.1.100

# Enter password when prompted (default: manim123)
```

### Option 2: SSH Key-based (if you set up SSH_PUB_KEY)
```bash
ssh -p 2727 manimuser@192.168.1.100
# No password needed!
```

### Option 3: SSH with Config File (Easier)
Add to your MacBook's `~/.ssh/config`:
```
Host imac-manim
    HostName 192.168.1.100
    User manimuser
    Port 2727
    IdentityFile ~/.ssh/id_rsa
```

Then simply connect with:
```bash
ssh imac-manim
```

---

## Working with Manim via SSH

### Once Connected via SSH:

```bash
# Navigate to your workspace (already there by default)
cd /home/manimuser/manim

# List files
ls -la

# Run manim animations
manim -pql start.py HelloWorld
manim -pqh parts.py MyProject
manim -pqh second.py AbstractDerivative

# Quality flags:
# -ql: Low quality (480p15)
# -qm: Medium quality (720p30)
# -qh: High quality (1080p60)
# -qk: 4K quality (2160p60)
# -p: Preview (not applicable in SSH, but generates video)

# Check generated media
ls -la media/videos/parts/1080p60/
ls -la media/videos/start/480p15/

# Edit files using vim or nano
nano start.py
vim parts.py
```

---

## File Transfer between MacBook Pro and iMac

### Option 1: SCP (Secure Copy) - from MacBook Pro
```bash
# Copy file TO iMac container
scp -P 2727 local_file.py manimuser@192.168.1.100:/home/manimuser/manim/

# Copy file FROM iMac container
scp -P 2727 manimuser@192.168.1.100:/home/manimuser/manim/media/videos/parts/1080p60/MyProject.mp4 ~/Downloads/

# Copy entire directory
scp -r -P 2727 manimuser@192.168.1.100:/home/manimuser/manim/media ~/Downloads/manim_media
```

### Option 2: Direct Volume Access (Easier)
Since we're using volume mounting, files are automatically synced!
- Files you create in the container appear in `/Users/rsatimov/Downloads/mnm` on the iMac
- You can access them via file sharing or network mount from your MacBook Pro

### Option 3: SFTP
```bash
# Start SFTP session
sftp -P 2727 manimuser@192.168.1.100

# SFTP commands:
# ls            - list remote files
# lls           - list local files
# get file.mp4  - download file
# put file.py   - upload file
# exit          - quit
```

---

## Docker Container Management (on iMac)

### Start/Stop Container
```bash
# Stop the container
docker stop manim-server

# Start the container
docker start manim-server

# Restart the container
docker restart manim-server

# Check container status
docker ps -a

# View container logs
docker logs manim-server
docker logs -f manim-server  # follow logs
```

### Execute Commands in Running Container
```bash
# Execute single command
docker exec manim-server ls -la /home/manimuser/manim

# Open bash shell in container
docker exec -it manim-server bash

# Run as manimuser
docker exec -it -u manimuser manim-server bash
```

### Remove and Recreate Container
```bash
# Stop and remove container
docker stop manim-server
docker rm manim-server

# Recreate with new settings
docker run -d \
  --name manim-server \
  --restart unless-stopped \
  -p 2727:22 \
  -v "/Users/rsatimov/Downloads/mnm:/home/manimuser/manim" \
  my-manim-ssh
```

---

## Image Management

### Build and Save Image
```bash
# Build the image
docker build -t my-manim-ssh .

# Save image to tar file (for backup or transfer)
docker save -o ~/Downloads/my-manim-ssh.tar my-manim-ssh

# Load image from tar file
docker load -i ~/Downloads/my-manim-ssh.tar

# List images
docker images

# Remove old image (after building new one)
docker rmi my-manim-ssh:old
```

---

## Troubleshooting

### SSH Connection Issues
```bash
# Check if container is running
docker ps

# Check if port is open
docker port manim-server

# Check SSH daemon logs
docker logs manim-server

# Test SSH daemon in container
docker exec manim-server ps aux | grep sshd

# Restart SSH daemon
docker exec manim-server /usr/sbin/sshd -t  # test config
docker restart manim-server
```

### Permission Issues
```bash
# Fix ownership of files
docker exec manim-server chown -R manimuser:manimuser /home/manimuser/manim

# Check current user
docker exec -it manim-server whoami
```

### Network Issues
```bash
# Check iMac IP
ipconfig getifaddr en0

# Test connectivity from MacBook Pro
ping 192.168.1.100

# Test port connectivity
nc -zv 192.168.1.100 2727

# Check firewall settings on iMac
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
```

---

## Manim Examples

### Example: Simple Text Animation
```python
from manim import *

class HelloWorld(Scene):
    def construct(self):
        text = Text("Hello M4 Mac!")
        self.add(text)
        self.wait(1)
```

### Example: Scene with Sections
```python
from manim import *

class MyProject(Scene):
    def construct(self):
        # --- Part 1 ---
        text = Text("This is Part 1")
        self.play(Write(text))
        self.wait()

        self.next_section("Transition to Part 2")

        # --- Part 2 ---
        self.clear()
        text = Text("This is Part 2")
        self.play(Write(text))
        circle = Circle()
        self.play(Create(circle))
        self.wait()
```

### Running Animations
```bash
# Via SSH
ssh -p 2727 manimuser@192.168.1.100
cd /home/manimuser/manim
manim -pql start.py HelloWorld

# Generated video location:
# Container: /home/manimuser/manim/media/videos/start/480p15/HelloWorld.mp4
# iMac: /Users/rsatimov/Downloads/mnm/media/videos/start/480p15/HelloWorld.mp4
```

---

## Security Notes

⚠️ **Important Security Considerations:**
1. Default password `manim123` is insecure - change it during build
2. For production use, prefer SSH key authentication
3. Only expose SSH port on local network, not to internet
4. Consider using a VPN if accessing from outside local network
5. Regularly update the base image: `docker pull manimcommunity/manim:latest`

### Change Password After Container Creation
```bash
# SSH into container
ssh -p 2727 manimuser@192.168.1.100

# Change password
passwd
# Enter old password: manim123
# Enter new password twice
```

---

## Quick Reference Commands

```bash
# BUILD IMAGE
docker build -t my-manim-ssh .

# RUN CONTAINER
docker run -d --name manim-server --restart unless-stopped -p 2727:22 \
  -v "/Users/rsatimov/Downloads/mnm:/home/manimuser/manim" my-manim-ssh

# GET IMAC IP
ipconfig getifaddr en0

# SSH FROM MACBOOK
ssh -p 2727 manimuser@IMAC_IP

# RENDER MANIM (in SSH session)
manim -pql start.py HelloWorld
manim -pqh parts.py MyProject

# COPY FILES (from MacBook)
scp -P 2727 manimuser@IMAC_IP:/home/manimuser/manim/media/videos/parts/1080p60/*.mp4 ~/Downloads/
```
