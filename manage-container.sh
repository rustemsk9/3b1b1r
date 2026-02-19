.#!/bin/bash
# Container and Project Management Script
# Run this on your iMac

CONTAINER_NAME="manim-server"
IMAGE_NAME="my-manim-ssh"
PROJECT_DIR="/Users/rsatimov/Downloads/mnm"
BACKUP_DIR="$HOME/Downloads"

show_menu() {
    clear
    echo "======================================"
    echo "  Manim Docker Management"
    echo "======================================"
    echo ""
    echo "Container Status:"
    docker ps -a --filter "name=$CONTAINER_NAME" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    echo ""
    echo "Available Commands:"
    echo ""
    echo "  CONTAINER MANAGEMENT:"
    echo "    1) Start container"
    echo "    2) Stop container"
    echo "    3) Restart container"
    echo "    4) View container logs"
    echo "    5) Shell into container"
    echo "    6) Remove container"
    echo ""
    echo "  IMAGE MANAGEMENT:"
    echo "    7) Save Docker image (backup environment)"
    echo "    8) Load Docker image"
    echo "    9) Rebuild image from Dockerfile"
    echo "   10) List all images"
    echo ""
    echo "  PROJECT BACKUP:"
    echo "   11) Backup project files (code only)"
    echo "   12) Backup project + videos (full)"
    echo "   13) Restore project backup"
    echo ""
    echo "  GIT OPERATIONS:"
    echo "   14) Initialize Git repository"
    echo "   15) Commit changes"
    echo "   16) Show Git status"
    echo ""
    echo "  INFO:"
    echo "   17) Show disk usage"
    echo "   18) Show what's in volume"
    echo "   19) Show Docker system info"
    echo ""
    echo "    0) Exit"
    echo ""
    echo -n "Enter choice: "
}

start_container() {
    echo "Starting container $CONTAINER_NAME..."
    
    # Check if container exists
    if ! docker ps -a --format "{{.Names}}" | grep -q "^${CONTAINER_NAME}$"; then
        echo "Container does not exist. Creating from image..."
        read -p "Enter image name (default: $IMAGE_NAME): " input_image
        local image_to_use="${input_image:-$IMAGE_NAME}"
        VOLUME_PATH="/Users/rsatimov/Downloads/projects/manim"
        docker run -d --name "$CONTAINER_NAME" -v "$VOLUME_PATH:/home/manimuser/manim" "$image_to_use"
    else
        docker start "$CONTAINER_NAME"
    fi
    
    sleep 2
    docker ps | grep "$CONTAINER_NAME" && echo "✓ Container started" || echo "✗ Failed to start"
}

stop_container() {
    echo "Stopping container $CONTAINER_NAME..."
    docker stop "$CONTAINER_NAME"
    echo "✓ Container stopped"
}

restart_container() {
    echo "Restarting container $CONTAINER_NAME..."
    docker restart "$CONTAINER_NAME"
    sleep 2
    docker ps | grep "$CONTAINER_NAME" && echo "✓ Container restarted" || echo "✗ Failed to restart"
}

view_logs() {
    echo "Container logs (press Ctrl+C to exit):"
    echo "--------------------------------------"
    docker logs -f "$CONTAINER_NAME"
}

shell_into_container() {
    echo "Opening shell in container (type 'exit' to leave)..."
    docker exec -it "$CONTAINER_NAME" bash
}

remove_container() {
    echo "⚠️  WARNING: This will remove the container!"
    echo "Your project files in $PROJECT_DIR are safe (volume mount)."
    echo ""
    read -p "Are you sure? (type 'yes' to confirm): " confirm
    if [ "$confirm" = "yes" ]; then
        docker stop "$CONTAINER_NAME" 2>/dev/null
        docker rm "$CONTAINER_NAME"
        echo "✓ Container removed"
        echo ""
        echo "To recreate, run: ./setup-ssh.sh"
    else
        echo "Cancelled"
    fi
}

save_image() {
    echo "Saving Docker image..."
    echo "This saves the environment (Manim, packages, SSH setup)"
    echo "Size: ~3-5 GB"
    echo ""
    
    read -p "Enter image name to save (default: $IMAGE_NAME): " input_image
    local image_to_save="${input_image:-$IMAGE_NAME}"
    
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    OUTPUT_FILE="$BACKUP_DIR/manim_image_$TIMESTAMP.tar.gz"
    
    echo "Saving to: $OUTPUT_FILE"
    docker save "$image_to_save" | gzip > "$OUTPUT_FILE"
    
    if [ $? -eq 0 ]; then
        SIZE=$(du -h "$OUTPUT_FILE" | cut -f1)
        echo "✓ Image saved successfully"
        echo "  File: $OUTPUT_FILE"
        echo "  Size: $SIZE"
        echo ""
        echo "To load: docker load -i $OUTPUT_FILE"
    else
        echo "✗ Failed to save image"
    fi
}

load_image() {
    echo "Load Docker image"
    echo ""
    echo "Available image backups in $BACKUP_DIR:"
    
    backups=()
    while IFS= read -r backup; do
        backups+=("$backup")
    done < <(ls -1 "$BACKUP_DIR"/manim_image_*.tar.gz 2>/dev/null)
    
    if [ ${#backups[@]} -eq 0 ]; then
        echo "No backups found"
        return
    fi
    
    for i in "${!backups[@]}"; do
        size=$(du -h "${backups[$i]}" | cut -f1)
        printf "  %d) %s (%s)\n" $((i+1)) "$(basename "${backups[$i]}")" "$size"
    done
    echo ""
    read -p "Select backup to load (number): " choice
    
    if [ "$choice" -ge 1 ] 2>/dev/null && [ "$choice" -le ${#backups[@]} ]; then
        image_file="${backups[$((choice-1))]}"
        echo "Loading image from $image_file..."
        docker load -i "$image_file"
        echo "✓ Image loaded"
    else
        echo "Invalid choice"
    fi
}

rebuild_image() {
    echo "Rebuilding Docker image from Dockerfile..."
    echo "This will create a fresh image with current Dockerfile"
    echo ""
    read -p "Continue? (y/n): " confirm
    
    if [ "$confirm" = "y" ]; then
        cd "$PROJECT_DIR"
        docker build -t "$IMAGE_NAME" .
        echo "✓ Image rebuilt"
        echo ""
        echo "Container needs to be recreated to use new image."
        read -p "Recreate container now? (y/n): " recreate
        if [ "$recreate" = "y" ]; then
            docker stop "$CONTAINER_NAME" 2>/dev/null
            docker rm "$CONTAINER_NAME" 2>/dev/null
            ./setup-ssh.sh
        fi
    else
        echo "Cancelled"
    fi
}

list_images() {
    echo "Docker images:"
    docker images
}

backup_project_code() {
    echo "Backing up project files (code only)..."
    
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    OUTPUT_FILE="$BACKUP_DIR/mnm_project_$TIMESTAMP.tar.gz"
    
    echo "Creating backup: $OUTPUT_FILE"
    tar -czf "$OUTPUT_FILE" \
        --exclude='media/videos' \
        --exclude='media/images' \
        --exclude='__pycache__' \
        --exclude='.cache' \
        --exclude='.DS_Store' \
        -C "$(dirname $PROJECT_DIR)" \
        "$(basename $PROJECT_DIR)"
    
    if [ $? -eq 0 ]; then
        SIZE=$(du -h "$OUTPUT_FILE" | cut -f1)
        echo "✓ Project backed up successfully"
        echo "  File: $OUTPUT_FILE"
        echo "  Size: $SIZE"
        echo ""
        echo "Contains: .py, .md, .sh, Dockerfile, etc."
        echo "Excludes: videos, images (too large)"
    else
        echo "✗ Backup failed"
    fi
}

backup_project_full() {
    echo "Backing up project + videos (full backup)..."
    echo "⚠️  WARNING: This can be very large (GBs of videos)!"
    echo ""
    read -p "Continue? (y/n): " confirm
    
    if [ "$confirm" != "y" ]; then
        echo "Cancelled"
        return
    fi
    
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    OUTPUT_FILE="$BACKUP_DIR/mnm_full_$TIMESTAMP.tar.gz"
    
    echo "Creating full backup: $OUTPUT_FILE"
    echo "This may take several minutes..."
    
    tar -czf "$OUTPUT_FILE" \
        --exclude='__pycache__' \
        --exclude='.cache' \
        --exclude='.DS_Store' \
        -C "$(dirname $PROJECT_DIR)" \
        "$(basename $PROJECT_DIR)"
    
    if [ $? -eq 0 ]; then
        SIZE=$(du -h "$OUTPUT_FILE" | cut -f1)
        echo "✓ Full backup completed"
        echo "  File: $OUTPUT_FILE"
        echo "  Size: $SIZE"
    else
        echo "✗ Backup failed"
    fi
}

restore_backup() {
    echo "Restore project backup"
    echo ""
    echo "Available backups in $BACKUP_DIR:"
    ls -lh "$BACKUP_DIR"/mnm_*.tar.gz 2>/dev/null || echo "No backups found"
    echo ""
    read -p "Enter full path to backup file: " backup_file
    
    if [ -f "$backup_file" ]; then
        echo "⚠️  WARNING: This will overwrite files in $PROJECT_DIR"
        read -p "Continue? (type 'yes' to confirm): " confirm
        
        if [ "$confirm" = "yes" ]; then
            echo "Restoring from $backup_file..."
            tar -xzf "$backup_file" -C "$(dirname $PROJECT_DIR)"
            echo "✓ Backup restored to $PROJECT_DIR"
        else
            echo "Cancelled"
        fi
    else
        echo "✗ File not found: $backup_file"
    fi
}

init_git() {
    echo "Initialize Git repository"
    echo ""
    
    if [ -d "$PROJECT_DIR/.git" ]; then
        echo "Git repository already exists!"
        return
    fi
    
    cd "$PROJECT_DIR"
    
    echo "Creating .gitignore..."
    cat > .gitignore << 'EOF'
# Python
__pycache__/
*.py[cod]
.cache/

# Manim
media/videos/
media/images/
media/Tex/
media/texts/

# Docker
.devcontainer/

# macOS
.DS_Store

# Logs
log
*.log

# Keep source files
!*.py
!*.md
!*.sh
!Dockerfile
EOF

    git init
    git add .gitignore *.py *.md *.sh Dockerfile 2>/dev/null
    git commit -m "Initial commit"
    
    echo "✓ Git repository initialized"
    echo ""
    echo "Next steps:"
    echo "  - Add remote: git remote add origin <url>"
    echo "  - Push: git push -u origin main"
}

commit_changes() {
    cd "$PROJECT_DIR"
    
    if [ ! -d ".git" ]; then
        echo "Not a Git repository. Run 'Initialize Git' first."
        return
    fi
    
    echo "Current changes:"
    git status -s
    echo ""
    
    read -p "Commit message: " message
    
    if [ -n "$message" ]; then
        git add *.py *.md *.sh Dockerfile 2>/dev/null
        git commit -m "$message"
        echo "✓ Changes committed"
    else
        echo "Cancelled (empty message)"
    fi
}

git_status() {
    cd "$PROJECT_DIR"
    
    if [ ! -d ".git" ]; then
        echo "Not a Git repository."
        return
    fi
    
    git status
}

disk_usage() {
    echo "Disk usage:"
    echo ""
    echo "Project directory:"
    du -sh "$PROJECT_DIR"
    echo ""
    echo "Project breakdown:"
    du -sh "$PROJECT_DIR"/* 2>/dev/null | sort -h
    echo ""
    echo "Docker:"
    docker system df
}

show_volume_contents() {
    echo "Contents of volume: $PROJECT_DIR"
    echo "--------------------------------------"
    ls -lha "$PROJECT_DIR"
    echo ""
    echo "Media directory:"
    du -sh "$PROJECT_DIR/media"/* 2>/dev/null
}

docker_info() {
    echo "Docker system information:"
    echo "--------------------------------------"
    docker system df
    echo ""
    echo "Running containers:"
    docker ps
    echo ""
    echo "All containers:"
    docker ps -a
    echo ""
    echo "Images:"
    docker images
}

# Main loop
while true; do
    show_menu
    read choice
    
    case $choice in
        1) start_container ;;
        2) stop_container ;;
        3) restart_container ;;
        4) view_logs ;;
        5) shell_into_container ;;
        6) remove_container ;;
        7) save_image ;;
        8) load_image ;;
        9) rebuild_image ;;
        10) list_images ;;
        11) backup_project_code ;;
        12) backup_project_full ;;
        13) restore_backup ;;
        14) init_git ;;
        15) commit_changes ;;
        16) git_status ;;
        17) disk_usage ;;
        18) show_volume_contents ;;
        19) docker_info ;;
        0) echo "Goodbye!"; exit 0 ;;
        *) echo "Invalid choice" ;;
    esac
    
    echo ""
    read -p "Press Enter to continue..."
done
