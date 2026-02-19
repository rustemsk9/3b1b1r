# Manim Docker SSH Setup

This setup enables you to run Manim animations in a Docker container on your iMac and access it via SSH from your MacBook Pro.

## Features

- ✅ SSH access to Manim container
- ✅ Volume mounting for automatic file sync
- ✅ Persistent container with auto-restart
- ✅ Support for both password and SSH key authentication
- ✅ All Manim dependencies pre-installed (scipy, pandas, LaTeX)
- ✅ Generated videos accessible on both machines

## Quick Start

### On iMac (One-time setup)

1. **Navigate to project directory:**
   ```bash
   cd /Users/rsatimov/Downloads/mnm
   ```

2. **Run setup script:**
   ```bash
   chmod +x setup-ssh.sh
   ./setup-ssh.sh
   ```

3. **Note your iMac's IP address** (displayed at end of setup)

### From MacBook Pro

1. **Connect via SSH:**
   ```bash
   ssh -p 2727 manimuser@<IMAC_IP>
   # Default password: manim123
   ```

2. **Create and run animations:**
   ```bash
   cd /home/manimuser/manim
   manim -pql start.py HelloWorld
   ```

3. **Access generated videos:**
   - In container: `/home/manimuser/manim/media/`
   - On iMac: `/Users/rsatimov/Downloads/mnm/media/`

## Files

- **Dockerfile** - Docker image configuration with SSH server
- **setup-ssh.sh** - Automated setup script (run on iMac)
- **info-ssh.md** - Complete command reference and troubleshooting
- **tasks-new.md** - Learning exercises adapted for SSH workflow
- **devcontainer.json** - VS Code dev container config (not used for SSH)

## SSH Connection Methods

### Method 1: Direct connection
```bash
ssh -p 2727 manimuser@<IMAC_IP>
```

### Method 2: SSH config (recommended)
Add to `~/.ssh/config` on your MacBook:
```
Host imac-manim
    HostName <IMAC_IP>
    User manimuser
    Port 2727
    IdentityFile ~/.ssh/id_rsa
```

Then connect with:
```bash
ssh imac-manim
```

## File Transfer

### Option 1: SCP (from MacBook)
```bash
# Download video
scp -P 2727 manimuser@<IMAC_IP>:/home/manimuser/manim/media/videos/parts/1080p60/MyProject.mp4 ~/Downloads/

# Upload Python file
scp -P 2727 ~/Desktop/animation.py manimuser@<IMAC_IP>:/home/manimuser/manim/
```

### Option 2: SFTP (from MacBook)
```bash
sftp -P 2727 manimuser@<IMAC_IP>
# Use: get, put, ls, lcd commands
```

### Option 3: Volume mount (automatic)
Files are automatically synced via Docker volume mount between:
- Container: `/home/manimuser/manim`
- iMac: `/Users/rsatimov/Downloads/mnm`

## Common Workflows

### Create and render new animation
```bash
# From MacBook Pro
ssh -p 2727 manimuser@<IMAC_IP>

# In container
cd /home/manimuser/manim
nano my_animation.py

# Add your scene code, then:
manim -pqh my_animation.py MyScene

# Check output
ls -la media/videos/my_animation/1080p60/
```

### Download all videos
```bash
# From MacBook Pro
scp -P 2727 -r manimuser@<IMAC_IP>:/home/manimuser/manim/media/videos ~/Downloads/manim_videos
```

### Edit files locally (if using network share)
If you set up file sharing on your iMac, you can:
1. Mount iMac's `/Users/rsatimov/Downloads/mnm` on MacBook
2. Edit Python files locally in VS Code
3. SSH into container to render
4. Videos appear automatically in mounted folder

## Container Management

All commands run on iMac:

```bash
# View container status
docker ps

# Stop container
docker stop manim-server

# Start container
docker start manim-server

# Restart container
docker restart manim-server

# View logs
docker logs manim-server

# Access container directly
docker exec -it manim-server bash
```

## Security Notes

⚠️ **Important:**
- Default password is `manim123` - change it for security
- SSH is exposed on port 2727 (not standard 22)
- Only accessible on local network by default
- For external access, use VPN or SSH tunneling

### Change password after first login:
```bash
ssh -p 2727 manimuser@<IMAC_IP>
passwd
# Enter old password: manim123
# Enter new password twice
```

## Manim Quality Flags

- `-ql`: Low quality (480p15) - fast, for testing
- `-qm`: Medium quality (720p30)
- `-qh`: High quality (1080p60) - recommended
- `-qk`: 4K quality (2160p60) - slow
- `-p`: Preview flag (generates video)
- `-s`: Save last frame as image

## Troubleshooting

### Cannot connect via SSH
```bash
# On iMac - check container is running
docker ps

# On iMac - get IP address
ipconfig getifaddr en0  # or en1 for Wi-Fi

# From MacBook - test connectivity
ping <IMAC_IP>
nc -zv <IMAC_IP> 2727
```

### Permission issues
```bash
# On iMac or in container
docker exec manim-server chown -R manimuser:manimuser /home/manimuser/manim
```

### Rendering fails
```bash
# Check manim version
ssh -p 2727 manimuser@<IMAC_IP> 'manim --version'

# Check logs
docker logs manim-server
```

## Learning Path

1. Start with **tasks-new.md** - Follow exercises in order
2. Reference **info-ssh.md** - Complete command reference
3. Check existing examples: `start.py`, `parts.py`, `second.py`
4. Explore Manim docs: https://docs.manim.community/

## Directory Structure

```
/Users/rsatimov/Downloads/mnm/
├── Dockerfile              # Docker image definition
├── setup-ssh.sh           # Setup automation script
├── info-ssh.md            # Complete command reference
├── tasks-new.md           # Learning exercises (SSH-adapted)
├── README-SSH.md          # This file
├── start.py               # Example: Simple text
├── parts.py               # Example: Multi-section scene
├── second.py              # Example: Abstract derivative
└── media/                 # Generated videos
    └── videos/
        ├── start/
        ├── parts/
        └── second/
```

## Next Steps

1. ✅ Complete iMac setup with `./setup-ssh.sh`
2. ✅ Test SSH connection from MacBook Pro
3. ✅ Run test animation: `manim -pql start.py HelloWorld`
4. ✅ Follow exercises in `tasks-new.md`
5. ✅ Create your own mathematical visualizations!

## Support

For issues:
- Check **info-ssh.md** troubleshooting section
- Review container logs: `docker logs manim-server`
- Verify network connectivity between machines
- Check firewall settings on iMac

## Updates

To update the base Manim image:
```bash
# On iMac
docker pull manimcommunity/manim:latest
./setup-ssh.sh  # Rebuild container
```

---

**Enjoy creating beautiful mathematical animations! 📊🎨**
