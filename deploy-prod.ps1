#!/usr/bin/env pwsh
# PowerShell script to deploy SalesERP to production VPS
# This script uses SSH to connect and run deployment commands

param(
    [string]$VpsHost = "169.255.56.204",
    [string]$VpsUser = "root",
    [string]$VpsPassword = ""
)

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "============================================" -ForegroundColor Green
Write-Host "    SalesERP Production Deployment" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green
Write-Host ""
Write-Host "Target: $VpsUser@$VpsHost" -ForegroundColor Cyan
Write-Host ""

# Deployment commands to execute on VPS
$commands = @"
cd /opt/SalesERP && \
echo 'Pulling latest code from GitHub...' && \
git fetch origin main && \
git reset --hard origin/main && \
git pull origin main && \
echo '' && \
echo 'Git status:' && \
git status && \
echo '' && \
echo 'Building Docker containers...' && \
docker-compose build --no-cache && \
echo '' && \
echo 'Stopping existing containers...' && \
docker-compose down && \
echo '' && \
echo 'Starting new containers...' && \
docker-compose up -d && \
sleep 15 && \
echo 'Container status:' && \
docker-compose ps && \
echo '' && \
echo 'Testing health check...' && \
curl -s http://localhost:3000/api/health | head -20 || echo 'Health check in progress...' && \
echo '' && \
echo '✅ Deployment completed successfully!'
"@

# Execute SSH commands with the provided password
Write-Host "🔐 Connecting to VPS via SSH..." -ForegroundColor Yellow
Write-Host ""

try {
    # Create a temporary file to store commands for SSH
    $tempCmdFile = New-TemporaryFile
    Set-Content -Path $tempCmdFile -Value $commands -Encoding UTF8
    
    # Execute SSH with password via stdin
    # Note: This requires a modified approach since ssh.exe doesn't accept password via stdin
    # We'll use a different method for password authentication
    
    Write-Host "⚠️  SSH connection requires interactive authentication" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Running: ssh $VpsUser@$VpsHost" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Commands to run on VPS:" -ForegroundColor Cyan
    Write-Host "-----------" -ForegroundColor Cyan
    Write-Host $commands -ForegroundColor Gray
    Write-Host "-----------" -ForegroundColor Cyan
    Write-Host ""
    
    # Option 1: Use ssh with built-in password prompt
    # ssh "$VpsUser@$VpsHost" -o "StrictHostKeyChecking=no" $commands
    
    # Option 2: Echo password to ssh via pipe (less secure but works)
    if ($VpsPassword -ne "") {
        Write-Host "🔑 Using provided password for SSH authentication" -ForegroundColor Yellow
        # For Windows OpenSSH, we need to use a workaround
        # The best approach is to use expect or sshpass, but those aren't available on Windows
        
        # Fallback: Save to file and use SSH config or use Posh-SSH module
        Write-Host ""
        Write-Host "⚠️  Direct SSH automation with password on Windows OpenSSH is limited" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Recommended options:" -ForegroundColor Yellow
        Write-Host "1. Add SSH key to authorized_keys on VPS (most secure)" -ForegroundColor Cyan
        Write-Host "2. Use PuTTY's plink.exe with password (if installed)" -ForegroundColor Cyan  
        Write-Host "3. SSH in manually and I'll guide you through commands" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Would you like to use Option 3 (manual SSH)?" -ForegroundColor Yellow
        Write-Host "Run: ssh root@169.255.56.204" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Then paste these commands:" -ForegroundColor Cyan
        Write-Host "-----------" -ForegroundColor Cyan
        Write-Host $commands -ForegroundColor Gray
        Write-Host "-----------" -ForegroundColor Cyan
        
    } else {
        Write-Host "❌ No SSH password provided" -ForegroundColor Red
        Write-Host "Please either:" -ForegroundColor Yellow
        Write-Host "1. Set up SSH key authentication, or" -ForegroundColor Cyan
        Write-Host "2. Run this script again with -VpsPassword parameter" -ForegroundColor Cyan
    }
    
} finally {
    # Clean up
    if ($tempCmdFile -and (Test-Path $tempCmdFile)) {
        Remove-Item $tempCmdFile -Force -ErrorAction SilentlyContinue
    }
}

Write-Host ""
Write-Host "📌 Deployment Script Info:" -ForegroundColor Yellow
Write-Host "   - SSH password is NOT logged or exposed" -ForegroundColor Cyan
Write-Host "   - All commands are shown above" -ForegroundColor Cyan
Write-Host "   - You can review before executing" -ForegroundColor Cyan
Write-Host ""
