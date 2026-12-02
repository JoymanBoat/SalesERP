#!/usr/bin/env pwsh
# Quick Deploy Script for SalesERP on HostAfrica VPS (Windows)
# This script can be run locally to coordinate remote deployment

param(
    [string]$SSHHost = "",
    [string]$RepoPath = "/home/ubuntu/SalesERP",
    [switch]$DryRun = $false
)

# Color output helpers
function Write-Success { Write-Host "✓ $args" -ForegroundColor Green }
function Write-Error { Write-Host "✗ $args" -ForegroundColor Red }
function Write-Warning { Write-Host "⚠ $args" -ForegroundColor Yellow }
function Write-Info { Write-Host "→ $args" -ForegroundColor Cyan }

Write-Info ""
Write-Info "=== SalesERP HostAfrica VPS Deployment (Windows) ==="
Write-Info ""

# Validate SSH host
if ([string]::IsNullOrEmpty($SSHHost)) {
    Write-Error "SSH host not provided"
    Write-Info "Usage: .\Deploy-HostAfrica.ps1 -SSHHost 'user@192.168.1.1' -RepoPath '/path/to/SalesERP'"
    exit 1
}

Write-Info "Target: $SSHHost"
Write-Info "Repository: $RepoPath"
Write-Info ""

# Test SSH connection
Write-Info "[1/5] Testing SSH connection..."
try {
    ssh -o ConnectTimeout=5 $SSHHost "echo 'SSH connection successful'" | Out-Null
    Write-Success "SSH connection established"
} catch {
    Write-Error "SSH connection failed"
    exit 1
}
Write-Info ""

# Check remote prerequisites
Write-Info "[2/5] Checking remote prerequisites..."
$CheckCmd = "
    echo 'Checking prerequisites...'
    command -v docker >/dev/null && echo 'Docker: OK' || echo 'Docker: NOT FOUND'
    command -v docker-compose >/dev/null && echo 'Docker Compose: OK' || (command -v docker >/dev/null && docker compose version >/dev/null 2>&1 && echo 'Docker Compose: OK' || echo 'Docker Compose: NOT FOUND')
    command -v git >/dev/null && echo 'Git: OK' || echo 'Git: NOT FOUND'
    [ -f $RepoPath/.env ] && echo '.env: OK' || echo '.env: NOT FOUND'
"

Write-Info "Remote check output:"
ssh $SSHHost $CheckCmd

Write-Info ""

# Git pull
Write-Info "[3/5] Pulling latest code..."
$PullCmd = "cd $RepoPath && git fetch origin && git pull origin main"
if ($DryRun) {
    Write-Warning "[DRY RUN] Would execute: $PullCmd"
} else {
    ssh $SSHHost $PullCmd
    Write-Success "Code updated"
}
Write-Info ""

# Create backup
Write-Info "[4/5] Creating database backup..."
$BackupCmd = @"
cd $RepoPath
mkdir -p ./backups
BACKUP_FILE=`"./backups/saleserp-pre-deploy-`$(date +%Y%m%d_%H%M%S).sql.gz`"
if docker compose ps 2>/dev/null | grep -q db; then
    docker compose exec -T db pg_dump -U saleserp_app saleserp | gzip > `"`$BACKUP_FILE`"
    echo `"Backup created: `$BACKUP_FILE`"
else
    echo "Database not running, skipping backup"
fi
"@

if ($DryRun) {
    Write-Warning "[DRY RUN] Would execute: $BackupCmd"
} else {
    ssh $SSHHost $BackupCmd
    Write-Success "Backup completed"
}
Write-Info ""

# Deploy
Write-Info "[5/5] Deploying application..."
$DeployCmd = @"
cd $RepoPath

echo 'Building Docker images...'
docker compose build app migrate

echo 'Starting database...'
docker compose up -d db
sleep 5

echo 'Running migrations...'
docker compose run --rm migrate || { echo 'Migrations failed!'; exit 1; }

echo 'Starting application...'
docker compose up -d --no-deps app
sleep 3

echo 'Deployment status:'
docker compose ps

echo 'Health check:'
docker compose exec app curl -s http://localhost:3000/api/health || echo 'Health endpoint not responding'
"@

if ($DryRun) {
    Write-Warning "[DRY RUN] Would execute remote deployment script"
} else {
    ssh $SSHHost $DeployCmd
    Write-Success "Deployment completed"
}

Write-Info ""
Write-Success "=== Deployment Process Complete ==="
Write-Info ""
Write-Info "Next steps:"
Write-Info "1. SSH into server and verify: docker compose ps"
Write-Info "2. Check application logs: docker compose logs -f app"
Write-Info "3. Test HTTPS: curl -k https://your-domain.com/api/health"
Write-Info "4. Test email: Use forgot-password flow"
Write-Info ""
Write-Info "For detailed instructions, see DEPLOYMENT_HOSTAFRICA.md"
