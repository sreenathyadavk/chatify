# VPS Deployment Guide - Chatify

Complete step-by-step guide to deploy Chatify on a VPS (Ubuntu 20.04+).

---

## Prerequisites

- VPS with Ubuntu 20.04+ (2GB RAM minimum, 4GB recommended)
- Domain name (optional, but recommended for HTTPS)
- SSH access to your VPS
- Root or sudo privileges

---

## Step 1: Initial VPS Setup

### 1.1 Connect to Your VPS

```bash
ssh root@your-vps-ip
# or
ssh your-username@your-vps-ip
```

### 1.2 Update System

```bash
sudo apt update
sudo apt upgrade -y
```

### 1.3 Create a Non-Root User (if not already done)

```bash
# Create user
sudo adduser chatify

# Add to sudo group
sudo usermod -aG sudo chatify

# Switch to new user
su - chatify
```

---

## Step 2: Install Docker & Docker Compose

### 2.1 Install Docker

```bash
# Install dependencies
sudo apt install -y apt-transport-https ca-certificates curl software-properties-common

# Add Docker GPG key
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

# Add Docker repository
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io

# Add your user to docker group
sudo usermod -aG docker ${USER}

# Apply group changes (or logout/login)
newgrp docker

# Verify installation
docker --version
```

### 2.2 Install Docker Compose

```bash
# Download Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose

# Make executable
sudo chmod +x /usr/local/bin/docker-compose

# Verify installation
docker-compose --version
```

---

## Step 3: Configure Firewall

```bash
# Install UFW if not already installed
sudo apt install -y ufw

# Allow SSH (IMPORTANT: Do this first!)
sudo ufw allow 22/tcp

# Allow HTTP and HTTPS
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Enable firewall
sudo ufw enable

# Check status
sudo ufw status
```

---

## Step 4: Clone Your Repository

### Option A: From GitHub (Recommended)

```bash
# Install git if needed
sudo apt install -y git

# Clone your repository
cd ~
git clone https://github.com/YOUR_USERNAME/YOUR_REPO.git
cd YOUR_REPO
```

### Option B: Upload Files via SCP

From your local machine:

```bash
# Create archive (excluding unnecessary files)
tar --exclude='node_modules' --exclude='target' --exclude='.git' \
    -czf chatify.tar.gz -C "/path/to/Chat Platform" .

# Upload to VPS
scp chatify.tar.gz your-username@your-vps-ip:~/

# On VPS, extract
ssh your-username@your-vps-ip
mkdir -p ~/chatify
tar -xzf chatify.tar.gz -C ~/chatify
cd ~/chatify
```

---

## Step 5: Configure Environment Variables

### 5.1 Copy Environment Template

```bash
cp .env.example .env
```

### 5.2 Generate Secure Credentials

```bash
# Generate MongoDB password
echo "MONGO_PASSWORD=$(openssl rand -base64 32)" >> .env.tmp

# Generate JWT secret
echo "JWT_SECRET=$(openssl rand -base64 64)" >> .env.tmp

# Display generated values
cat .env.tmp
```

### 5.3 Edit .env File

```bash
nano .env
```

Update with your values:

```bash
# MongoDB Configuration
MONGO_USER=chatapp_admin
MONGO_PASSWORD=<paste-generated-password>
MONGO_DATABASE=chatdb

# JWT Configuration
JWT_SECRET=<paste-generated-jwt-secret>

# Application Ports
BACKEND_PORT=4000
FRONTEND_PORT=3000
MONGO_PORT=27017

# Environment
NODE_ENV=production
SPRING_PROFILES_ACTIVE=production
```

Save and exit (Ctrl+X, Y, Enter)

### 5.4 Secure the .env File

```bash
# Remove temporary file
rm .env.tmp

# Set proper permissions
chmod 600 .env
```

---

## Step 6: Validate Security Configuration

```bash
# Make validation script executable
chmod +x validate-security.sh

# Run validation
./validate-security.sh
```

**Expected output**: 0 critical errors, 1 warning (HTTPS - we'll fix this next)

---

## Step 7: Deploy Application

### 7.1 Build and Start Containers

```bash
# Make deploy script executable
chmod +x deploy.sh

# Run deployment
./deploy.sh
```

Or manually:

```bash
docker compose up -d --build
```

### 7.2 Monitor Deployment

```bash
# Watch container status
watch -n 2 docker compose ps

# View logs (Ctrl+C to exit)
docker compose logs -f
```

Wait until you see:
- `chat-mongodb`: `Up X seconds (healthy)`
- `chat-backend`: `Up X seconds`
- `chat-frontend`: `Up X seconds`

### 7.3 Verify Deployment

```bash
# Check backend health
curl http://localhost:4000/actuator/health

# Check frontend
curl -I http://localhost:3000

# Check all containers
docker compose ps
```

---

## Step 8: Configure Domain (Optional but Recommended)

### 8.1 Point Domain to VPS

In your domain registrar (GoDaddy, Namecheap, etc.):

1. Create an **A Record**:
   - Name: `@` (or subdomain like `chat`)
   - Type: `A`
   - Value: `YOUR_VPS_IP`
   - TTL: `3600`

2. Wait for DNS propagation (5-30 minutes)

3. Verify:
   ```bash
   nslookup yourdomain.com
   ```

---

## Step 9: Set Up HTTPS with Let's Encrypt

### 9.1 Install Certbot

```bash
sudo apt install -y certbot python3-certbot-nginx
```

### 9.2 Stop Frontend Container Temporarily

```bash
docker compose stop frontend
```

### 9.3 Obtain SSL Certificate

```bash
# Replace with your domain
sudo certbot certonly --standalone -d yourdomain.com -d www.yourdomain.com
```

Follow the prompts:
- Enter email address
- Agree to terms
- Choose whether to share email

### 9.4 Update Nginx Configuration

```bash
nano nginx/nginx.conf
```

Add SSL configuration:

```nginx
events {
    worker_connections 1024;
}

http {
    include       /etc/nginx/mime.types;
    default_type  application/octet-stream;

    # Redirect HTTP to HTTPS
    server {
        listen 80;
        server_name yourdomain.com www.yourdomain.com;
        return 301 https://$server_name$request_uri;
    }

    # HTTPS Server
    server {
        listen 443 ssl http2;
        server_name yourdomain.com www.yourdomain.com;

        # SSL Configuration
        ssl_certificate /etc/letsencrypt/live/yourdomain.com/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/yourdomain.com/privkey.pem;
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers HIGH:!aNULL:!MD5;
        ssl_prefer_server_ciphers on;

        # Security Headers
        add_header X-Frame-Options "DENY" always;
        add_header X-XSS-Protection "1; mode=block" always;
        add_header X-Content-Type-Options "nosniff" always;
        add_header Referrer-Policy "no-referrer-when-downgrade" always;
        add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;

        # Gzip Compression
        gzip on;
        gzip_vary on;
        gzip_min_length 10240;
        gzip_proxied expired no-cache no-store private auth;
        gzip_types text/plain text/css text/xml text/javascript application/x-javascript application/xml application/json;

        location /api/auth/ {
            proxy_pass http://backend:8080/auth/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        location /api/chat/ {
            proxy_pass http://backend:8080/chat/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        # WebSocket Proxy
        location /ws {
            proxy_pass http://backend:8080/ws;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection "Upgrade";
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        location / {
            root /usr/share/nginx/html;
            index index.html index.htm;
            try_files $uri $uri/ /index.html;
        }
    }
}
```

### 9.5 Update Docker Compose for SSL

Edit `docker-compose.yml`:

```bash
nano docker-compose.yml
```

Add volume mount for SSL certificates in the frontend service:

```yaml
  frontend:
    build:
      context: ./client
      dockerfile: Dockerfile
    container_name: chat-frontend
    restart: always
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - /etc/letsencrypt:/etc/letsencrypt:ro
    depends_on:
      - backend
    networks:
      - chat-network
```

### 9.6 Rebuild and Restart

```bash
# Copy updated nginx.conf to client directory
cp nginx/nginx.conf client/nginx.conf

# Rebuild and restart
docker compose up -d --build
```

### 9.7 Set Up Auto-Renewal

```bash
# Test renewal
sudo certbot renew --dry-run

# Certbot automatically sets up a cron job, verify:
sudo systemctl status certbot.timer
```

---

## Step 10: Configure Automated Backups

### 10.1 Create Backup Script

```bash
nano ~/backup-chatify.sh
```

Add:

```bash
#!/bin/bash

# Load environment variables
source ~/chatify/.env

# Backup directory
BACKUP_DIR=~/chatify-backups
mkdir -p $BACKUP_DIR

# Date stamp
DATE=$(date +%Y%m%d_%H%M%S)

# Backup MongoDB
docker compose -f ~/chatify/docker-compose.yml exec -T mongodb \
  mongodump --out=/data/backup --authenticationDatabase=admin \
  -u $MONGO_USER -p $MONGO_PASSWORD

# Copy backup from container
docker cp chat-mongodb:/data/backup $BACKUP_DIR/mongodb-$DATE

# Compress backup
cd $BACKUP_DIR
tar -czf mongodb-$DATE.tar.gz mongodb-$DATE
rm -rf mongodb-$DATE

# Keep only last 7 days of backups
find $BACKUP_DIR -name "mongodb-*.tar.gz" -mtime +7 -delete

echo "Backup completed: mongodb-$DATE.tar.gz"
```

Make executable:

```bash
chmod +x ~/backup-chatify.sh
```

### 10.2 Schedule Daily Backups

```bash
# Edit crontab
crontab -e

# Add this line (runs daily at 2 AM)
0 2 * * * /home/chatify/backup-chatify.sh >> /home/chatify/backup.log 2>&1
```

---

## Step 11: Set Up Monitoring (Optional)

### 11.1 Install Monitoring Tools

```bash
# Install htop for system monitoring
sudo apt install -y htop

# Install netdata for web-based monitoring
bash <(curl -Ss https://my-netdata.io/kickstart.sh)
```

Access Netdata at: `http://your-vps-ip:19999`

### 11.2 Monitor Docker Containers

```bash
# View container stats
docker stats

# View logs
docker compose logs -f --tail=100
```

---

## Step 12: Final Verification

### 12.1 Test Application

```bash
# From VPS
curl https://yourdomain.com

# Check SSL
curl -I https://yourdomain.com
```

### 12.2 Test from Browser

Open in your browser:
- `https://yourdomain.com` - Should show Chatify login page
- SSL certificate should be valid (green padlock)

### 12.3 Test Registration and Chat

1. Register a new user
2. Login
3. Send messages
4. Test with multiple browser windows

---

## Maintenance Commands

### View Logs

```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f backend
docker compose logs -f frontend
docker compose logs -f mongodb
```

### Restart Services

```bash
# Restart all
docker compose restart

# Restart specific service
docker compose restart backend
```

### Update Application

```bash
# Pull latest code
git pull

# Rebuild and restart
docker compose up -d --build

# Or use zero-downtime update
docker compose up -d --no-deps --build backend
docker compose up -d --no-deps --build frontend
```

### Stop Application

```bash
docker compose down
```

### View Container Status

```bash
docker compose ps
```

### Clean Up Old Images

```bash
docker system prune -a
```

---

## Troubleshooting

### Container Won't Start

```bash
# Check logs
docker compose logs backend

# Check if port is in use
sudo netstat -tulpn | grep :4000
```

### Database Connection Issues

```bash
# Check MongoDB logs
docker compose logs mongodb

# Verify environment variables
docker compose config
```

### SSL Certificate Issues

```bash
# Check certificate
sudo certbot certificates

# Renew manually
sudo certbot renew

# Check nginx config
docker compose exec frontend nginx -t
```

### Out of Disk Space

```bash
# Check disk usage
df -h

# Clean Docker
docker system prune -a --volumes

# Clean old backups
find ~/chatify-backups -name "*.tar.gz" -mtime +7 -delete
```

---

## Security Checklist

- [x] Firewall configured (UFW)
- [x] SSH key authentication (recommended over password)
- [x] Non-root user created
- [x] Environment variables secured
- [x] HTTPS/SSL enabled
- [x] MongoDB not exposed to public
- [x] Automated backups configured
- [x] Auto-renewal for SSL certificates
- [ ] Consider fail2ban for SSH protection
- [ ] Consider setting up monitoring/alerts

---

## Performance Optimization

### Increase Docker Resources

Edit `/etc/docker/daemon.json`:

```json
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  }
}
```

Restart Docker:

```bash
sudo systemctl restart docker
```

### Enable Swap (if needed)

```bash
# Create 2GB swap
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile

# Make permanent
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

---

## Quick Reference

| Task | Command |
|------|---------|
| Start app | `docker compose up -d` |
| Stop app | `docker compose down` |
| View logs | `docker compose logs -f` |
| Restart | `docker compose restart` |
| Update | `git pull && docker compose up -d --build` |
| Backup | `~/backup-chatify.sh` |
| Check status | `docker compose ps` |
| SSL renew | `sudo certbot renew` |

---

## Support

For issues:
1. Check logs: `docker compose logs -f`
2. Verify environment: `./validate-security.sh`
3. Check documentation: `DEPLOYMENT.md`
4. Review architecture: `ARCHITECTURE.md`

---

**Your Chatify application is now live on your VPS!** 🚀
