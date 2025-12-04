# Docker Image Export & Import Guide

Complete guide for saving and transferring Docker images between machines.

---

## 🎯 Quick Start

### Export Images (Source Machine)
```bash
# Make script executable
chmod +x export-docker-images.sh

# Run export
./export-docker-images.sh
```

### Import Images (Target Machine)
```bash
# Copy the export folder or compressed file to target machine
# Then run:
chmod +x import-docker-images.sh
./import-docker-images.sh
```

---

## 📦 Method 1: Using Provided Scripts (Recommended)

### On Source Machine:

1. **Export images**:
   ```bash
   ./export-docker-images.sh
   ```

2. **Files created**:
   - `chatify-docker-images/` - Folder with individual .tar files
   - `chatify-images-TIMESTAMP.tar.gz` - Compressed archive (easier to transfer)

3. **Transfer to target machine**:
   ```bash
   # Option A: Copy compressed archive (smaller, easier)
   scp chatify-images-20251204_222500.tar.gz user@target-machine:~/
   
   # Option B: Copy entire folder
   scp -r chatify-docker-images/ user@target-machine:~/
   ```

### On Target Machine:

1. **Extract (if using compressed archive)**:
   ```bash
   tar -xzf chatify-images-20251204_222500.tar.gz
   cd chatify-docker-images/
   ```

2. **Import images**:
   ```bash
   chmod +x ../import-docker-images.sh
   ../import-docker-images.sh
   ```

3. **Copy project files**:
   ```bash
   # You also need these files from the source machine:
   # - .env
   # - docker-compose.yml
   # - nginx/nginx.conf
   ```

4. **Start application**:
   ```bash
   docker compose up -d
   ```

---

## 🔧 Method 2: Manual Commands

### Export Images Manually

```bash
# Check your current images
docker images

# Export backend image
docker save chatplatform-backend -o chatify-backend.tar

# Export frontend image
docker save chatplatform-frontend -o chatify-frontend.tar

# Compress for easier transfer
tar -czf chatify-images.tar.gz chatify-backend.tar chatify-frontend.tar

# Check file sizes
ls -lh chatify-*.tar*
```

### Transfer to Another Machine

**Method A: Using SCP (Secure Copy)**
```bash
# Copy to remote system
scp chatify-images.tar.gz user@remote-ip:~/

# Or copy individual files
scp chatify-backend.tar chatify-frontend.tar user@remote-ip:~/
```

**Method B: Using USB Drive**
```bash
# Copy to USB drive
cp chatify-images.tar.gz /media/usb-drive/

# On target machine
cp /media/usb-drive/chatify-images.tar.gz ~/
```

**Method C: Using Cloud Storage**
```bash
# Upload to cloud (Google Drive, Dropbox, etc.)
# Then download on target machine
```

### Import Images Manually

```bash
# On target machine:

# If compressed, extract first
tar -xzf chatify-images.tar.gz

# Load backend image
docker load -i chatify-backend.tar

# Load frontend image
docker load -i chatify-frontend.tar

# Pull MongoDB (public image)
docker pull mongo:latest

# Verify images loaded
docker images
```

---

## 🌐 Method 3: Using Docker Hub (Best for Long-term)

### Push to Docker Hub (One-time setup)

1. **Create Docker Hub account**: https://hub.docker.com

2. **Login to Docker Hub**:
   ```bash
   docker login
   ```

3. **Tag images**:
   ```bash
   docker tag chatplatform-backend YOUR_USERNAME/chatify-backend:latest
   docker tag chatplatform-frontend YOUR_USERNAME/chatify-frontend:latest
   ```

4. **Push to Docker Hub**:
   ```bash
   docker push YOUR_USERNAME/chatify-backend:latest
   docker push YOUR_USERNAME/chatify-frontend:latest
   ```

### Pull from Docker Hub (On any machine)

```bash
# Login (if repository is private)
docker login

# Pull images
docker pull YOUR_USERNAME/chatify-backend:latest
docker pull YOUR_USERNAME/chatify-frontend:latest
docker pull mongo:latest

# Retag to match docker-compose.yml
docker tag YOUR_USERNAME/chatify-backend:latest chatplatform-backend
docker tag YOUR_USERNAME/chatify-frontend:latest chatplatform-frontend
```

**Advantages**:
- ✅ No need to manually transfer files
- ✅ Can pull from anywhere with internet
- ✅ Version control (can tag different versions)
- ✅ Automated builds possible

---

## 📋 Complete Transfer Checklist

### Files to Transfer:

- [ ] Docker images (tar files or via Docker Hub)
- [ ] `.env` file (your environment variables) **IMPORTANT**
- [ ] `docker-compose.yml`
- [ ] `nginx/nginx.conf` (if you customized it)
- [ ] `client/nginx.conf` (used during frontend build)

### Optional but Recommended:

- [ ] `deploy.sh`
- [ ] `validate-security.sh`
- [ ] `export-docker-images.sh`
- [ ] `import-docker-images.sh`
- [ ] All documentation files (README.md, DEPLOYMENT.md, etc.)

---

## 🔍 Verification Steps

After importing on target machine:

```bash
# 1. Check images are loaded
docker images | grep -E "chatplatform|mongo"

# Expected output:
# chatplatform-backend    latest    <image-id>    <size>
# chatplatform-frontend   latest    <image-id>    <size>
# mongo                   latest    <image-id>    <size>

# 2. Verify .env file exists
ls -la .env

# 3. Start containers
docker compose up -d

# 4. Check container status
docker compose ps

# 5. Test application
curl http://localhost:4000/actuator/health
curl http://localhost:3000
```

---

## 💾 Size Information

Typical sizes:
- **Backend image**: ~250 MB (compressed: ~120 MB)
- **Frontend image**: ~45 MB (compressed: ~20 MB)
- **MongoDB image**: ~700 MB (compressed: ~250 MB)
- **Total compressed**: ~400 MB

---

## 🚀 Quick Transfer Methods

### Fastest Methods by Use Case:

**Same Network (LAN)**:
```bash
# Use SCP - very fast on local network
scp -r chatify-docker-images/ user@192.168.1.100:~/
```

**Different Location (Internet)**:
```bash
# Use Docker Hub - no manual file transfer
docker push YOUR_USERNAME/chatify-backend:latest
docker push YOUR_USERNAME/chatify-frontend:latest
```

**No Internet on Target**:
```bash
# Use USB drive with compressed archive
./export-docker-images.sh
cp chatify-images-*.tar.gz /media/usb/
```

**Multiple Target Machines**:
```bash
# Use Docker Hub - pull on all machines
# Or set up private Docker registry
```

---

## 🛠️ Troubleshooting

### "Image not found" after import

```bash
# Check what images were loaded
docker images

# Make sure names match docker-compose.yml
# If not, retag:
docker tag <image-id> chatplatform-backend
docker tag <image-id> chatplatform-frontend
```

### "No space left on device"

```bash
# Clean up unused images
docker system prune -a

# Check disk space
df -h
```

### Images different architecture

```bash
# If you get architecture errors:
# Images are built for x86_64 (most PCs)
# For ARM (Raspberry Pi, Apple M1), rebuild:
docker compose build --no-cache
```

### Transfer interrupted

```bash
# Resume SCP with rsync instead:
rsync -avz --progress chatify-images.tar.gz user@remote:~/
```

---

## 📚 Additional Resources

- **Docker Save Documentation**: https://docs.docker.com/engine/reference/commandline/save/
- **Docker Load Documentation**: https://docs.docker.com/engine/reference/commandline/load/
- **Docker Hub**: https://hub.docker.com

---

## 🎯 Best Practices

1. **Always compress before transfer** - Saves bandwidth and time
2. **Use checksums** - Verify integrity after transfer
   ```bash
   md5sum chatify-images.tar.gz > checksum.txt
   # On target: md5sum -c checksum.txt
   ```
3. **Version your images** - Use tags like `v1.0`, `v2.0`
4. **Don't commit .env** - Transfer separately and securely
5. **Use Docker Hub for production** - More reliable than manual transfer

---

## ⚡ Pro Tips

### Create SHA256 checksums:
```bash
sha256sum chatify-images-*.tar.gz > checksums.txt
# Verify on target:
sha256sum -c checksums.txt
```

### Parallel compression (faster):
```bash
tar -I pigz -cf chatify-images.tar.gz chatify-docker-images/
# Install pigz: sudo apt install pigz
```

### Transfer with progress bar:
```bash
rsync -avz --progress chatify-images.tar.gz user@target:~/
```

### Exclude unnecessary files:
```bash
docker save chatplatform-backend | gzip > backend.tar.gz
# Smaller than regular tar
```

---

**Your images are now portable and can run anywhere! 🚀**
