# Docker Images vs Containers - Complete Guide

## 📦 Understanding Docker: Images vs Containers

### What's the Difference?

**IMAGE** = Blueprint/Template (like a recipe)
- Static, read-only
- Contains: OS, installed packages, Python libraries, etc.
- Like a snapshot of the filesystem
- Can be saved and shared

**CONTAINER** = Running instance (like a cooked meal)
- Created FROM an image
- Has its own filesystem layer (writable)
- Data in container is TEMPORARY unless using volumes
- When removed, data inside is LOST (except volumes!)

### 🎯 Your Current Setup

```
┌─────────────────────────────────────────────────┐
│ IMAGE: my-manim-ssh                             │
│ Contains:                                        │
│ - Ubuntu base                                   │
│ - Manim + scipy/pandas/matplotlib               │
│ - SSH server                                    │
│ - LaTeX packages (physics, amsmath, etc.)       │
│ - Python 3.11, vim, nano, git                   │
└─────────────────────────────────────────────────┘
                    ↓ docker run
┌─────────────────────────────────────────────────┐
│ CONTAINER: manim-server (running instance)      │
│ - Has everything from image                     │
│ - Plus: writable layer for changes             │
│ - Connected to VOLUME (your mnm folder)         │
└─────────────────────────────────────────────────┘
                    ↓ volume mount
┌─────────────────────────────────────────────────┐
│ VOLUME: /Users/rsatimov/Downloads/mnm           │
│ (on iMac filesystem)                            │
│ - Your Python files (.py)                       │
│ - Generated videos (media/)                     │
│ - This data PERSISTS even if container dies!   │
└─────────────────────────────────────────────────┘
```

---

## 🔍 Your Questions Answered

### Q1: "docker save -o ~/Downloads/manim_image manim-server" - Does it save everything?

**Answer: NO! This saves the IMAGE, not the container data.**

```bash
# ❌ WRONG - This tries to save a container as image name (confusing)
docker save -o ~/Downloads/manim_image manim-server

# ✅ CORRECT - Save the IMAGE
docker save -o ~/Downloads/manim_image.tar my-manim-ssh

# What gets saved:
# ✅ Ubuntu base OS
# ✅ Manim installation
# ✅ scipy, pandas, matplotlib
# ✅ LaTeX packages (physics, amsmath)
# ✅ SSH server setup
# ❌ Your Python files (.py) - These are in VOLUME!
# ❌ Generated videos - These are in VOLUME!
# ❌ Container runtime data
```

**The image contains:**
- All installed packages (physics, scipy, pandas, etc.)
- All `apt` updates from Dockerfile
- SSH server configuration
- User setup (manimuser)

**The image does NOT contain:**
- Your project files (start.py, parts.py, etc.)
- Generated videos (media/)
- Any files created in the container AFTER it started
- Container-specific data

---

### Q2: Volume Persistence - How Data is Saved

**Your current setup (GOOD!):**

```bash
docker run -d \
  --name manim-server \
  -p 2727:22 \
  -v "/Users/rsatimov/Downloads/mnm:/home/manimuser/manim" \
  my-manim-ssh
```

The `-v` flag creates a **VOLUME MOUNT**:

```
iMac Filesystem                    Container Filesystem
/Users/rsatimov/Downloads/mnm  →   /home/manimuser/manim
     (REAL STORAGE)                    (MOUNT POINT)
```

**What this means:**
- Files in `/Users/rsatimov/Downloads/mnm` on iMac are DIRECTLY ACCESSIBLE in container
- When you create a file in container at `/home/manimuser/manim/test.py`, it's ACTUALLY saved on iMac at `/Users/rsatimov/Downloads/mnm/test.py`
- If you stop/remove container: **Files remain on iMac!**
- If you load image on another machine: **Files won't be there** (they're on iMac, not in image)

**Testing this:**
```bash
# In container (via SSH)
ssh -p 2727 manimuser@10.25.0.82
cd /home/manimuser/manim
echo "Hello from container" > test.txt
exit

# On iMac
cat /Users/rsatimov/Downloads/mnm/test.txt
# Output: Hello from container

# Remove container
docker stop manim-server
docker rm manim-server

# File still exists on iMac!
cat /Users/rsatimov/Downloads/mnm/test.txt
# Output: Hello from container
```

---

### Q3: Git vs Docker - Do You Need Git?

**Short answer: It depends on your use case.**

**Scenario 1: Working on single iMac**
- ✅ Volume mount is enough
- Files persist in `/Users/rsatimov/Downloads/mnm`
- Container is disposable, data is safe

**Scenario 2: Working on multiple machines**
- ✅ Use Git for version control
- ✅ Save Docker image for environment
- Push code to Git, load image anywhere

**Scenario 3: Backup/Safety**
- ✅ Use both: Git for code, Docker for environment
- Time Machine backup of mnm folder
- Git remote backup (GitHub/GitLab)

**Recommended approach:**
```bash
cd /Users/rsatimov/Downloads/mnm

# Initialize git
git init

# Create .gitignore
cat > .gitignore << 'EOF'
# Python cache
__pycache__/
*.pyc
.cache/

# Manim output (large files)
media/videos/
media/images/

# macOS
.DS_Store

# Docker
.devcontainer/

# Keep only source code and docs
EOF

# Add files
git add *.py *.md *.sh Dockerfile

# Commit
git commit -m "Initial Manim project"

# Optional: push to remote
git remote add origin <your-repo-url>
git push -u origin main
```

---

## 📋 Complete Backup Strategy

### What to Save and How

#### 1. **Docker Image** (Environment)
Saves: Installed packages, system setup

```bash
# Save image
docker save -o ~/Downloads/manim_image.tar my-manim-ssh

# Compress to save space
gzip ~/Downloads/manim_image.tar
# Creates: manim_image.tar.gz

# Load on another machine
docker load -i ~/Downloads/manim_image.tar.gz
```

#### 2. **Project Files** (Your work)
Saves: Python files, custom scripts

**Option A: Git (recommended)**
```bash
cd /Users/rsatimov/Downloads/mnm
git init
git add *.py *.md Dockerfile
git commit -m "Project files"
```

**Option B: Manual backup**
```bash
# Create tarball of project
tar -czf ~/Downloads/mnm_backup.tar.gz \
  -C /Users/rsatimov/Downloads \
  --exclude='mnm/media' \
  --exclude='mnm/__pycache__' \
  mnm/

# Restore
tar -xzf ~/Downloads/mnm_backup.tar.gz -C /Users/rsatimov/Downloads/
```

#### 3. **Generated Videos** (Optional - large!)
```bash
# Backup only videos
tar -czf ~/Downloads/mnm_videos.tar.gz /Users/rsatimov/Downloads/mnm/media/

# Or selectively copy important videos
cp /Users/rsatimov/Downloads/mnm/media/videos/parts/1080p60/*.mp4 ~/Documents/important_videos/
```

---

## 🛠️ Complete Workflow Examples

### Workflow 1: Daily Work (No backup needed)

```bash
# From MacBook Pro - Connect
ssh -p 2727 manimuser@10.25.0.82

# Create/edit files
cd /home/manimuser/manim
nano my_animation.py

# Render
manim -pqh my_animation.py MyScene

# Files automatically saved to iMac via volume mount!
# /Users/rsatimov/Downloads/mnm/my_animation.py
# /Users/rsatimov/Downloads/mnm/media/videos/...
```

### Workflow 2: Save Progress (Git)

```bash
# On iMac or via SSH
cd /Users/rsatimov/Downloads/mnm

git add new_animation.py
git commit -m "Added derivative animation"
git push
```

### Workflow 3: Save Complete Environment

```bash
# On iMac - Save everything
cd /Users/rsatimov/Downloads/mnm

# 1. Save Docker image
docker save my-manim-ssh | gzip > ~/Downloads/manim_image.tar.gz

# 2. Save project files (excluding large media)
tar -czf ~/Downloads/mnm_project.tar.gz \
  --exclude='media/videos' \
  --exclude='__pycache__' \
  -C /Users/rsatimov/Downloads \
  mnm/

# 3. Optional: Save important videos
tar -czf ~/Downloads/mnm_videos.tar.gz \
  /Users/rsatimov/Downloads/mnm/media/videos/parts/1080p60/*.mp4

# Now you have:
# - manim_image.tar.gz (Docker environment)
# - mnm_project.tar.gz (Your code)
# - mnm_videos.tar.gz (Your renders)
```

### Workflow 4: Restore on New Machine

```bash
# 1. Load Docker image
docker load -i ~/Downloads/manim_image.tar.gz

# 2. Extract project files
mkdir -p /Users/rsatimov/Downloads/mnm
tar -xzf ~/Downloads/mnm_project.tar.gz -C /Users/rsatimov/Downloads/

# 3. Start container
cd /Users/rsatimov/Downloads/mnm
./setup-ssh.sh  # Or manual docker run

# Done! All your code is there, environment is ready
```

---

## 🎓 What Gets Saved Where

### In Docker Image (my-manim-ssh)
✅ Operating system (Ubuntu)
✅ Manim installation
✅ Python packages (scipy, pandas, matplotlib, seaborn)
✅ LaTeX packages (physics, amsmath)
✅ SSH server
✅ System utilities (vim, nano, git, curl)
✅ User setup (manimuser with password)

### In Volume Mount (mnm folder on iMac)
✅ Your Python files (.py)
✅ Documentation (.md)
✅ Scripts (.sh)
✅ Generated videos (media/)
✅ Cache files
✅ Any files you create/edit in container

### In Container Ephemeral Layer (LOST when container removed)
❌ Files created outside `/home/manimuser/manim`
❌ Installed packages AFTER container starts (unless rebuilding image)
❌ System changes not in image
❌ Temporary files in /tmp

---

## 📝 Recommended .gitignore

```bash
cat > /Users/rsatimov/Downloads/mnm/.gitignore << 'EOF'
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python

# Manim
media/videos/
media/images/
media/Tex/
media/texts/
.cache/

# Docker
.devcontainer/

# macOS
.DS_Store
.AppleDouble
.LSOverride

# IDEs
.vscode/
.idea/
*.swp
*.swo
*~

# Logs
*.log
log

# Keep these
!*.py
!*.md
!*.sh
!Dockerfile
!devcontainer.json
EOF
```

---

## 🚀 Key Takeaways

1. **Docker Image** = Environment (packages, OS, setup)
   - Save with: `docker save`
   - Contains: Manim, scipy, pandas, LaTeX, SSH

2. **Volume Mount** = Your Files (persistent)
   - Located: `/Users/rsatimov/Downloads/mnm`
   - Contains: Python files, videos, docs
   - **Already persistent!** Survives container removal

3. **Container** = Running instance (temporary)
   - Create with: `docker run`
   - Disposable! Can delete and recreate anytime
   - Your files are safe in volume mount

4. **Git** = Version control (optional but recommended)
   - For: Python files, docs, scripts
   - Not for: Videos (too large), system packages

5. **Your Setup is GOOD!**
   - Volume mount keeps all your work safe
   - Container can be deleted/recreated anytime
   - Image can be saved for environment backup

---

## ✅ You're Already Set Up Correctly!

Your current setup with volume mount means:
- ✅ All your Python files persist
- ✅ All generated videos persist
- ✅ You can destroy/recreate container anytime
- ✅ Your work is safe on iMac filesystem

**You only need to save Docker image if:**
- Moving to another machine
- Backing up the environment
- Sharing your setup with others

**Your project files are ALREADY SAFE** in `/Users/rsatimov/Downloads/mnm`!

---

## 🎯 What You Should Do

### Minimum (Current - Already Good!)
✅ Keep working as you are
✅ Files auto-save via volume mount
✅ Occasional Time Machine backup of iMac

### Recommended (Add Git)
✅ Initialize Git in mnm folder
✅ Commit Python files and docs
✅ Optionally push to GitHub
✅ Videos stay local (too large for Git)

### Paranoid (Full Backup)
✅ Git for version control
✅ Time Machine for iMac
✅ Periodic `docker save` of image
✅ Cloud backup of important videos

Choose based on your needs!
EOF
