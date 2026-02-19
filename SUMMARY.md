# 📦 What I've Created for Your Manim Docker SSH Setup

## Overview
I've set up a complete Docker-based Manim environment that allows you to SSH from your MacBook Pro to a container running on your iMac. All files are automatically synced, and you can render animations remotely.

---

## 📄 Files Created/Modified

### 1. **Dockerfile** ✅ (Modified)
Enhanced Docker image with:
- SSH server (openssh-server)
- User `manimuser` with sudo access
- Default password: `manim123` (customizable)
- SSH key authentication support (optional)
- Additional Python packages: scipy, pandas, matplotlib, seaborn
- LaTeX packages: physics, amsmath, etc.
- Utilities: vim, nano, curl, git
- Port 2727 exposed for SSH

### 2. **setup-ssh.sh** ✅ (New)
Automated setup script for iMac that:
- Builds Docker image with SSH support
- Asks for password or SSH key preference
- Creates and starts container with proper configuration
- Shows network information and connection instructions
- Makes setup process one-click easy

**Usage:** `./setup-ssh.sh`

### 3. **README-SSH.md** ✅ (New)
Complete setup and usage guide covering:
- Quick start instructions
- SSH connection methods
- File transfer options
- Container management
- Security notes
- Common workflows
- Troubleshooting

### 4. **info-ssh.md** ✅ (New)
Comprehensive command reference with:
- All Docker commands
- SSH connection examples
- File transfer (SCP, SFTP)
- Manim rendering commands
- Container management
- Troubleshooting steps
- Network configuration
- Security considerations

### 5. **tasks-new.md** ✅ (New)
Complete Manim learning curriculum adapted for SSH workflow:
- Exercise 0: Installation verification
- Exercise 1: Basic shapes and transformations
- Exercise 2: Text and mathematical equations
- Exercise 3: Graphs and functions
- Exercise 4: Partial rendering with sections
- Exercise 5: Working with data (scipy/pandas)
- Exercise 6: Advanced animations
- Workflow tips and best practices
- SSH-specific commands for each exercise

### 6. **QUICKREF.md** ✅ (New)
One-page quick reference card with:
- Setup commands
- SSH connection
- Rendering commands
- File transfer
- Quality flags table
- Container management
- Example scenes
- Pro tips

### 7. **SETUP-CHECKLIST.md** ✅ (New)
Step-by-step setup verification checklist:
- Pre-requisites check
- Setup steps with checkboxes
- Verification procedures
- Troubleshooting guide
- Final checklist

---

## 🎯 How It Works

### Architecture
```
MacBook Pro                 iMac
    ↓                        ↓
SSH Client  ←→  Port 2727  ←→  Docker Container
(Terminal)      (Network)      (Manim + SSH)
                                    ↕
                               Volume Mount
                                    ↕
                        /Users/rsatimov/Downloads/mnm
```

### File Synchronization
- **Container path:** `/home/manimuser/manim`
- **iMac path:** `/Users/rsatimov/Downloads/mnm`
- **Auto-sync:** Via Docker volume mount
- **Result:** Files created in container appear on iMac instantly

### Workflow
1. SSH from MacBook Pro to iMac container
2. Create/edit Python files in container
3. Render animations with `manim` command
4. Videos saved to `media/` directory
5. Access videos from iMac or copy via SCP

---

## 🚀 Getting Started

### Step 1: Run Setup (on iMac)
```bash
cd /Users/rsatimov/Downloads/mnm
./setup-ssh.sh
```

### Step 2: Connect from MacBook Pro
```bash
ssh -p 2727 manimuser@<IMAC_IP>
# Password: manim123
```

### Step 3: Render Animation
```bash
cd /home/manimuser/manim
manim -pqh start.py HelloWorld
```

### Step 4: Access Video
- In container: `media/videos/start/1080p60/HelloWorld.mp4`
- On iMac: `/Users/rsatimov/Downloads/mnm/media/videos/start/1080p60/HelloWorld.mp4`

---

## 📚 Documentation Structure

```
README-SSH.md           → Start here! Complete overview
    ↓
SETUP-CHECKLIST.md      → Follow step-by-step setup
    ↓
QUICKREF.md             → Daily use quick reference
    ↓
info-ssh.md             → Deep dive: all commands
    ↓
tasks-new.md            → Learn Manim with exercises
```

---

## 🔧 Key Features

### ✅ SSH Access
- Password or SSH key authentication
- Port 2727 (customizable)
- User: `manimuser` with sudo access

### ✅ Automatic File Sync
- Docker volume mount
- No manual copying needed
- Instant file availability

### ✅ Persistent Container
- Auto-restart on reboot
- Named container: `manim-server`
- Easy management with Docker commands

### ✅ Pre-installed Packages
- Manim Community Edition (latest)
- Python packages: scipy, pandas, matplotlib, seaborn
- LaTeX packages: physics, amsmath, etc.
- Editors: vim, nano

### ✅ Quality Options
- `-ql`: 480p15 (testing)
- `-qm`: 720p30 (medium)
- `-qh`: 1080p60 (recommended)
- `-qk`: 2160p60 (4K)

---

## 📋 What You Need to Do

### Immediate Actions:

1. **Get iMac's IP address** (on iMac):
   ```bash
   ipconfig getifaddr en0  # or en1 for Wi-Fi
   ```

2. **Run setup script** (on iMac):
   ```bash
   cd /Users/rsatimov/Downloads/mnm
   ./setup-ssh.sh
   ```

3. **Test SSH connection** (from MacBook Pro):
   ```bash
   ssh -p 2727 manimuser@<IMAC_IP>
   ```

4. **Render test animation** (in SSH session):
   ```bash
   manim -pql start.py HelloWorld
   ```

5. **Follow learning exercises** (in `tasks-new.md`)

### Optional (Recommended):

6. **Change default password** (in SSH session):
   ```bash
   passwd
   ```

7. **Set up SSH config** (on MacBook Pro):
   Edit `~/.ssh/config`:
   ```
   Host imac-manim
       HostName <IMAC_IP>
       User manimuser
       Port 2727
   ```

8. **Create alias** (on MacBook Pro):
   Add to `~/.bashrc` or `~/.zshrc`:
   ```bash
   alias manim-ssh='ssh -p 2727 manimuser@<IMAC_IP>'
   ```

---

## 🎓 Learning Path

Follow these in order:

1. **SETUP-CHECKLIST.md** - Complete setup verification
2. **QUICKREF.md** - Familiarize with commands
3. **tasks-new.md** - Start with Exercise 0
4. Work through exercises 1-6
5. Create your own animations!

---

## 🛠 Container Management Quick Commands

**On iMac:**
```bash
docker ps                    # Check status
docker logs manim-server     # View logs
docker restart manim-server  # Restart
docker stop manim-server     # Stop
docker start manim-server    # Start
```

**From MacBook Pro:**
```bash
ssh -p 2727 manimuser@<IMAC_IP>  # Connect
scp -P 2727 manimuser@<IMAC_IP>:/path/to/file.mp4 ~/Downloads/  # Copy files
```

---

## 🔒 Security Considerations

### Current Setup:
- ⚠️ Default password: `manim123` (should be changed)
- ✅ SSH port: 2727 (non-standard)
- ✅ Local network only (not exposed to internet)
- ✅ User has sudo access for flexibility

### Recommendations:
1. Change default password immediately
2. Consider using SSH key authentication
3. Don't expose port to internet without VPN
4. Keep iMac firewall enabled
5. Regularly update base image

---

## 📊 Expected Performance

### Rendering Times (approximate):
- **Low quality** (-ql): Fast, seconds to minutes
- **High quality** (-qh): Moderate, minutes to tens of minutes
- **4K quality** (-qk): Slow, tens of minutes to hours

### File Sizes (approximate):
- **480p15**: 1-5 MB per minute
- **1080p60**: 10-30 MB per minute
- **2160p60**: 50-100+ MB per minute

---

## 🤔 Frequently Asked Questions

### Q: Can I edit files on my MacBook Pro directly?
**A:** Not directly via SSH, but you can:
- Set up macOS file sharing on iMac
- Mount `/Users/rsatimov/Downloads/mnm` on MacBook
- Edit files locally in VS Code
- SSH to container only for rendering

### Q: What if I lose the SSH connection during rendering?
**A:** Use `screen` or `tmux` for persistent sessions:
```bash
ssh -p 2727 manimuser@<IMAC_IP>
screen -S manim
# Start rendering
# Ctrl+A, D to detach
# Reconnect later: screen -r manim
```

### Q: How do I update Manim to the latest version?
**A:** Rebuild the container:
```bash
docker pull manimcommunity/manim:latest
cd /Users/rsatimov/Downloads/mnm
./setup-ssh.sh
```

### Q: Can I run multiple containers?
**A:** Yes, use different names and ports:
```bash
docker run -d --name manim-server-2 -p 2728:2727 ...
```

### Q: How do I access the container directly without SSH?
**A:** From iMac:
```bash
docker exec -it manim-server bash
```

---

## 🎯 Next Steps

1. ✅ Review **README-SSH.md** for complete overview
2. ✅ Follow **SETUP-CHECKLIST.md** step by step
3. ✅ Keep **QUICKREF.md** handy for daily use
4. ✅ Start learning with **tasks-new.md**
5. ✅ Reference **info-ssh.md** when needed

---

## 🎬 You're All Set!

You now have:
- ✅ Docker container with SSH access
- ✅ Automatic file synchronization
- ✅ Complete documentation
- ✅ Learning curriculum
- ✅ Quick references
- ✅ Troubleshooting guides

**Ready to create amazing mathematical animations!**

Questions? Check the documentation files or review the troubleshooting sections.

**Happy animating! 🎨📊**
