#!/bin/bash
# =============================================================================
# Gemini Watermark Tool - macOS Packaging Script
# =============================================================================
# Creates a distributable zip archive for macOS.
#
# Prerequisites:
#   - Run build_macos.sh first to create the executable
#
# Usage:
#   ./scripts/package_macos.sh
#
# Output:
#   dist/GeminiWatermarkTool-macos-universal.zip
# =============================================================================

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
BUILD_DIR="$PROJECT_ROOT/build"
DIST_DIR="$PROJECT_ROOT/dist"

echo -e "${BLUE}=== Gemini Watermark Tool - macOS Packaging ===${NC}"
echo ""

# Check if executable exists
if [ ! -f "$BUILD_DIR/GeminiWatermarkTool" ]; then
    echo -e "${RED}Error: Executable not found at $BUILD_DIR/GeminiWatermarkTool${NC}"
    echo -e "${YELLOW}Run ./scripts/build_macos.sh first${NC}"
    exit 1
fi

# Get version from executable
VERSION=$("$BUILD_DIR/GeminiWatermarkTool" --version 2>/dev/null || echo "unknown")
echo -e "Version: ${BLUE}$VERSION${NC}"

# Determine architecture
ARCH=$(file "$BUILD_DIR/GeminiWatermarkTool" | grep -o "x86_64\|arm64" | sort -u | tr '\n' '-' | sed 's/-$//')
if [ -z "$ARCH" ]; then
    ARCH="universal"
elif echo "$ARCH" | grep -q "x86_64.*arm64\|arm64.*x86_64"; then
    ARCH="universal"
fi
echo -e "Architecture: ${BLUE}$ARCH${NC}"

# Create dist directory
mkdir -p "$DIST_DIR"

# Create staging directory
STAGE_DIR="$DIST_DIR/GeminiWatermarkTool"
rm -rf "$STAGE_DIR"
mkdir -p "$STAGE_DIR"

# Copy files
echo ""
echo -e "${YELLOW}Packaging files...${NC}"

# Copy executable
cp "$BUILD_DIR/GeminiWatermarkTool" "$STAGE_DIR/"
chmod +x "$STAGE_DIR/GeminiWatermarkTool"

# Copy documentation
cp "$PROJECT_ROOT/README.md" "$STAGE_DIR/"
cp "$PROJECT_ROOT/LICENSE" "$STAGE_DIR/"

# Create a simple usage file
cat > "$STAGE_DIR/USAGE.txt" << 'EOF'
Gemini Watermark Tool - macOS Usage
====================================

Quick Start:
  ./GeminiWatermarkTool image.jpg           # Edit in-place
  ./GeminiWatermarkTool -i in.jpg -o out.jpg  # Specify output

Batch Processing:
  ./GeminiWatermarkTool -i ./input/ -o ./output/

Options:
  -h, --help        Show help
  -V, --version     Show version
  -v, --verbose     Verbose output
  -q, --quiet       Quiet mode
  --force-small     Force 48x48 watermark
  --force-large     Force 96x96 watermark

First Run (Gatekeeper):
  If macOS blocks the app, right-click and select "Open",
  or run: xattr -d com.apple.quarantine ./GeminiWatermarkTool
EOF

# Create zip archive
ZIP_NAME="GeminiWatermarkTool-v${VERSION}-macos-${ARCH}.zip"
echo ""
echo -e "${YELLOW}Creating archive: $ZIP_NAME${NC}"

cd "$DIST_DIR"
rm -f "$ZIP_NAME"
zip -r "$ZIP_NAME" "GeminiWatermarkTool"

# Cleanup staging
rm -rf "$STAGE_DIR"

# Show result
echo ""
echo -e "${GREEN}=== Packaging Complete ===${NC}"
echo ""
echo -e "Archive: ${BLUE}$DIST_DIR/$ZIP_NAME${NC}"
SIZE=$(ls -lh "$DIST_DIR/$ZIP_NAME" | awk '{print $5}')
echo -e "Size: ${BLUE}$SIZE${NC}"
echo ""

# Verify contents
echo -e "${YELLOW}Archive contents:${NC}"
unzip -l "$DIST_DIR/$ZIP_NAME"
