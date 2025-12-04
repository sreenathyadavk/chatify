#!/bin/bash

# Export Chatify Docker Images
# This script saves all Docker images to tar files for portability

echo "🚀 Exporting Chatify Docker Images"
echo "===================================="
echo ""

# Create export directory
EXPORT_DIR="chatify-docker-images"
mkdir -p "$EXPORT_DIR"

# Get timestamp
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

echo "📦 Saving Docker images to: $EXPORT_DIR"
echo ""

# Export backend image
echo "⏳ Exporting backend image..."
docker save chatplatform-backend -o "$EXPORT_DIR/chatify-backend-$TIMESTAMP.tar"
if [ $? -eq 0 ]; then
    echo "✅ Backend image saved: chatify-backend-$TIMESTAMP.tar"
    BACKEND_SIZE=$(du -h "$EXPORT_DIR/chatify-backend-$TIMESTAMP.tar" | cut -f1)
    echo "   Size: $BACKEND_SIZE"
else
    echo "❌ Failed to save backend image"
fi
echo ""

# Export frontend image
echo "⏳ Exporting frontend image..."
docker save chatplatform-frontend -o "$EXPORT_DIR/chatify-frontend-$TIMESTAMP.tar"
if [ $? -eq 0 ]; then
    echo "✅ Frontend image saved: chatify-frontend-$TIMESTAMP.tar"
    FRONTEND_SIZE=$(du -h "$EXPORT_DIR/chatify-frontend-$TIMESTAMP.tar" | cut -f1)
    echo "   Size: $FRONTEND_SIZE"
else
    echo "❌ Failed to save frontend image"
fi
echo ""

# MongoDB is a public image, so we'll just note it
echo "ℹ️  MongoDB is a public image (mongo:latest)"
echo "   No need to export - can be pulled from Docker Hub"
echo ""

# Create metadata file
echo "📝 Creating metadata file..."
cat > "$EXPORT_DIR/README.txt" << EOF
Chatify Docker Images Export
============================
Created: $(date)
Machine: $(hostname)

Contents:
---------
1. chatify-backend-$TIMESTAMP.tar  - Spring Boot backend image
2. chatify-frontend-$TIMESTAMP.tar - Vue 3 + Nginx frontend image

MongoDB:
--------
MongoDB uses the official image: mongo:latest
Pull it on the target system with: docker pull mongo:latest

How to Load on Another PC:
--------------------------
1. Copy this entire folder to the target PC
2. Run: docker load -i chatify-backend-$TIMESTAMP.tar
3. Run: docker load -i chatify-frontend-$TIMESTAMP.tar
4. Run: docker pull mongo:latest
5. Copy your .env file and docker-compose.yml
6. Run: docker compose up -d

Images:
-------
Backend:  chatplatform-backend
Frontend: chatplatform-frontend
MongoDB:  mongo:latest

Notes:
------
- Make sure to copy the .env file separately (NOT included in images)
- Copy docker-compose.yml and nginx configuration
- Images are compatible with x86_64 architecture
- Total export size: $(du -sh "$EXPORT_DIR" | cut -f1)

For automated import, use the import-docker-images.sh script
EOF

echo "✅ Metadata file created: README.txt"
echo ""

# Compress the entire export (optional)
echo "🗜️  Compressing images..."
tar -czf "chatify-images-$TIMESTAMP.tar.gz" -C "." "$EXPORT_DIR"
if [ $? -eq 0 ]; then
    COMPRESSED_SIZE=$(du -h "chatify-images-$TIMESTAMP.tar.gz" | cut -f1)
    echo "✅ Compressed archive created: chatify-images-$TIMESTAMP.tar.gz"
    echo "   Compressed size: $COMPRESSED_SIZE"
    echo ""
    echo "📦 You can:"
    echo "   1. Use individual .tar files from $EXPORT_DIR/"
    echo "   2. Use compressed archive: chatify-images-$TIMESTAMP.tar.gz"
else
    echo "⚠️  Compression failed, but individual .tar files are available"
fi

echo ""
echo "===================================="
echo "✅ Export Complete!"
echo ""
echo "📂 Files created:"
ls -lh "$EXPORT_DIR"
echo ""
if [ -f "chatify-images-$TIMESTAMP.tar.gz" ]; then
    echo "📦 Compressed archive: chatify-images-$TIMESTAMP.tar.gz"
    echo ""
fi

echo "📋 Next Steps:"
echo "1. Copy the images to your target PC:"
echo "   - Option A: Copy $EXPORT_DIR/ folder"
echo "   - Option B: Copy chatify-images-$TIMESTAMP.tar.gz file"
echo ""
echo "2. On the target PC, run:"
echo "   ./import-docker-images.sh"
echo ""
echo "3. Copy these files too:"
echo "   - .env (your environment variables)"
echo "   - docker-compose.yml"
echo "   - nginx/ directory"
echo ""
