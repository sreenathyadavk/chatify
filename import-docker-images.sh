#!/bin/bash

# Import Chatify Docker Images
# This script loads Docker images from tar files

echo "📥 Importing Chatify Docker Images"
echo "===================================="
echo ""

# Check if we're in a directory with tar files
if ! ls chatify-*.tar 2>/dev/null 1>&2 && ! ls *.tar 2>/dev/null 1>&2; then
    echo "❌ No .tar files found in current directory"
    echo ""
    echo "Usage:"
    echo "1. Copy the exported images to a directory"
    echo "2. cd into that directory"
    echo "3. Run this script: ./import-docker-images.sh"
    echo ""
    echo "Or specify the directory:"
    echo "./import-docker-images.sh /path/to/images"
    exit 1
fi

# Change to specified directory if provided
if [ ! -z "$1" ]; then
    cd "$1" || exit 1
    echo "📂 Changed to directory: $1"
    echo ""
fi

# Find and load backend image
BACKEND_TAR=$(ls chatify-backend-*.tar 2>/dev/null | head -n 1)
if [ ! -z "$BACKEND_TAR" ]; then
    echo "⏳ Loading backend image from: $BACKEND_TAR"
    docker load -i "$BACKEND_TAR"
    if [ $? -eq 0 ]; then
        echo "✅ Backend image loaded successfully"
    else
        echo "❌ Failed to load backend image"
    fi
    echo ""
else
    echo "⚠️  Backend image not found"
    echo ""
fi

# Find and load frontend image
FRONTEND_TAR=$(ls chatify-frontend-*.tar 2>/dev/null | head -n 1)
if [ ! -z "$FRONTEND_TAR" ]; then
    echo "⏳ Loading frontend image from: $FRONTEND_TAR"
    docker load -i "$FRONTEND_TAR"
    if [ $? -eq 0 ]; then
        echo "✅ Frontend image loaded successfully"
    else
        echo "❌ Failed to load frontend image"
    fi
    echo ""
else
    echo "⚠️  Frontend image not found"
    echo ""
fi

# Pull MongoDB image
echo "⏳ Pulling MongoDB image..."
docker pull mongo:latest
if [ $? -eq 0 ]; then
    echo "✅ MongoDB image pulled successfully"
else
    echo "❌ Failed to pull MongoDB image"
fi
echo ""

echo "===================================="
echo "✅ Import Complete!"
echo ""

# Verify images
echo "📋 Verifying loaded images:"
docker images | grep -E "chatplatform|mongo" || echo "⚠️  No images found"
echo ""

echo "📋 Next Steps:"
echo "1. Copy your .env file to the project directory"
echo "2. Copy docker-compose.yml if not already present"
echo "3. Run: docker compose up -d"
echo ""
echo "Need help? Check the README.txt file in the export directory"
