# Visual Guide: How Everything Works Together

## 🎨 The Big Picture

```
┌─────────────────────────────────────────────────────────────┐
│                      MacBook Pro                             │
│                                                              │
│  ┌────────────────┐          ┌──────────────────┐          │
│  │  VS Code       │          │  Terminal        │          │
│  │  (Editor)      │          │  (SSH Client)    │          │
│  └────────┬───────┘          └────────┬─────────┘          │
│           │                           │                     │
│           │    SSH Connection         │                     │
│           │    Port 2727              │                     │
└───────────┼───────────────────────────┼─────────────────────┘
            │                           │
            │         Network           │
            │      10.25.0.82           │
            │                           │
┌───────────┼───────────────────────────┼─────────────────────┐
│           │         iMac              │                     │
│           │                           │                     │
│  ┌────────▼───────────────────────────▼─────────────┐      │
│  │    Docker Container: manim-server                │      │
│  │    ┌──────────────────────────────────┐          │      │
│  │    │  SSH Server (Port 22)            │          │      │
│  │    │  VS Code Server                  │          │      │
│  │    │  Python + Manim                  │          │      │
│  │    │  scipy, pandas, matplotlib       │          │      │
│  │    │  LaTeX packages                  │          │      │
│  │    └──────────────────────────────────┘          │      │
│  │                                                   │      │
│  │    Working Directory:                            │      │
│  │    /home/manimuser/manim ◄───────┐              │      │
│  │                                   │              │      │
│  └───────────────────────────────────┼──────────────┘      │
│                                      │                     │
│                            Volume Mount                    │
│                                      │                     │
│  ┌───────────────────────────────────▼──────────────┐      │
│  │  iMac Filesystem (REAL STORAGE)                  │      │
│  │  /Users/rsatimov/Downloads/mnm/                  │      │
│  │  ├── start.py                                    │      │
│  │  ├── parts.py                                    │      │
│  │  ├── second.py                                   │      │
│  │  ├── media/                                      │      │
│  │  │   └── videos/                                 │      │
│  │  ├── Dockerfile                                  │      │
│  │  ├── *.md (documentation)                        │      │
│  │  └── *.sh (scripts)                              │      │
│  │                                                   │      │
│  │  ✅ PERSISTS FOREVER                             │      │
│  │  ✅ Safe even if container deleted               │      │
│  │  ✅ Can be backed up with Time Machine           │      │
│  └───────────────────────────────────────────────────┘      │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔄 Data Flow: Creating a File

```
Step 1: Create File
─────────────────────
MacBook Pro (VS Code)
    │
    │ Create: my_animation.py
    │ SSH Connection
    ▼
Container: /home/manimuser/manim/my_animation.py
    │
    │ Volume Mount (instant sync)
    ▼
iMac: /Users/rsatimov/Downloads/mnm/my_animation.py
✅ SAVED TO DISK


Step 2: Render Animation
──────────────────────────
MacBook Pro (Terminal)
    │
    │ SSH: manim -qh my_animation.py Scene
    ▼
Container: Execute manim command
    │ Generate video
    │ Save to: /home/manimuser/manim/media/videos/
    │
    │ Volume Mount (instant sync)
    ▼
iMac: /Users/rsatimov/Downloads/mnm/media/videos/
✅ VIDEO SAVED TO DISK


Step 3: Access Video
─────────────────────
iMac: Open Finder
    │
    │ Navigate to: /Users/rsatimov/Downloads/mnm/media/
    ▼
Play video with QuickTime/VLC
✅ VIDEO AVAILABLE IMMEDIATELY
```

---

## 📦 What's Stored Where

### Docker Image: `my-manim-ssh` (Blueprint)

```
┌────────────────────────────────────┐
│  Docker Image (Read-Only)          │
├────────────────────────────────────┤
│  • Ubuntu OS                       │
│  • Python 3.11                     │
│  • Manim Community Edition         │
│  • scipy, pandas, matplotlib       │
│  • LaTeX + physics packages        │
│  • SSH Server                      │
│  • vim, nano, git, curl            │
│  • User: manimuser                 │
│  • Password: manim123              │
└────────────────────────────────────┘
         │
         │ docker run
         ▼
┌────────────────────────────────────┐
│  Container: manim-server           │
│  (Running Instance)                │
└────────────────────────────────────┘
```

**Size:** ~3-5 GB
**Save with:** `docker save my-manim-ssh > image.tar`
**Contains:** Environment, NOT your files!

---

### Volume Mount: `/Users/rsatimov/Downloads/mnm/` (Your Work)

```
┌────────────────────────────────────┐
│  iMac Filesystem                   │
│  /Users/rsatimov/Downloads/mnm/    │
├────────────────────────────────────┤
│  📄 Python Files                   │
│     • start.py                     │
│     • parts.py                     │
│     • second.py                    │
│                                    │
│  🎬 Generated Videos               │
│     • media/videos/                │
│       ├── start/1080p60/           │
│       ├── parts/1080p60/           │
│       └── second/1080p60/          │
│                                    │
│  📋 Documentation                  │
│     • *.md files                   │
│     • README-SSH.md                │
│     • tasks-new.md                 │
│                                    │
│  🔧 Scripts                        │
│     • setup-ssh.sh                 │
│     • manage-container.sh          │
│     • fix-ssh.sh                   │
│                                    │
│  🐳 Docker Config                  │
│     • Dockerfile                   │
│     • devcontainer.json            │
└────────────────────────────────────┘
         ▲
         │ Always accessible
         │ Always persists
         │
┌────────────────────────────────────┐
│  Container View                    │
│  /home/manimuser/manim/            │
│  (Window into iMac filesystem)     │
└────────────────────────────────────┘
```

**Size:** Grows with videos (~100MB - several GB)
**Backup:** Git (code) + Time Machine (all)
**Contains:** YOUR FILES!

---

## 🔄 Container Lifecycle

### Scenario 1: Normal Operation

```
Docker Image         Container          Volume Mount
─────────────       ──────────         ─────────────
my-manim-ssh  ───►  manim-server  ◄──► mnm/ folder
(3-5 GB)            (Running)          (Your files)
                         │
                         │ SSH from MacBook
                         ▼
                    Work on files
                         │
                         │ Files saved to volume
                         ▼
                    mnm/ folder updated
                    ✅ Safe on iMac disk
```

### Scenario 2: Restart Container

```
1. Stop Container
   docker stop manim-server
   
   Image: ✅ Still exists
   Container: 🛑 Stopped
   Files: ✅ Still on iMac

2. Start Container
   docker start manim-server
   
   Image: ✅ Used to start
   Container: ✅ Running again
   Files: ✅ Still there, mounted again
```

### Scenario 3: Delete Container

```
1. Remove Container
   docker rm manim-server
   
   Image: ✅ Still exists (template)
   Container: ❌ Deleted
   Files: ✅ STILL ON iMac! (volume mount)

2. Create New Container
   docker run -v "/Users/.../mnm:/home/..." my-manim-ssh
   
   Image: ✅ Used to create new container
   Container: ✅ New instance
   Files: ✅ Same files, remounted!
```

### Scenario 4: Delete Everything and Recreate

```
1. Delete container and image
   docker rm manim-server
   docker rmi my-manim-ssh
   
   Image: ❌ Gone
   Container: ❌ Gone
   Files: ✅ STILL SAFE on iMac!

2. Rebuild from Dockerfile
   docker build -t my-manim-ssh .
   docker run -v "/Users/.../mnm:/home/..." my-manim-ssh
   
   Image: ✅ Rebuilt fresh
   Container: ✅ New instance
   Files: ✅ Still there, ready to use!
```

---

## 💾 Backup Strategies Visualized

### Strategy A: Minimal (Current Setup)

```
┌──────────────────┐
│  Volume Mount    │  ◄─── Your files here
│  mnm/ folder     │
│  on iMac disk    │
└──────────────────┘
        │
        │ Time Machine
        ▼
┌──────────────────┐
│  macOS Backup    │
└──────────────────┘

✅ Simple
✅ Already working
❌ No version control
```

### Strategy B: Recommended

```
┌──────────────────┐
│  Volume Mount    │  ◄─── Your files
│  mnm/ folder     │
└────────┬─────────┘
         │
         ├─► Time Machine ──► macOS Backup
         │
         └─► Git ──────────► Version History
                              (Optional: GitHub)

✅ Version control
✅ Easy rollback
✅ Can collaborate
```

### Strategy C: Complete

```
┌──────────────────┐       ┌──────────────────┐
│  Docker Image    │  ───► │  Save Image      │
│  my-manim-ssh    │       │  docker save     │
└──────────────────┘       └──────────────────┘
                                    │
                                    ▼
                           manim_image.tar.gz
                           (Environment backup)

┌──────────────────┐       ┌──────────────────┐
│  Volume Mount    │  ───► │  Git + Backup    │
│  mnm/ folder     │       │  tar + GitHub    │
└──────────────────┘       └──────────────────┘
                                    │
                                    ▼
                           mnm_project.tar.gz
                           (Your files backup)

✅ Complete backup
✅ Can recreate anywhere
✅ Environment + code
```

---

## 🔌 Connection Methods Compared

### SSH Terminal

```
MacBook Pro Terminal
        │
        │ ssh -p 2727 manimuser@10.25.0.82
        ▼
Container Shell
        │
        ├─► Edit files: nano, vim
        ├─► Run manim: manim -qh file.py Scene
        └─► View files: ls, cat

✅ Fast
✅ Lightweight
✅ Always available
❌ Text-only editing
```

### VS Code Remote

```
MacBook Pro VS Code
        │
        │ Remote-SSH extension
        │ Connect to imac-manim
        ▼
Container (VS Code Server)
        │
        ├─► Edit files: Visual editor
        ├─► Run tasks: ⌘+Shift+B
        ├─► Integrated terminal
        ├─► Git UI
        └─► IntelliSense, debugging

✅ Visual editing
✅ Multiple files
✅ IntelliSense
✅ Git integration
❌ Requires VS Code
```

### Both Together (Best!)

```
MacBook Pro
    │
    ├─► VS Code Remote ──► Edit files, develop
    │
    └─► SSH Terminal ───► Quick commands, monitoring

✅ Best of both worlds!
```

---

## 🎯 Key Concepts Summary

### 1. Image vs Container

```
IMAGE (Blueprint)          CONTAINER (Instance)
═══════════════           ═══════════════════
Static, read-only     →   Running, has state
Stored once               Can have many
Shareable                 Temporary
Template                  Active process

Like a recipe      →      Like a cooked meal
Like a class       →      Like an object
Like a blueprint   →      Like a building
```

### 2. Container vs Volume

```
CONTAINER                 VOLUME MOUNT
═══════════              ═══════════════
Temporary                Permanent
Lost when removed        Persists forever
For system changes       For your files
Inside Docker            On host filesystem

Like RAM            →    Like hard disk
Deleted easily      →    Backed up regularly
```

### 3. What Persists

```
✅ ALWAYS PERSISTS              ❌ TEMPORARY
─────────────────              ─────────────
• Docker Images                • Container state
• Volume mounts                • Files outside volume
• iMac filesystem              • Running processes
• mnm/ folder                  • Container changes
```

---

## 🎓 Final Mental Model

Think of it like:

```
DOCKER IMAGE = Your toolbox
    • Contains all tools (Manim, Python, etc.)
    • Can carry anywhere
    • Same tools every time

CONTAINER = Your workspace
    • Where you use the tools
    • Temporary setup
    • Can clean up and start fresh

VOLUME MOUNT = Your project folder
    • Where your actual work is
    • Permanent storage
    • Your files, your videos, your code
    • Safe and sound on iMac

VS CODE SERVER = Remote hands
    • Works in container
    • Controlled from MacBook
    • Best of both worlds
```

---

## ✅ You're All Set!

Now you understand:
- ✅ How Docker works (images vs containers)
- ✅ Where your files are (volume mount)
- ✅ What persists (files on iMac)
- ✅ How VS Code connects (Remote-SSH)
- ✅ How to backup (Git + docker save)

**Your setup is excellent and your files are safe!** 🎉
