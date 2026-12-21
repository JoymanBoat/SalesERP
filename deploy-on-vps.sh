#!/bin/bash
# Quick deployment command for SalesERP production
# Run this on the VPS after SSH is connected

set -e

echo ""
echo "============================================"
echo "    SalesERP Production Deployment"
echo "    Pulling latest code and rebuilding"
echo "============================================"
echo ""

# Navigate to project directory
cd /opt/SalesERP || { echo "ERROR: /opt/SalesERP not found"; exit 1; }

# Step 1: Pull latest code
echo "📡 [1/5] Pulling latest code from GitHub..."
git fetch origin main
git reset --hard origin/main
git pull origin main
echo "✅ Latest code pulled"
echo ""

# Step 2: Build Docker containers  
echo "🐳 [2/5] Building Docker containers with latest code..."
echo "   (This may take 5-10 minutes on first build)..."
docker-compose build --no-cache
echo "✅ Docker build completed"
echo ""

# Step 3: Stop old containers
echo "⏹️  [3/5] Stopping existing containers..."
docker-compose down
echo "✅ Old containers stopped"
echo ""

# Step 4: Start new containers
echo "🚀 [4/5] Starting new containers..."
docker-compose up -d
echo "✅ New containers started"
echo ""

# Step 5: Verify deployment
echo "✅ [5/5] Verifying deployment..."
echo ""
echo "Container Status:"
docker-compose ps
echo ""

echo "⏳ Waiting 15 seconds for services to become ready..."
sleep 15

echo ""
echo "🌐 Testing health check..."
if curl -s http://localhost:3000/api/health >/dev/null 2>&1; then
  echo "✅ Health check PASSED - Application is healthy!"
else
  echo "⚠️  Health check failed or still starting..."
  echo ""
  echo "📋 Checking application logs..."
  docker-compose logs --tail=50
fi

echo ""
echo "================================================"
echo "✅ Deployment Complete!"
echo "================================================"
echo ""
echo "📍 Access your application:"
echo "   http://169.255.56.204"
echo "   http://169.255.56.204/api/health"
echo ""
echo "📋 Useful commands:"
echo "   docker-compose ps          - Show container status"
echo "   docker-compose logs -f     - View live logs"  
echo "   docker-compose down        - Stop all services"
echo "   docker-compose up -d       - Start all services"
echo ""
