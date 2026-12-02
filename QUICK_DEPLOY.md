# 🚀 Quick Deployment Reference Card

## Git Deployment - COMPLETE ✅

**Latest Commits:**
```
bf3d9ee docs: add deployment summary
1b01f04 scripts: add HostAfrica VPS deployment automation scripts
370c51d docs: add HostAfrica VPS deployment guide
56bd494 feat: add expenses, warehouse approvals, POS approvals, and custom tax features
```

**Push Status:** ✅ All changes pushed to GitHub main branch

---

## HostAfrica VPS Deployment - READY 🎯

### One-Command Deploy (Easiest)

```bash
# 1. SSH to VPS
ssh your_user@your_vps_ip

# 2. Clone repo
git clone https://github.com/JoymanBoat/SalesERP.git
cd SalesERP

# 3. Configure
cp .env.example .env
# Edit .env with your production values
nano .env

# 4. Deploy
bash scripts/deploy-hostafrica.sh
```

**Deployment time:** ~5-10 minutes (depending on build speed)

---

## Environment Setup (.env)

```bash
# CRITICAL SETTINGS - Change these for production:

# 1. Database (use managed DB or Docker)
DATABASE_URL="postgresql://saleserp_app:PASSWORD@db-host:5432/saleserp?schema=public"

# 2. Security (use: openssl rand -hex 32)
AUTH_SECRET="your-64-char-hex-secret"
AUTH_URL="https://your-domain.com"  # MUST be HTTPS!

# 3. Email (SMTP for password resets)
SMTP_HOST="smtp.gmail.com"
SMTP_PORT="587"
SMTP_USER="your-email@gmail.com"
SMTP_PASSWORD="your-app-password"
SMTP_FROM="noreply@your-domain.com"

# 4. Notifications
NOTIFICATIONS_CRON_SECRET="your-64-char-hex-secret"

# 5. Database Admin (Docker only)
POSTGRES_ADMIN_PASSWORD="admin-password"
POSTGRES_APP_PASSWORD="app-password"
```

---

## Verification After Deploy

```bash
# Check all services running
docker compose ps

# Test health endpoint
curl https://your-domain.com/api/health
# Expected: HTTP 200 OK

# View logs
docker compose logs -f app

# Test email
# Navigate to login → Forgot Password → Check email
```

---

## Essential Commands

| Command | Purpose |
|---------|---------|
| `git pull` | Update code |
| `docker compose build app migrate` | Build images |
| `docker compose run --rm migrate` | Apply DB migrations |
| `docker compose up -d app` | Start application |
| `docker compose ps` | Check status |
| `docker compose logs -f app` | View logs (live) |
| `docker compose down` | Stop all services |
| `docker compose exec app curl http://localhost:3000/api/health` | Health check |

---

## Troubleshooting Quick Links

**Problem: App won't start**
```bash
docker compose logs app
# Check for database connection errors
```

**Problem: Database migrations fail**
```bash
docker compose logs migrate
# Review: DEPLOYMENT_HOSTAFRICA.md → Troubleshooting
```

**Problem: Email not sending**
```bash
# Verify SMTP settings in .env
grep SMTP .env
# Test: Use forgot-password in app
```

**Problem: Need to rollback**
```bash
git checkout PREVIOUS_COMMIT_HASH
docker compose build app migrate
docker compose run --rm migrate
docker compose up -d --no-deps app
```

---

## Important Files

| File | Action |
|------|--------|
| `DEPLOYMENT_HOSTAFRICA.md` | Read complete guide (10 min) |
| `DEPLOYMENT_SUMMARY.md` | Full project overview |
| `scripts/deploy-hostafrica.sh` | Run automated deployment |
| `scripts/Deploy-HostAfrica.ps1` | Run from Windows (optional) |
| `Dockerfile` | Container definition |
| `compose.yaml` | Docker Compose config |

---

## Security Checklist

- [ ] `.env` file has restricted permissions: `chmod 600 .env`
- [ ] `.env` NOT committed to Git (verify .gitignore)
- [ ] `AUTH_URL` is HTTPS (required for auth)
- [ ] `AUTH_SECRET` is 64-char random hex
- [ ] SMTP credentials are correct and tested
- [ ] Database backup before migration
- [ ] Off-host backup strategy configured
- [ ] Nginx/reverse proxy has SSL certificate
- [ ] Firewall restricts database access

---

## Support Resources

📖 **Full Documentation**: `DEPLOYMENT_HOSTAFRICA.md`  
🔧 **Troubleshooting**: See deployment guide section 9  
📧 **Email Setup**: Check SMTP_* variables in `.env.example`  
🔐 **Security**: Review deployment guide section "Security Considerations"  

---

## Quick Stats

- **143 files changed** (+5,533 insertions, -944 deletions)
- **7 database migrations** ready to apply
- **54 new files** including tests, features, and documentation
- **2 deployment scripts** (Bash + PowerShell)
- **100% ready** for production deployment

---

**🎯 Status: Ready to deploy!**

Next step: SSH to your HostAfrica VPS and run the deployment script.

```bash
bash scripts/deploy-hostafrica.sh
```

Good luck! 🚀
