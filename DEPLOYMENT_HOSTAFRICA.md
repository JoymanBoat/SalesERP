# HostAfrica VPS Deployment Guide

**Latest Commit:** 56bd494 - feat: add expenses, warehouse approvals, POS approvals, and custom tax features

## Pre-Deployment Checklist

Before deploying to HostAfrica VPS, ensure:

- [ ] SSH access to your VPS is verified and working
- [ ] Docker and Docker Compose are installed (`docker --version`, `docker compose version`)
- [ ] Git is installed on the VPS
- [ ] PostgreSQL 17 compatibility verified
- [ ] Sufficient disk space for database and backups (minimum 50GB recommended)
- [ ] HTTPS/TLS certificate acquired (self-signed or CA-signed)
- [ ] Email (SMTP) credentials configured for password resets and notifications
- [ ] Database backup strategy planned and tested

## Deployment Steps

### Step 1: SSH into Your VPS

```bash
ssh your_username@your_hostafrica_vps_ip
```

### Step 2: Clone or Pull Latest Code

**Initial deployment:**
```bash
git clone https://github.com/JoymanBoat/SalesERP.git
cd SalesERP
```

**Existing deployment update:**
```bash
cd /path/to/SalesERP
git pull origin main
```

### Step 3: Prepare Environment Configuration

Create production `.env` file (keep this secure - never commit it):

```bash
# Generate secure secrets (use `openssl rand -hex 32` for 64-char hex values)
cp .env.example .env
```

Edit `.env` with your production values:

```env
# PostgreSQL - Use managed database or Docker container
DATABASE_URL="postgresql://saleserp_app:YOUR_PASSWORD@your_database_host:5432/saleserp?schema=public"

# Authentication and Security
AUTH_SECRET="your-64-character-random-secret-here"
AUTH_URL="https://your-domain.com"  # MUST be HTTPS in production
NOTIFICATIONS_CRON_SECRET="your-64-character-random-secret-here"

# SMTP for Email Verification and Password Resets
SMTP_HOST="your-smtp-server.com"
SMTP_PORT="587"              # or 465 for implicit TLS
SMTP_SECURITY="starttls"     # or "implicit"
SMTP_USER="your-email@example.com"
SMTP_PASSWORD="your-smtp-password"
SMTP_FROM="noreply@your-domain.com"

# Optional: Operations monitoring alerts
OPERATIONS_ALERT_EMAIL="admin@your-domain.com"

# Database Admin Credentials (for Docker initialization only)
POSTGRES_ADMIN_PASSWORD="your-admin-password"
POSTGRES_APP_PASSWORD="your-app-password"
```

**Security Note:** Protect `.env` - restrict file permissions:
```bash
chmod 600 .env
```

### Step 4: Configure Docker for Production

Ensure `compose.yaml` is production-ready:

```bash
# Review the compose configuration
cat compose.yaml

# Ensure no development overrides are active
unset COMPOSE_FILE  # Remove any local overrides
```

For managed PostgreSQL (not Docker), comment out the `db` service:
```yaml
# db:
#   image: ...
```

### Step 5: Build and Deploy

**Before applying migrations, take a database backup:**

```bash
# Create backup (if using Docker PostgreSQL)
docker compose exec -T db pg_dump -U saleserp_app saleserp > backup-$(date +%Y%m%d_%H%M%S).sql

# Or if using managed database
pg_dump -h your_db_host -U saleserp_app -d saleserp > backup-$(date +%Y%m%d_%H%M%S).sql
```

**Build and deploy:**

```bash
# Build production images
docker compose build app migrate

# Start database (if using Docker)
docker compose up -d db
docker compose ps

# Apply database migrations
docker compose run --rm migrate

# Start the application
docker compose up -d --no-deps app

# Verify deployment
docker compose ps
curl -i https://localhost:3000/api/health  # Should return HTTP 200
```

### Step 6: Configure HTTPS

**Using Let's Encrypt with Certbot:**

```bash
# Install Certbot
sudo apt-get update
sudo apt-get install certbot python3-certbot-nginx  # or apache variant

# Obtain certificate
sudo certbot certonly --standalone -d your-domain.com -d www.your-domain.com

# Configure Nginx reverse proxy (example)
# See step below for Nginx setup
```

### Step 7: Set Up Reverse Proxy (Nginx)

Create `/etc/nginx/sites-available/saleserp`:

```nginx
server {
    listen 80;
    server_name your-domain.com www.your-domain.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name your-domain.com www.your-domain.com;

    ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;
    
    # Security headers
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "DENY" always;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
}
```

Enable the site:
```bash
sudo ln -s /etc/nginx/sites-available/saleserp /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

### Step 8: Enable Notifications Scheduler (Optional but Recommended)

The notifications scheduler sends email notifications and reminders:

```bash
# Start the scheduler service
docker compose --profile scheduler up -d --build scheduler

# Monitor the scheduler
docker compose logs -f scheduler

# Note: Run only one scheduler instance across all app deployments
```

### Step 9: Verify Deployment

```bash
# Check all services
docker compose ps

# Verify application health
curl https://your-domain.com/api/health

# Check application logs
docker compose logs --tail=100 app migrate db

# Test email configuration (from app UI or via test script)
# Navigate to login, attempt password reset to verify SMTP
```

### Step 10: Set Up Monitoring and Backups

**Daily backup cron job:**

Create `/root/backup-saleserp.sh`:

```bash
#!/bin/bash
BACKUP_DIR="/backups/saleserp"
mkdir -p $BACKUP_DIR

# Backup database
docker compose -f /path/to/SalesERP/compose.yaml exec -T db pg_dump \
    -U saleserp_app saleserp | gzip > $BACKUP_DIR/saleserp-$(date +%Y%m%d_%H%M%S).sql.gz

# Keep only last 30 days of backups
find $BACKUP_DIR -name "saleserp-*.sql.gz" -mtime +30 -delete

# Optional: Upload to cloud storage
# aws s3 sync $BACKUP_DIR s3://your-backup-bucket/
```

Add to crontab:
```bash
sudo crontab -e
# Add: 2 0 * * * /root/backup-saleserp.sh
```

## Production Deployment Checklist

- [ ] Environment `.env` configured with production secrets
- [ ] Database backup verified and stored securely
- [ ] HTTPS/TLS certificate installed and configured
- [ ] Email (SMTP) credentials configured and tested
- [ ] Application health check passes (`/api/health` returns 200)
- [ ] Reverse proxy (Nginx) configured and working
- [ ] Automated backups scheduled and tested
- [ ] Monitoring/alerting configured
- [ ] Database migrations applied successfully
- [ ] All services healthy in `docker compose ps`

## Troubleshooting

### Application won't start
```bash
# Check logs
docker compose logs app
docker compose logs migrate

# Verify database connectivity
docker compose exec app curl http://localhost:3000/api/health
```

### Database connection fails
```bash
# Check database service
docker compose logs db
docker compose exec db psql -U postgres -c "SELECT 1"

# Verify credentials in .env
grep DATABASE_URL .env
```

### SMTP/Email not working
```bash
# Check SMTP configuration in .env
grep SMTP .env

# Test SMTP from app: Use forgot-password feature or admin email test
```

### High memory/CPU usage
```bash
# Monitor resource usage
docker compose stats

# Check application logs for errors
docker compose logs --tail=50 app
```

## Rollback Procedure

If deployment has issues:

```bash
# Stop the application
docker compose down app

# Revert to previous commit
git checkout PREVIOUS_COMMIT_HASH

# Rebuild and deploy previous version
docker compose build app migrate
docker compose run --rm migrate
docker compose up -d --no-deps app

# Or restore database from backup if schema changes are problematic
```

## Security Considerations

1. **Never commit `.env` or secrets** to Git
2. **Use strong, unique secrets** for all configuration
3. **Restrict file permissions**: `chmod 600 .env`
4. **Use HTTPS exclusively** in production (AUTH_URL must be HTTPS)
5. **Rotate secrets regularly** and monitor for unauthorized access
6. **Keep database backups encrypted** and stored off-host
7. **Restrict database access** to application servers only
8. **Monitor logs for suspicious activity**
9. **Keep Docker and system packages updated**

## Support and Monitoring

- Application health: `GET /api/health`
- Review logs: `docker compose logs --tail=100 [service-name]`
- Database health: `docker compose exec db pg_isready -U saleserp_app`
- Performance: `docker compose stats`

For detailed setup instructions, see [README.md](./README.md) section "Docker deployment" and "Routine deployment".
