# VS Code Remote SSH Connection Guide

## 🎉 You Connected VS Code Server!

Yes! When you connected VS Code to your container via SSH, VS Code automatically installed its server component inside the container. This is a great setup for development!

---

## What Happened

When you connected VS Code to the container:

1. VS Code detected SSH connection
2. Automatically installed VS Code Server in container
3. Created persistent connection
4. Now you can edit files in VS Code on MacBook Pro
5. Files are executed in container environment

**Location in container:**
```
/home/manimuser/.vscode-server/
```

This directory contains VS Code's server components and is preserved between sessions (as long as container isn't removed).

---

## 🔌 How to Connect VS Code

### Method 1: Using Remote-SSH Extension (Recommended)

**On your MacBook Pro:**

1. **Install Remote-SSH extension in VS Code:**
   - Open VS Code
   - Go to Extensions (⌘+Shift+X)
   - Search: "Remote - SSH"
   - Install by Microsoft

2. **Configure SSH connection:**
   - Press ⌘+Shift+P
   - Type: "Remote-SSH: Open SSH Configuration File"
   - Select your `~/.ssh/config`
   - Add:
   ```
   Host imac-manim
       HostName 10.25.0.82
       User manimuser
       Port 2727
       ForwardAgent yes
   ```

3. **Connect:**
   - Press ⌘+Shift+P
   - Type: "Remote-SSH: Connect to Host"
   - Select: `imac-manim`
   - Enter password: `manim123`
   - Wait for connection and server installation

4. **Open your project:**
   - Once connected, click "Open Folder"
   - Navigate to: `/home/manimuser/manim`
   - Click OK

**Now you have:**
- ✅ VS Code on MacBook Pro (UI)
- ✅ Code execution in container (environment)
- ✅ Direct file editing with IntelliSense
- ✅ Integrated terminal in container
- ✅ Git integration
- ✅ Extensions run in container

---

## 🛠️ Recommended VS Code Extensions (Install in Container)

Once connected to container, install these extensions:

1. **Python** (ms-python.python)
   - Python IntelliSense
   - Linting, debugging
   - Jupyter support

2. **Pylance** (ms-python.vscode-pylance)
   - Fast Python language server
   - Type checking

3. **Jupyter** (ms-toolsai.jupyter)
   - If you want notebook support

4. **GitLens** (eamodio.gitlens)
   - Git supercharged

To install in container:
- Click Extensions icon
- Search for extension
- Click "Install in SSH: imac-manim"

---

## 📁 VS Code Workspace Setup

### Create workspace file in VS Code

**File: mnm.code-workspace**
```json
{
  "folders": [
    {
      "path": "."
    }
  ],
  "settings": {
    "python.defaultInterpreterPath": "/usr/bin/python3",
    "python.terminal.activateEnvironment": true,
    "python.linting.enabled": true,
    "python.linting.pylintEnabled": true,
    "python.formatting.provider": "black",
    "files.exclude": {
      "**/__pycache__": true,
      "**/.cache": true,
      ".DS_Store": true
    },
    "files.watcherExclude": {
      "**/media/videos/**": true,
      "**/media/images/**": true
    },
    "terminal.integrated.defaultProfile.linux": "bash",
    "terminal.integrated.cwd": "/home/manimuser/manim"
  },
  "extensions": {
    "recommendations": [
      "ms-python.python",
      "ms-python.vscode-pylance",
      "eamodio.gitlens"
    ]
  }
}
```

Save this in `/home/manimuser/manim/mnm.code-workspace`

Then: File → Open Workspace → select `mnm.code-workspace`

---

## 🚀 Workflow with VS Code Remote

### Typical Development Session

1. **Open VS Code on MacBook Pro**

2. **Connect to container:**
   - Bottom-left corner: Click green icon
   - Select "Connect to Host"
   - Choose `imac-manim`

3. **Edit files directly:**
   - Edit `parts.py`
   - Changes save automatically
   - Files sync via volume mount

4. **Run in integrated terminal:**
   ```bash
   manim -pql parts.py MyProject
   ```

5. **View output:**
   - Videos in `media/videos/`
   - Access from iMac at `/Users/rsatimov/Downloads/mnm/media/`

---

## 🎨 VS Code Tasks for Manim

Create `.vscode/tasks.json` in your project:

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Render Low Quality",
      "type": "shell",
      "command": "manim",
      "args": [
        "-ql",
        "${file}",
        "${input:sceneName}"
      ],
      "group": {
        "kind": "build",
        "isDefault": true
      },
      "presentation": {
        "reveal": "always",
        "panel": "new"
      }
    },
    {
      "label": "Render High Quality",
      "type": "shell",
      "command": "manim",
      "args": [
        "-qh",
        "${file}",
        "${input:sceneName}"
      ],
      "group": "build",
      "presentation": {
        "reveal": "always",
        "panel": "new"
      }
    },
    {
      "label": "Render All Scenes",
      "type": "shell",
      "command": "manim",
      "args": [
        "-qh",
        "${file}"
      ],
      "group": "build"
    }
  ],
  "inputs": [
    {
      "id": "sceneName",
      "type": "promptString",
      "description": "Scene name to render",
      "default": "MyScene"
    }
  ]
}
```

**Use tasks:**
- ⌘+Shift+B → Select task
- Or Terminal → Run Task

---

## 📝 VS Code Launch Configuration

Create `.vscode/launch.json` for debugging:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Python: Current File",
      "type": "python",
      "request": "launch",
      "program": "${file}",
      "console": "integratedTerminal",
      "justMyCode": true
    },
    {
      "name": "Manim: Render Scene",
      "type": "python",
      "request": "launch",
      "module": "manim",
      "args": [
        "-ql",
        "${file}",
        "${input:sceneName}"
      ],
      "console": "integratedTerminal"
    }
  ],
  "inputs": [
    {
      "id": "sceneName",
      "type": "promptString",
      "description": "Scene name",
      "default": "MyScene"
    }
  ]
}
```

---

## 🔧 VS Code Settings for Manim

Create `.vscode/settings.json`:

```json
{
  "python.defaultInterpreterPath": "/usr/bin/python3",
  "python.terminal.activateEnvironment": false,
  "python.linting.enabled": true,
  "python.linting.pylintEnabled": false,
  "python.linting.flake8Enabled": false,
  "python.formatting.provider": "none",
  "files.exclude": {
    "**/__pycache__": true,
    "**/*.pyc": true,
    "**/.cache": true,
    ".DS_Store": true
  },
  "files.watcherExclude": {
    "**/media/videos/**": true,
    "**/media/images/**": true,
    "**/__pycache__/**": true
  },
  "search.exclude": {
    "**/media/videos": true,
    "**/media/images": true,
    "**/__pycache__": true
  },
  "[python]": {
    "editor.tabSize": 4,
    "editor.insertSpaces": true,
    "editor.formatOnSave": false
  },
  "terminal.integrated.defaultProfile.linux": "bash",
  "terminal.integrated.cwd": "/home/manimuser/manim"
}
```

---

## 💡 Pro Tips

### 1. Multiple Terminals
- Open multiple terminals in VS Code
- Each runs in container
- Perfect for: editing code, running manim, monitoring logs

### 2. Git Integration
- VS Code shows file changes
- Stage/commit directly in UI
- View diffs visually

### 3. File Watching
- VS Code watches for changes
- Auto-refresh file tree
- See generated videos appear

### 4. Keyboard Shortcuts
- ⌘+\` : Toggle terminal
- ⌘+P : Quick file open
- ⌘+Shift+E : Explorer
- ⌘+Shift+F : Search

### 5. Split Editors
- Edit multiple files side by side
- Compare scenes
- Reference documentation

---

## 🐛 Troubleshooting VS Code Connection

### Connection Fails

```bash
# Check container is running
docker ps

# Check SSH is working
ssh -p 2727 manimuser@10.25.0.82

# Restart VS Code Server in container
ssh -p 2727 manimuser@10.25.0.82
rm -rf ~/.vscode-server
exit
# Reconnect from VS Code
```

### Slow Performance

```bash
# Exclude large directories in VS Code settings
"files.watcherExclude": {
  "**/media/**": true
}
```

### Extensions Not Working

- Make sure to install "in SSH: imac-manim"
- Not locally on MacBook Pro
- Check extension compatibility with remote

---

## 📊 Comparison: SSH Terminal vs VS Code

| Feature | SSH Terminal | VS Code Remote |
|---------|-------------|----------------|
| File editing | vim/nano | VS Code editor |
| Multiple files | Switch with vim | Tabs/split view |
| IntelliSense | No | Yes |
| Git UI | Command line | Visual UI |
| Debugging | No | Yes |
| Extensions | No | Yes |
| Terminal | Single | Multiple |
| File browser | `ls` | Tree view |

**Use both!**
- VS Code for development
- SSH terminal for quick commands

---

## 🎯 Best Practices

1. **Always connect to container, not iMac directly**
   - Connect to: `imac-manim` (container via SSH)
   - Not to: iMac filesystem

2. **Install extensions in container**
   - Click "Install in SSH: imac-manim"
   - Not on local machine

3. **Use workspace file**
   - Saves settings per project
   - Easy to share

4. **Exclude large directories**
   - Don't watch `media/videos/`
   - Prevents slowdown

5. **Use integrated terminal**
   - Already in container
   - Same environment as code

---

## 🚀 Quick Start Guide

1. Open VS Code on MacBook Pro
2. Install Remote-SSH extension
3. Add to `~/.ssh/config`:
   ```
   Host imac-manim
       HostName 10.25.0.82
       User manimuser
       Port 2727
   ```
4. Connect: ⌘+Shift+P → "Remote-SSH: Connect to Host"
5. Open folder: `/home/manimuser/manim`
6. Install Python extension in container
7. Start coding!

---

## ✅ You're All Set!

Your setup now includes:
- ✅ SSH access for terminal work
- ✅ VS Code Remote for visual development
- ✅ Automatic file sync via volume mount
- ✅ Full development environment in container
- ✅ Edit on MacBook Pro, execute in container

**Best of both worlds!** 🎉
