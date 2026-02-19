# Manim Docker SSH - Quick Reference Card

## 🚀 Initial Setup (iMac - One Time)

```bash
cd /Users/rsatimov/Downloads/mnm
./setup-ssh.sh
# Note the IP address shown at the end!
```

---

## 🔌 Connect from MacBook Pro

```bash
# Direct connection
ssh -p 2727 manimuser@<IMAC_IP>

# Or add to ~/.ssh/config:
Host imac-manim
    HostName <IMAC_IP>
    User manimuser
    Port 2727

# Then simply:
ssh imac-manim
```

**Default password:** `manim123`

---

## 🎬 Render Animations (in SSH session)

```bash
# Navigate to workspace
cd /home/manimuser/manim

# Render commands
manim -pql file.py SceneName    # Low quality (testing)
manim -pqh file.py SceneName    # High quality (recommended)
manim -pqk file.py SceneName    # 4K quality

# Examples
manim -pql start.py HelloWorld
manim -pqh parts.py MyProject
```

---

## 📝 Edit Files (in SSH session)

```bash
# Create new file
nano my_scene.py

# Edit existing file
nano parts.py
vim start.py

# View file
cat start.py

# List files
ls -la
```

---

## 📁 File Transfer (from MacBook Pro)

```bash
# Download video
scp -P 2727 manimuser@<IMAC_IP>:/home/manimuser/manim/media/videos/parts/1080p60/MyProject.mp4 ~/Downloads/

# Upload Python file
scp -P 2727 ~/Desktop/scene.py manimuser@<IMAC_IP>:/home/manimuser/manim/

# Download entire directory
scp -P 2727 -r manimuser@<IMAC_IP>:/home/manimuser/manim/media ~/Downloads/

# Interactive SFTP
sftp -P 2727 manimuser@<IMAC_IP>
```

**Note:** Files are auto-synced via volume mount!
- Container: `/home/manimuser/manim`
- iMac: `/Users/rsatimov/Downloads/mnm`

---

## 🎯 Quality Flags

| Flag | Resolution | FPS | Use Case |
|------|-----------|-----|----------|
| `-ql` | 480p | 15 | Testing/draft |
| `-qm` | 720p | 30 | Medium quality |
| `-qh` | 1080p | 60 | High quality ⭐ |
| `-qk` | 2160p | 60 | 4K production |

**Additional flags:**
- `-p` : Preview (generates video)
- `-s` : Save last frame as image only

---

## 🔧 Container Management (on iMac)

```bash
# Status
docker ps

# Start/Stop/Restart
docker start manim-server
docker stop manim-server
docker restart manim-server

# Logs
docker logs manim-server
docker logs -f manim-server    # Follow logs

# Shell access
docker exec -it manim-server bash
```

---

## 🐍 Example: Quick Animation

```bash
# SSH into container
ssh -p 2727 manimuser@<IMAC_IP>

# Create file
cd /home/manimuser/manim
nano quick_test.py
```

```python
from manim import *

class QuickTest(Scene):
    def construct(self):
        text = Text("Hello Manim!")
        self.play(Write(text))
        self.wait()
```

```bash
# Render
manim -pqh quick_test.py QuickTest

# Check output
ls -la media/videos/quick_test/1080p60/
```

---

## 📋 Check Generated Files

```bash
# In SSH session
ls -la media/videos/

# List all MP4s
find media/ -name "*.mp4"

# Check file sizes
du -h media/videos/parts/1080p60/

# Tree view (if available)
tree media/videos/ -L 3
```

---

## 🔍 Get iMac IP Address (on iMac)

```bash
# Ethernet
ipconfig getifaddr en0

# Wi-Fi
ipconfig getifaddr en1

# All network info
ifconfig | grep "inet "
```

---

## 🛠 Troubleshooting

### Can't connect?
```bash
# On iMac - check container
docker ps

# From MacBook - test connection
ping <IMAC_IP>
nc -zv <IMAC_IP> 2727
```

### Permission errors?
```bash
# On iMac
docker exec manim-server chown -R manimuser:manimuser /home/manimuser/manim
```

### Forgot password?
```bash
# Rebuild container with new password
cd /Users/rsatimov/Downloads/mnm
docker stop manim-server
docker rm manim-server
docker build -t my-manim-ssh --build-arg MANIM_PASS=newpassword .
docker run -d --name manim-server --restart unless-stopped -p 2727:2727 \
  -v "/Users/rsatimov/Downloads/mnm:/home/manimuser/manim" my-manim-ssh
```

---

## 📚 Resources

- **Complete guide:** `README-SSH.md`
- **All commands:** `info-ssh.md`
- **Learning exercises:** `tasks-new.md`
- **Manim docs:** https://docs.manim.community/

---

## 💡 Pro Tips

1. **Use screen/tmux** for persistent SSH sessions:
   ```bash
   ssh -p 2727 manimuser@<IMAC_IP>
   screen -S manim
   # Work...
   # Ctrl+A, then D to detach
   # screen -r manim to reattach
   ```

2. **Create MacBook alias** in `~/.bashrc` or `~/.zshrc`:
   ```bash
   alias manim-ssh='ssh -p 2727 manimuser@<IMAC_IP>'
   ```

3. **Render multiple scenes:**
   ```bash
   manim -pqh file.py    # Renders all scenes in file
   ```

4. **Use sections for partial rendering:**
   ```python
   self.next_section("part1")
   # ... animations ...
   ```
   ```bash
   manim -pqh file.py Scene --section_name part1
   ```

5. **Test with low quality first:**
   ```bash
   manim -ql test.py Scene    # Fast render
   # If it looks good:
   manim -qh test.py Scene    # High quality
   ```

---

## 🎨 Example Scenes in Project

```bash
# Simple text
manim -pqh start.py HelloWorld

# Multi-section animation
manim -pqh parts.py MyProject

# Abstract derivative
manim -pqh second.py AbstractDerivative
```

---

**Happy Animating! 🎬✨**
