# Production Deployment Guide

## Prerequisites

Before deploying to production, ensure you have:

- [ ] A VPS or cloud server (Ubuntu 20.04+ recommended)
- [ ] Docker and Docker Compose installed
- [ ] Domain name (optional, but recommended for HTTPS)
- [ ] SSL certificate (Let's Encrypt recommended)

## Deployment Steps

### 1. Clone the Repository

```bash
git clone <your-repository-url>
cd chat-platform
```

### 2. Configure Environment Variables

Copy the example environment file and update with your secure values:

```bash
cp .env.example .env
```

Edit `.env` and update the following:

```bash
# Generate secure MongoDB password
MONGO_PASSWORD=$(openssl rand -base64 32)

# Generate secure JWT secret (minimum 256 bits)
JWT_SECRET=$(openssl rand -base64 64)
```

**CRITICAL**: Never commit `.env` to version control!

### 3. Deploy with Docker Compose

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

### 4. Verify Deployment

Check that all containers are running:

```bash
docker compose ps
```

Check health status:

```bash
# Backend health
curl http://localhost:4000/actuator/health

# Frontend
curl http://localhost:3000
```

### 5. Monitor Logs

```bash
# View all logs
docker compose logs -f

# View specific service
docker compose logs -f backend
docker compose logs -f frontend
docker compose logs -f mongodb
```

## Health Checks

The application includes automatic health checks:

- **Backend**: `http://localhost:4000/actuator/health`
- **Frontend**: `http://localhost:3000`
- **MongoDB**: Internal health check via mongosh

Docker will automatically restart unhealthy containers.

## Backup and Recovery

### Create Backup

```bash
# Backup MongoDB data
docker compose exec mongodb mongodump --out=/data/backup --authenticationDatabase=admin -u $MONGO_USER -p $MONGO_PASSWORD

# Copy backup to host
docker cp chat-mongodb:/data/backup ./mongodb-backup-$(date +%Y%m%d)
```

### Restore Backup

```bash
# Copy backup to container
docker cp ./mongodb-backup-YYYYMMDD chat-mongodb:/data/restore

# Restore data
docker compose exec mongodb mongorestore /data/restore --authenticationDatabase=admin -u $MONGO_USER -p $MONGO_PASSWORD
```

## Updating the Application

```bash
# Pull latest changes
git pull

# Rebuild and restart
docker compose up -d --build

# Remove old images
docker image prune -f
```

## Troubleshooting

### Container won't start

```bash
# Check logs
docker compose logs backend

# Check environment variables
docker compose config
```

### Database connection issues

```bash
# Verify MongoDB is running
docker compose ps mongodb

# Check MongoDB logs
docker compose logs mongodb

# Test connection
docker compose exec backend wget -O- http://localhost:8080/actuator/health
```

### Port conflicts

If ports 3000 or 4000 are already in use, update `.env`:

```bash
BACKEND_PORT=8080
FRONTEND_PORT=80
```

## Security Checklist

- [x] Environment variables externalized to `.env`
- [x] `.env` added to `.gitignore`
- [x] Strong MongoDB password generated
- [x] Strong JWT secret generated (256+ bits)
- [x] MongoDB not exposed to public internet
- [x] Health checks configured
- [ ] HTTPS/SSL configured (see HTTPS Setup below)
- [ ] Firewall configured (allow only 80, 443)
- [ ] Regular backups scheduled
- [ ] Monitoring and alerting set up

## HTTPS Setup (Recommended)

### Using Let's Encrypt with Certbot

1. Install Certbot:

```bash
sudo apt update
sudo apt install certbot python3-certbot-nginx
```

2. Stop the frontend container temporarily:

```bash
docker compose stop frontend
```

3. Obtain SSL certificate:

```bash
sudo certbot certonly --standalone -d yourdomain.com
```

4. Update `nginx/nginx.conf` to use SSL (see example below)

5. Restart containers:

```bash
docker compose up -d
```

### Nginx SSL Configuration Example

Add to `nginx/nginx.conf`:

```nginx
server {
    listen 443 ssl http2;
    server_name yourdomain.com;

    ssl_certificate /etc/letsencrypt/live/yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/yourdomain.com/privkey.pem;
    
    # ... rest of your configuration
}

server {
    listen 80;
    server_name yourdomain.com;
    return 301 https://$server_name$request_uri;
}
```

## Monitoring Endpoints

- **Health**: `/actuator/health`
- **Info**: `/actuator/info`
- **Metrics**: `/actuator/metrics`

Access these at: `http://your-server:4000/actuator/health`

## Support

For issues or questions, refer to:
- [README.md](README.md)
- [ARCHITECTURE.md](ARCHITECTURE.md)
- [API_DOCS.md](API_DOCS.md)
