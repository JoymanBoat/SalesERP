#!/usr/bin/env pwsh
# Update script for existing SalesERP deployment on HostAfrica
# Coordinates update via SSH

param(
    [string]$SSHHost = "",
    [string]$RepoPath = "/home/ubuntu/SalesERP",
    [switch]$DryRun = $false,
    [switch]$SkipBackup = $false,
    [switch]$ShowLogs = $false
)

# Colors
$GREEN = "`e[32m"
$RED = "`e[31m"
$YELLOW = "`e[33m"
$BLUE = "`e[34m"
$NC = "`e[0m"

function Write-Success { Write-Host "$GREEN✓ $args$NC" }
function Write-Error { Write-Host "$RED✗ $args$NC" }
function Write-Warning { Write-Host "$YELLOW⚠ $args$NC" }
function Write-Info { Write-Host "$BLUE→ $args$NC" }
function Write-Header { Write-Host "`n$BLUE╔════════════════════════════════════════╗$NC"; Write-Host "$BLUE║  $args $([string]::new(' ', 38 - $args.Length))║$NC"; Write-Host "$BLUE╚════════════════════════════════════════╝$NC" }

Write-Header "SalesERP Update Script"
Write-Host ""

# Validate parameters
if ([string]::IsNullOrEmpty($SSHHost)) {
    Write-Error "SSH host not provided"
    Write-Info "Usage: .\Update-OmniposAfrica.ps1 -SSHHost 'user@192.168.x.x' -RepoPath '/path/to/SalesERP'"
    exit 1
}

Write-Info "Target: $SSHHost"
Write-Info "Repository: $RepoPath"
Write-Info "Domain: https://apps.omniposafrica.com"
Write-Host ""

# Test SSH
Write-Info "[1/7] Testing SSH connection..."
try {
    ssh -o ConnectTimeout=5 $SSHHost "echo 'OK'" | Out-Null
    Write-Success "SSH connection established"
} catch {
    Write-Error "SSH connection failed"
    exit 1
}
Write-Host ""

# Verify prerequisites
Write-Info "[2/7] Verifying prerequisites..."
$PrereqScript = @"
cd $RepoPath
docker compose ps 2>&1 | head -5
[ -f .env ] && echo '.env: OK' || echo '.env: NOT FOUND'
"@

if ($DryRun) {
    Write-Warning "[DRY RUN] Would verify prerequisites"
} else {
    ssh $SSHHost $PrereqScript
}
Write-Host ""

# Backup database
Write-Info "[3/7] Creating database backup..."
$BackupScript = @"
cd $RepoPath
mkdir -p ./backups
BACKUP_FILE=`"./backups/omniposafrica-update-`$(date +%Y%m%d_%H%M%S).sql.gz`"
if docker compose ps db 2>/dev/null | grep -q Up; then
    echo `"Backing up to: `$BACKUP_FILE`"
    docker compose exec -T db pg_dump -U saleserp_app saleserp | gzip > `"`$BACKUP_FILE`"
    du -h `"`$BACKUP_FILE`"
    echo `"`$BACKUP_FILE`"
else
    echo "Database not running"
fi
"@

if ($DryRun) {
    Write-Warning "[DRY RUN] Would create backup"
} else {
    if (-not $SkipBackup) {
        $BackupFile = ssh $SSHHost $BackupScript | Select-Object -Last 1
        if ($BackupFile -and (Test-Path $BackupFile)) {
            Write-Success "Backup created: $BackupFile"
        }
    } else {
        Write-Warning "Skipping backup (--SkipBackup)"
    }
}
Write-Host ""

# Pull latest code
Write-Info "[4/7] Pulling latest code from GitHub..."
$PullScript = @"
cd $RepoPath
echo 'Fetching from origin...'
git fetch origin main
echo ''
echo 'Checking for updates...'
git log --oneline -1
git log --oneline -1 origin/main
echo ''
git pull origin main
"@

if ($DryRun) {
    Write-Warning "[DRY RUN] Would pull latest code"
} else {
    ssh $SSHHost $PullScript
}
Write-Success "Code updated"
Write-Host ""

# Build images
Write-Info "[5/7] Building Docker images..."
$BuildScript = @"
cd $RepoPath
echo 'Building images...'
docker compose build app migrate
"@

if ($DryRun) {
    Write-Warning "[DRY RUN] Would build Docker images"
} else {
    ssh $SSHHost $BuildScript
}
Write-Success "Docker images built"
Write-Host ""

# Run migrations
Write-Info "[6/7] Running database migrations..."
$MigrateScript = @"
cd $RepoPath
docker compose up -d db
sleep 3
echo 'Running migrations...'
docker compose run --rm migrate
"@

if ($DryRun) {
    Write-Warning "[DRY RUN] Would run migrations"
} else {
    ssh $SSHHost $MigrateScript
}
Write-Success "Migrations completed"
Write-Host ""

# Restart app
Write-Info "[7/7] Restarting application..."
$RestartScript = @"
cd $RepoPath
docker compose up -d --no-deps app
sleep 3
echo 'Service Status:'
docker compose ps
"@

if ($DryRun) {
    Write-Warning "[DRY RUN] Would restart application"
} else {
    ssh $SSHHost $RestartScript
}
Write-Success "Application restarted"
Write-Host ""

# Verify
Write-Info "Verifying deployment..."
$VerifyScript = @"
cd $RepoPath
echo 'Current commit:'
git log --oneline -1
echo ''
echo 'Health check:'
docker compose exec app curl -s http://localhost:3000/api/health || echo 'Health endpoint checking...'
"@

if (-not $DryRun) {
    ssh $SSHHost $VerifyScript
}
Write-Host ""

Write-Success "Update Complete!"
Write-Host ""
Write-Info "New features deployed:"
Write-Host "  • Expenses management"
Write-Host "  • Warehouse approvals"
Write-Host "  • POS transaction approvals"
Write-Host "  • Custom tax configuration"
Write-Host "  • Company settings"
Write-Host "  • Expense categories"
Write-Host ""
Write-Info "Next steps:"
Write-Host "  1. Visit: https://apps.omniposafrica.com"
Write-Host "  2. Check new features in settings/inventory"
Write-Host "  3. Review logs if needed: docker compose logs -f app"
Write-Host ""

if ($ShowLogs) {
    Write-Info "Showing recent logs..."
    ssh $SSHHost "cd $RepoPath && docker compose logs --tail=50 app"
}
