#!/usr/bin/env pwsh
# Clear Business Data from SalesERP Database (Remote via SSH)
# Preserves: Superuser account, system settings
# Clears: All business data (products, inventory, customers, sales, etc.)

param(
    [string]$SSHHost = "",
    [string]$RepoPath = "/home/ubuntu/SalesERP",
    [switch]$DryRun = $false,
    [switch]$SkipBackup = $false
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
function Write-Header { Write-Host "`n$BLUE╔════════════════════════════════════════════╗$NC"; Write-Host "$BLUE║  SalesERP Database Cleanup - Clear Data    ║$NC"; Write-Host "$BLUE╚════════════════════════════════════════════╝$NC" }

Write-Header

if ([string]::IsNullOrEmpty($SSHHost)) {
    Write-Error "SSH host not provided"
    Write-Info "Usage: .\Clear-BusinessData.ps1 -SSHHost 'user@192.168.x.x' -RepoPath '/path/to/SalesERP'"
    exit 1
}

Write-Info "Target: $SSHHost"
Write-Info "Repository: $RepoPath"
Write-Host ""

# Test SSH
Write-Info "[1/4] Testing SSH connection..."
try {
    ssh -o ConnectTimeout=5 $SSHHost "echo 'OK'" | Out-Null
    Write-Success "SSH connection established"
} catch {
    Write-Error "SSH connection failed"
    exit 1
}
Write-Host ""

# Backup
Write-Info "[2/4] Creating backup..."
$BackupScript = @"
cd $RepoPath
mkdir -p backups
BACKUP_FILE=`"backups/saleserp-data-backup-`$(date +%Y%m%d_%H%M%S).sql.gz`"
if docker compose ps db 2>/dev/null | grep -q Up; then
    docker compose exec -T db pg_dump -U saleserp_app saleserp | gzip > `"`$BACKUP_FILE`"
    du -h `"`$BACKUP_FILE`"
    echo `"`$BACKUP_FILE`"
fi
"@

if (-not $DryRun -and -not $SkipBackup) {
    $BackupFile = ssh $SSHHost $BackupScript | Select-Object -Last 1
    if ($BackupFile) {
        Write-Success "Backup created: $BackupFile"
    }
} elseif ($SkipBackup) {
    Write-Warning "Skipping backup (--SkipBackup)"
} else {
    Write-Warning "[DRY RUN] Would create backup"
}
Write-Host ""

# Confirmation
Write-Info "[3/4] Confirmation Required"
Write-Host ""
Write-Warning "⚠️  This will PERMANENTLY DELETE all business data!"
Write-Warning "⚠️  Superuser account will be preserved!"
Write-Host ""
Write-Host "Data to be cleared:"
Write-Host "  • Sales and transactions"
Write-Host "  • Products and inventory"
Write-Host "  • Customers and suppliers"
Write-Host "  • POS and approvals"
Write-Host "  • Expenses and receipts"
Write-Host "  • All business data"
Write-Host ""
Write-Host "Data to be preserved:"
Write-Host "  • Superuser account and credentials"
Write-Host "  • Database structure and schema"
Write-Host "  • System settings"
Write-Host ""

if (-not $DryRun) {
    $confirmation = Read-Host "Type 'DELETE ALL DATA' to confirm"
    if ($confirmation -ne "DELETE ALL DATA") {
        Write-Warning "Cancelled."
        exit 0
    }
} else {
    Write-Warning "[DRY RUN] Would request confirmation"
}

Write-Host ""

# Execute cleanup
Write-Info "[4/4] Executing database cleanup..."

$CleanupScript = @"
cd $RepoPath
bash scripts/clear-business-data.sh . false
"@

if ($DryRun) {
    Write-Warning "[DRY RUN] Would execute cleanup script"
} else {
    ssh $SSHHost $CleanupScript
    Write-Success "Database cleanup completed!"
}

Write-Host ""
Write-Success "Cleanup script execution finished"
Write-Host ""
Write-Info "Summary:"
Write-Host "  • All business data cleared"
Write-Host "  • Superuser account preserved"
Write-Host "  • Database ready for fresh start"
Write-Host ""
Write-Info "Next steps:"
Write-Host "  1. Login with superuser account"
Write-Host "  2. Create new organization/store"
Write-Host "  3. Set up fresh data"
Write-Host ""
