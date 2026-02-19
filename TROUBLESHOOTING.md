# SSH Connection Error - Troubleshooting Guide

## Error: "Connection reset by peer" or "Connection closed by remote host"

You're experiencing this error:
```
key_exchange_identification: read: Connection reset by peer
```
or
```
kex_exchange_identification: Connection closed by remote host
```

### Root Cause

The SSH daemon inside the container was not properly configured. The issue was:
- Container was exposing port 2727 internally
- But SSH daemon was listening on port 22 (default)
- Port mapping was incorrect: `2727:2727` instead of `2727:22`

### Solution

**I've fixed the Dockerfile and scripts. Now you need to rebuild and restart the container.**

---

## Quick Fix (Run on iMac)

### Option 1: Use the Fix Script (Recommended)

```bash
cd /Users/rsatimov/Downloads/mnm
./fix-ssh.sh
```

This script will:
1. Stop the current container
2. Remove the current container
3. Rebuild the image with fixes
4. Start a new container with correct configuration
5. Verify everything is working

### Option 2: Manual Fix

```bash
cd /Users/rsatimov/Downloads/mnm

# Stop and remove old container
docker stop manim-server
docker rm manim-server

# Rebuild image
docker build -t my-manim-ssh .

# Start new container with correct port mapping
docker run -d \
  --name manim-server \
  --restart unless-stopped \
  -p 2727:22 \
  -v "/Users/rsatimov/Downloads/mnm:/home/manimuser/manim" \
  my-manim-ssh

# Verify it's running
docker ps

# Check SSH daemon is running
docker exec manim-server ps aux | grep sshd
```

---

## Verification Steps

### 1. Check Container is Running (on iMac)
```bash
docker ps
```
You should see `manim-server` in the list.

### 2. Check SSH Daemon (on iMac)
```bash
docker exec manim-server ps aux | grep sshd
```
You should see `/usr/sbin/sshd -D -e` running.

### 3. Check Logs (on iMac)
```bash
docker logs manim-server
```
You should see SSH daemon starting without errors.

### 4. Test Connection (from MacBook Pro)
```bash
# Get your iMac IP first (run on iMac):
# ipconfig getifaddr en0

# From MacBook Pro:
ssh -p 2727 manimuser@<IMAC_IP>
```
Password: `manim123`

### 5. Test Command (from MacBook Pro)
```bash
ssh -p 2727 manimuser@<IMAC_IP> 'manim --version'
```
Should return Manim version without errors.

---

## Understanding the Fix

### What Changed

**Before (broken):**
```dockerfile
EXPOSE 2727
CMD ["/usr/sbin/sshd", "-D", "-e"]
```
```bash
docker run -p 2727:2727 ...  # Wrong!
```
SSH daemon was listening on port 22 inside, but we tried to connect to 2727.

**After (fixed):**
```dockerfile
EXPOSE 22
CMD ["/usr/sbin/sshd", "-D", "-e"]
```
```bash
docker run -p 2727:22 ...  # Correct!
```
SSH daemon listens on port 22 inside (standard), mapped to port 2727 outside.

### Port Mapping Explained
```
-p 2727:22
   ↑    ↑
   │    └── Port inside container (SSH standard port)
   └── Port on host (iMac) - what you connect to
```

From MacBook Pro, you connect to `iMac:2727` → Docker maps to `container:22` → SSH daemon receives connection.

---

## Additional Troubleshooting

### If Container Won't Start

**Check logs:**
```bash
docker logs manim-server
```

**Check if port is already in use:**
```bash
lsof -i :2727
```
If something else is using port 2727, either:
- Stop that service, or
- Use a different port: `-p 2728:22`

### If SSH Still Fails

**1. Test from iMac itself:**
```bash
docker exec -it manim-server bash
# You should get a shell inside the container
```

**2. Check SSH config inside container:**
```bash
docker exec manim-server cat /etc/ssh/sshd_config | grep Port
```
Should show `Port 22`.

**3. Check manimuser password:**
```bash
docker exec manim-server passwd manimuser
# Set a new password
```

**4. Restart SSH daemon:**
```bash
docker exec manim-server pkill sshd
docker exec -d manim-server /usr/sbin/sshd -D -e
```

**5. Check network connectivity:**
```bash
# From MacBook Pro
ping <IMAC_IP>
nc -zv <IMAC_IP> 2727
```

### If You Get "Permission Denied"

**Wrong password:**
- Default is `manim123`
- Try resetting: `docker exec manim-server passwd manimuser`

**SSH keys issue:**
- If you set up SSH keys, make sure they're correct
- Fall back to password: `ssh -o PreferredAuthentications=password -p 2727 manimuser@<IMAC_IP>`

---

## Verify Everything Works

Once connected via SSH, test Manim:

```bash
# In SSH session
cd /home/manimuser/manim
manim --version
python --version
ls -la

# Render test animation
manim -pql start.py HelloWorld

# Check output
ls -la media/videos/start/480p15/
```

---

## Useful Diagnostic Commands

**On iMac:**
```bash
# Container status
docker ps -a

# Container logs
docker logs manim-server
docker logs -f manim-server  # Follow logs

# SSH daemon status
docker exec manim-server ps aux | grep sshd

# Test SSH config
docker exec manim-server /usr/sbin/sshd -t

# Port mapping
docker port manim-server

# Shell into container
docker exec -it manim-server bash

# Restart container
docker restart manim-server
```

**From MacBook Pro:**
```bash
# Verbose SSH connection (shows detailed errors)
ssh -vvv -p 2727 manimuser@<IMAC_IP>

# Test port connectivity
nc -zv <IMAC_IP> 2727
telnet <IMAC_IP> 2727

# Check if you can reach iMac
ping <IMAC_IP>
```

---

## Prevention

To avoid this in the future:

1. **Always use the provided scripts:**
   - `setup-ssh.sh` for initial setup
   - `fix-ssh.sh` for rebuilding

2. **Verify after changes:**
   ```bash
   docker exec manim-server ps aux | grep sshd
   ```

3. **Check logs regularly:**
   ```bash
   docker logs manim-server
   ```

4. **Keep documentation updated:**
   - All scripts now use correct port mapping: `-p 2727:22`

---

## Summary

**The Fix:**
1. Updated Dockerfile to use standard SSH port 22 internally
2. Updated port mapping to `2727:22` (host:container)
3. Added SSH configuration improvements (UseDNS no, GSSAPIAuthentication no)
4. Created `fix-ssh.sh` script for easy rebuilding

**To Apply:**
```bash
cd /Users/rsatimov/Downloads/mnm
./fix-ssh.sh
```

**To Test:**
```bash
ssh -p 2727 manimuser@<IMAC_IP>
```

**If problems persist:**
1. Run `./troubleshoot-ssh.sh` on iMac
2. Check the output for specific errors
3. Review container logs: `docker logs manim-server`

---

## Need More Help?

If you're still experiencing issues after applying the fix:

1. Run the troubleshooting script:
   ```bash
   ./troubleshoot-ssh.sh
   ```

2. Send the output for analysis

3. Check Docker Desktop is running and updated

4. Ensure iMac and MacBook Pro are on the same network

5. Check iMac firewall isn't blocking port 2727

---

**Once fixed, you'll be able to SSH successfully and start learning Manim!**
