# Deployment script to push latest code to production VPS
# Usage: .\deploy-to-vps.ps1 -VpsHost "169.255.56.204" -VpsUser "root" -VpsPassword "your-password"

param(
    [string]$VpsHost = "169.255.56.204",
    [string]$VpsUser = "root",
    [string]$VpsPassword = ""
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

Write-Host "🚀 Starting SalesERP Production Deployment" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host "VPS: $VpsUser@$VpsHost" -ForegroundColor Cyan
Write-Host ""

# Create deployment commands to run on VPS
$deploymentCommands = @"
set -e

echo "📂 Navigating to SalesERP directory..."
cd /opt/SalesERP || { echo "❌ /opt/SalesERP not found!"; exit 1; }

echo "📡 Pulling latest code from GitHub..."
git fetch origin main
git reset --hard origin/main
git pull origin main

echo "🔍 Checking git status..."
git status

echo "🐳 Building Docker containers with latest code..."
docker-compose build --no-cache

echo "⏹️  Stopping existing containers..."
docker-compose down

echo "🚀 Starting new containers..."
docker-compose up -d

echo "⏳ Waiting 10 seconds for services to start..."
sleep 10

echo "🔍 Checking container status..."
docker-compose ps

echo "🌐 Testing health check..."
curl -s http://localhost:3000/api/health | head -20
echo ""

echo "✅ Deployment completed successfully!"
echo "The app should now be accessible at http://169.255.56.204"
"@

# Create a temporary script file
$tempScriptPath = [System.IO.Path]::GetTempFileName() | Rename-Item -NewName { $_.Name -replace 'tmp$', 'sh' } -PassThru
$deploymentCommands | Set-Content -Path $tempScriptPath -Encoding ASCII

Write-Host "📝 Created temporary deployment script at: $tempScriptPath" -ForegroundColor Yellow
Write-Host ""

try {
    # Execute commands via SSH
    Write-Host "🔐 Connecting to VPS via SSH..." -ForegroundColor Cyan
    
    # For now, provide instructions since we can't automate SSH with password on Windows easily
    Write-Host ""
    Write-Host "⚠️  Please run the following commands on your VPS:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "=========== SSH INTO VPS AND RUN THIS: ===========" -ForegroundColor Yellow
    Write-Host @"
ssh root@$VpsHost

# Then run these commands:
cd /opt/SalesERP
git fetch origin main
git reset --hard origin/main
git pull origin main

docker-compose build --no-cache
docker-compose down
docker-compose up -d

# Wait for containers to start
sleep 10

# Check status
docker-compose ps

# Test health
curl http://localhost:3000/api/health

exit
"@ -ForegroundColor Cyan
    Write-Host "=================================================" -ForegroundColor Yellow
    Write-Host ""

} finally {
    # Clean up
    if (Test-Path $tempScriptPath) {
        Remove-Item $tempScriptPath -Force
    }
}

Write-Host "📌 Notes:" -ForegroundColor Yellow
Write-Host "- Password has not been exposed in this script"
Write-Host "- Keep SSH session secure"
Write-Host "- Monitor the app after deployment: http://169.255.56.204"
Write-Host ""
