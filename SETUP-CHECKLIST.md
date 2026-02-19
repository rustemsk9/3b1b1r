# Setup Checklist

## Pre-requisites
- [ ] Docker Desktop installed on iMac
- [ ] Docker is running
- [ ] iMac and MacBook Pro on same network
- [ ] SSH client available on MacBook Pro (built-in)

---

## Setup Steps (on iMac)

### 1. Navigate to Project Directory
```bash
cd /Users/rsatimov/Downloads/mnm
```
- [ ] Confirmed I'm in the correct directory

### 2. Run Setup Script
```bash
./setup-ssh.sh
```
- [ ] Script executed successfully
- [ ] No error messages
- [ ] Container is running

### 3. Note Network Information
Write down your iMac's IP address (shown at end of setup):
```
iMac IP: _________________
SSH Port: 2727
Username: manimuser
Password: manim123 (or your custom password)
```
- [ ] IP address noted
- [ ] Test command provided by script

---

## Verification Steps (from MacBook Pro)

### 4. Test Network Connectivity
```bash
ping <IMAC_IP>
```
- [ ] Can ping iMac successfully

### 5. Test SSH Port
```bash
nc -zv <IMAC_IP> 2727
```
- [ ] Port 2727 is open and accessible

### 6. Connect via SSH
```bash
ssh -p 2727 manimuser@<IMAC_IP>
```
- [ ] SSH connection successful
- [ ] Entered password correctly
- [ ] Logged in as manimuser

### 7. Verify Workspace
```bash
pwd
ls -la
```
Expected output:
- Current directory: `/home/manimuser/manim`
- Files visible: `start.py`, `parts.py`, `second.py`, etc.

- [ ] Workspace directory correct
- [ ] Files are visible

### 8. Test Manim Installation
```bash
manim --version
python --version
```
- [ ] Manim version displayed (v0.18+ expected)
- [ ] Python version displayed (3.11+ expected)

### 9. Render Test Animation
```bash
manim -pql start.py HelloWorld
```
- [ ] Rendering completed without errors
- [ ] Video file created

### 10. Verify Output File
```bash
ls -la media/videos/start/480p15/HelloWorld.mp4
```
- [ ] MP4 file exists
- [ ] File size is reasonable (> 0 bytes)

---

## File Access Verification (on iMac)

### 11. Check Files on iMac
```bash
ls -la /Users/rsatimov/Downloads/mnm/media/videos/start/480p15/
```
- [ ] Same video file is visible on iMac
- [ ] Volume mount is working correctly

---

## Optional: SSH Config Setup (on MacBook Pro)

### 12. Configure SSH Shortcut
Edit `~/.ssh/config` and add:
```
Host imac-manim
    HostName <IMAC_IP>
    User manimuser
    Port 2727
    IdentityFile ~/.ssh/id_rsa
```

Test connection:
```bash
ssh imac-manim
```
- [ ] SSH config created
- [ ] Can connect using alias

---

## Optional: Change Default Password

### 13. Change Password (in SSH session)
```bash
passwd
```
- [ ] Old password accepted (manim123)
- [ ] New password set
- [ ] New password confirmed
- [ ] New password noted securely

---

## Workflow Verification

### 14. Create New Animation
```bash
# In SSH session
cd /home/manimuser/manim
nano test_animation.py
```

Add this content:
```python
from manim import *

class TestAnimation(Scene):
    def construct(self):
        text = Text("Setup Complete!")
        self.play(Write(text))
        self.wait()
```

Render:
```bash
manim -pqh test_animation.py TestAnimation
```

- [ ] File created successfully
- [ ] Rendered without errors
- [ ] Video created

### 15. Transfer File to MacBook
```bash
# From MacBook Pro
scp -P 2727 manimuser@<IMAC_IP>:/home/manimuser/manim/media/videos/test_animation/1080p60/TestAnimation.mp4 ~/Downloads/
```
- [ ] File downloaded successfully
- [ ] Can play video on MacBook

---

## Final Checklist

- [ ] ✅ Docker container running on iMac
- [ ] ✅ SSH connection working from MacBook Pro
- [ ] ✅ Manim rendering successfully
- [ ] ✅ Files syncing via volume mount
- [ ] ✅ Can transfer files via SCP
- [ ] ✅ Password changed (if desired)
- [ ] ✅ SSH config set up (optional)

---

## Troubleshooting

### If any step fails, check:

**Cannot connect via SSH:**
- [ ] Container is running: `docker ps` (on iMac)
- [ ] Correct IP address
- [ ] Port 2727 not blocked by firewall
- [ ] Both machines on same network

**Rendering fails:**
- [ ] Inside correct directory: `/home/manimuser/manim`
- [ ] Python file has no syntax errors
- [ ] Scene class name matches command

**Files not visible:**
- [ ] Volume mount correct in container
- [ ] Permissions correct: `sudo chown -R manimuser:manimuser /home/manimuser/manim`

**Permission denied:**
- [ ] Using correct username: `manimuser`
- [ ] Password is correct (default: `manim123`)
- [ ] SSH keys are set up correctly (if using keys)

---

## Need Help?

Refer to these files:
1. **QUICKREF.md** - Quick command reference
2. **README-SSH.md** - Complete setup guide
3. **info-ssh.md** - All commands and troubleshooting
4. **tasks-new.md** - Learning exercises

---

## Container Management Commands (for Reference)

**On iMac:**
```bash
# View status
docker ps

# View logs
docker logs manim-server

# Restart container
docker restart manim-server

# Stop container
docker stop manim-server

# Start container
docker start manim-server

# Access container shell
docker exec -it manim-server bash
```

---

## 🎉 Setup Complete!

Once all items are checked, you're ready to:
1. Follow exercises in `tasks-new.md`
2. Create your own mathematical animations
3. Learn Manim at your own pace

**Happy animating! 🎬**
