@echo off
REM SalesERP Production Deployment Script
REM This script deploys the latest code to the production VPS

setlocal enabledelayedexpansion

echo.
echo ============================================
echo    SalesERP Production Deployment
echo    Host: 169.255.56.204
echo ============================================
echo.

set VPS_HOST=169.255.56.204
set VPS_USER=root

echo Deployment Steps:
echo 1. SSH into the VPS
echo 2. Run the deployment script on the VPS
echo.

echo Connecting to VPS...
echo Please enter your SSH password when prompted.
echo.

REM Display the commands to run
echo Once connected, run this command on the VPS:
echo.
echo   cd /opt/SalesERP ^&^& bash ./deploy-on-vps.sh
echo.
echo Or run these commands:
echo.
echo   cd /opt/SalesERP
echo   git fetch origin main
echo   git reset --hard origin/main
echo   git pull origin main
echo   docker-compose build --no-cache
echo   docker-compose down
echo   docker-compose up -d
echo   sleep 15
echo   docker-compose ps
echo   curl http://localhost:3000/api/health
echo.

REM Start SSH session
ssh %VPS_USER%@%VPS_HOST%

echo.
echo Deployment session ended.
echo.
pause
