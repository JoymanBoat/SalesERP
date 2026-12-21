#!/usr/bin/env bash
# Deployment script to run on production VPS
# This script pulls latest code and rebuilds Docker containers

set -e

echo "============================================"
echo "    SalesERP Production Deployment"
echo "============================================"
echo ""

cd /opt/SalesERP || { echo "❌ /opt/SalesERP not found!"; exit 1; }

echo "📡 Pulling latest code from GitHub..."
git fetch origin main
git reset --hard origin/main
git pull origin main

echo ""
echo "🔍 Checking git status..."
git status
echo ""

echo "🐳 Building Docker containers with latest code..."
echo "   (This may take several minutes...)"
docker-compose build --no-cache

echo ""
echo "⏹️  Stopping existing containers..."
docker-compose down

echo ""
echo "🚀 Starting new containers..."
docker-compose up -d

echo ""
echo "⏳ Waiting 15 seconds for services to start..."
sleep 15

echo ""
echo "🔍 Checking container status..."
docker-compose ps

echo ""
echo "🌐 Testing health check..."
if curl -s http://localhost:3000/api/health >/dev/null 2>&1; then
  echo "✅ Health check passed!"
else
  echo "⚠️  Health check failed - checking logs..."
  docker-compose logs --tail=50
fi

echo ""
echo "✅ Deployment completed!"
echo "   App should be accessible at: http://169.255.56.204"
echo ""
echo "📋 To monitor the app:"
echo "   docker-compose logs -f"
echo ""
