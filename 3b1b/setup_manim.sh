#!/bin/bash

# Manim Configuration Setup Script
# This script helps you set up custom_config.yml based on your system

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/custom_config.yml"
CONFIG_EXAMPLE="$SCRIPT_DIR/custom_config.yml.example"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}==============================================================${NC}"
echo -e "${BLUE}       Manim Configuration Setup${NC}"
echo -e "${BLUE}==============================================================${NC}"
echo ""

# Check if config file already exists
if [ -f "$CONFIG_FILE" ]; then
    echo -e "${YELLOW}⚠️  custom_config.yml already exists${NC}"
    read -p "Do you want to overwrite it? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Cancelled. Keeping existing configuration.${NC}"
        exit 0
    fi
fi

# Check if example file exists
if [ ! -f "$CONFIG_EXAMPLE" ]; then
    echo -e "${RED}Error: custom_config.yml.example not found${NC}"
    echo "Please make sure you're running this script from the 3b1b directory"
    exit 1
fi

echo "Please select your setup:"
echo ""
echo -e "${GREEN}1${NC}) Linux/Docker Setup (development in containers)"
echo "   - base: /home/manimuser/manim/3b1b/output"
echo "   - removed_mirror_prefix: /home/manimuser/manim/3b1b/"
echo ""
echo -e "${GREEN}2${NC}) macOS Setup (original configuration)"
echo "   - base: /Users/123qwe/projects/manim/3b1b/output"
echo "   - removed_mirror_prefix: /Users/123qwe/projects/manim/3b1b/"
echo ""
read -p "Enter your choice (1 or 2): " choice

case $choice in
    1)
        echo -e "${GREEN}Setting up Linux/Docker configuration...${NC}"
        cat > "$CONFIG_FILE" << 'EOF'
directories:
  mirror_module_path: True
  removed_mirror_prefix: "/home/manimuser/manim/3b1b/"
  base: "/home/manimuser/manim/3b1b/output"
  subdirs:
    raster_images: "images/raster"
    vector_images: "images/vector"
    three_d_models: "images/models"
    pi_creature_images: "images/pi_creature/svg"
    downloads: "manim_downloads"
    # Use the default value for the rest
universal_import_line: "from manim_imports_ext import *"
window:
  position_string: UR
  monitor_index: 0
  full_screen: False
camera:
  resolution: (1920, 1080)
  background_color: "#000000"
  fps: 30
  background_opacity: 1.0
file_writer:
  saturation: 1.5
text:
  font: "CMU Serif"
  alignment: "CENTER"
tex:
  template: "default"
embed:
  autoreload: True
ignore_manimlib_modules_on_reload: True
EOF
        CONFIG_TYPE="Linux/Docker"
        ;;
    2)
        echo -e "${GREEN}Setting up macOS configuration...${NC}"
        cat > "$CONFIG_FILE" << 'EOF'
directories:
  mirror_module_path: True
  removed_mirror_prefix: "/Users/123qwe/projects/manim/3b1b/"
  base: "/Users/123qwe/projects/manim/3b1b/output"
  subdirs:
    raster_images: "images/raster"
    vector_images: "images/vector"
    three_d_models: "images/models"
    pi_creature_images: "images/pi_creature/svg"
    downloads: "manim_downloads"
    # Use the default value for the rest
universal_import_line: "from manim_imports_ext import *"
window:
  position_string: UR
  monitor_index: 0
  full_screen: False
camera:
  resolution: (1920, 1080)
  background_color: "#000000"
  fps: 30
  background_opacity: 1.0
file_writer:
  saturation: 1.5
text:
  font: "CMU Serif"
  alignment: "CENTER"
tex:
  template: "default"
embed:
  autoreload: True
ignore_manimlib_modules_on_reload: True
EOF
        CONFIG_TYPE="macOS"
        ;;
    *)
        echo -e "${RED}Invalid choice. Exiting.${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}✓ Successfully created custom_config.yml${NC}"
echo -e "${GREEN}✓ Configuration: ${CONFIG_TYPE}${NC}"
echo ""
echo -e "${BLUE}Location:${NC} $CONFIG_FILE"
echo ""
echo -e "${YELLOW}To use a different configuration, run this script again.${NC}"
