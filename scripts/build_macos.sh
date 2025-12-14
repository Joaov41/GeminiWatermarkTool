#!/bin/bash
# =============================================================================
# Gemini Watermark Tool - macOS Build Script
# =============================================================================
# This script builds the tool on macOS using Homebrew dependencies.
#
# Prerequisites:
#   brew install cmake opencv fmt spdlog cli11
#
# Usage:
#   ./scripts/build_macos.sh [--release|--debug] [--universal|--native]
#
# Options:
#   --release    Build in Release mode (default)
#   --debug      Build in Debug mode
#   --universal  Build Universal binary for Intel + Apple Silicon (default)
#   --native     Build for current architecture only
#   --clean      Clean build directory before building
# =============================================================================

set -e  # Exit on error

# Default options
BUILD_TYPE="Release"
BUILD_ARCH="universal"
CLEAN_BUILD=false

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --release)
            BUILD_TYPE="Release"
            shift
            ;;
        --debug)
            BUILD_TYPE="Debug"
            shift
            ;;
        --universal)
            BUILD_ARCH="universal"
            shift
            ;;
        --native)
            BUILD_ARCH="native"
            shift
            ;;
        --clean)
            CLEAN_BUILD=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [--release|--debug] [--universal|--native] [--clean]"
            echo ""
            echo "Options:"
            echo "  --release    Build in Release mode (default)"
            echo "  --debug      Build in Debug mode"
            echo "  --universal  Build Universal binary (Intel + Apple Silicon)"
            echo "  --native     Build for current architecture only"
            echo "  --clean      Clean build directory before building"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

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

echo -e "${BLUE}=== Gemini Watermark Tool - macOS Build ===${NC}"
echo ""

# Check for required tools
echo -e "${YELLOW}Checking prerequisites...${NC}"

if ! command -v cmake &> /dev/null; then
    echo -e "${RED}Error: cmake not found. Install with: brew install cmake${NC}"
    exit 1
fi

if ! command -v brew &> /dev/null; then
    echo -e "${RED}Error: Homebrew not found. Install from https://brew.sh${NC}"
    exit 1
fi

# Check for required Homebrew packages
MISSING_PKGS=""
for pkg in opencv fmt spdlog cli11; do
    if ! brew list $pkg &> /dev/null; then
        MISSING_PKGS="$MISSING_PKGS $pkg"
    fi
done

if [ -n "$MISSING_PKGS" ]; then
    echo -e "${RED}Error: Missing Homebrew packages:$MISSING_PKGS${NC}"
    echo -e "${YELLOW}Install with: brew install$MISSING_PKGS${NC}"
    exit 1
fi

echo -e "${GREEN}All prerequisites found.${NC}"
echo ""

# Clean build directory if requested
if [ "$CLEAN_BUILD" = true ]; then
    echo -e "${YELLOW}Cleaning build directory...${NC}"
    rm -rf "$BUILD_DIR"
fi

# Create build directory
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# Configure CMake
echo -e "${YELLOW}Configuring CMake...${NC}"
echo "  Build Type: $BUILD_TYPE"
echo "  Architecture: $BUILD_ARCH"
echo ""

CMAKE_ARGS="-DCMAKE_BUILD_TYPE=$BUILD_TYPE"

if [ "$BUILD_ARCH" = "universal" ]; then
    CMAKE_ARGS="$CMAKE_ARGS -DCMAKE_OSX_ARCHITECTURES=x86_64;arm64"
fi

cmake "$PROJECT_ROOT" $CMAKE_ARGS

# Build
echo ""
echo -e "${YELLOW}Building...${NC}"
cmake --build . --config "$BUILD_TYPE" --parallel "$(sysctl -n hw.ncpu)"

# Check if build succeeded
if [ -f "$BUILD_DIR/GeminiWatermarkTool" ]; then
    echo ""
    echo -e "${GREEN}=== Build Successful! ===${NC}"
    echo ""
    echo -e "Executable: ${BLUE}$BUILD_DIR/GeminiWatermarkTool${NC}"
    echo ""

    # Show file info
    file "$BUILD_DIR/GeminiWatermarkTool"
    echo ""

    # Show size
    SIZE=$(ls -lh "$BUILD_DIR/GeminiWatermarkTool" | awk '{print $5}')
    echo -e "Size: ${BLUE}$SIZE${NC}"
    echo ""

    # Usage hint
    echo -e "${YELLOW}Usage:${NC}"
    echo "  $BUILD_DIR/GeminiWatermarkTool <image.jpg>"
    echo "  $BUILD_DIR/GeminiWatermarkTool -i input.jpg -o output.jpg"
else
    echo ""
    echo -e "${RED}Build failed!${NC}"
    exit 1
fi
