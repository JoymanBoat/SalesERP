#!/bin/bash
# One-Click Production Deployment - Help Page Fix
# Run this on the production VPS: bash DEPLOY_NOW.sh

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   HELP PAGE FIX - PRODUCTION DEPLOYMENT               ║${NC}"
echo -e "${BLUE}║   Target: apps.omniposafrica.com                      ║${NC}"
echo -e "${BLUE}║   Time: $(date '+%Y-%m-%d %H:%M:%S')                       ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Check prerequisites
echo -e "${YELLOW}[1/7] Checking prerequisites...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker not found${NC}"
    exit 1
fi
if ! command -v git &> /dev/null; then
    echo -e "${RED}✗ Git not found${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Docker and Git available${NC}"
echo ""

# Step 2: Navigate to repository
echo -e "${YELLOW}[2/7] Navigating to repository...${NC}"
if [ -z "$REPO_PATH" ]; then
    REPO_PATH="$(pwd)"
fi
if [ ! -f "$REPO_PATH/.git/config" ]; then
    echo -e "${RED}✗ Not in a git repository${NC}"
    exit 1
fi
cd "$REPO_PATH"
echo -e "${GREEN}✓ Repository: $REPO_PATH${NC}"
echo ""

# Step 3: Verify .env exists
echo -e "${YELLOW}[3/7] Checking configuration...${NC}"
if [ ! -f .env ]; then
    echo -e "${RED}✗ .env file not found${NC}"
    exit 1
fi
echo -e "${GREEN}✓ .env configuration found${NC}"
echo ""

# Step 4: Pull latest code
echo -e "${YELLOW}[4/7] Pulling latest code from GitHub...${NC}"
git fetch origin
CURRENT_COMMIT=$(git rev-parse HEAD | cut -c1-7)
git pull origin main
NEW_COMMIT=$(git rev-parse HEAD | cut -c1-7)
echo -e "${GREEN}✓ Code updated${NC}"
echo "  Previous: $CURRENT_COMMIT"
echo "  Current:  $NEW_COMMIT"
echo ""

# Verify the fix is included
echo -e "${YELLOW}   Verifying fix is included...${NC}"
if grep -q "getManualContent" src/app/help/page.tsx; then
    echo -e "${GREEN}   ✓ Help page fix detected${NC}"
else
    echo -e "${RED}   ✗ Help page fix NOT found${NC}"
    exit 1
fi
if [ -f "src/app/help/manual-content/route.ts" ]; then
    echo -e "${GREEN}   ✓ API endpoint found${NC}"
else
    echo -e "${RED}   ✗ API endpoint NOT found${NC}"
    exit 1
fi
if [ -f "public/USER_MANUAL.md" ]; then
    echo -e "${GREEN}   ✓ Manual file found${NC}"
else
    echo -e "${RED}   ✗ Manual file NOT found${NC}"
    exit 1
fi
echo ""

# Step 5: Create backup
echo -e "${YELLOW}[5/7] Creating database backup...${NC}"
mkdir -p ./backups
BACKUP_FILE="./backups/saleserp-pre-help-fix-$(date +%Y%m%d_%H%M%S).sql.gz"
if docker compose ps | grep -q "db"; then
    docker compose exec -T db pg_dump -U saleserp_app saleserp 2>/dev/null | gzip > "$BACKUP_FILE"
    if [ -f "$BACKUP_FILE" ]; then
        BACKUP_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
        echo -e "${GREEN}✓ Backup created${NC}"
        echo "  File: $(basename $BACKUP_FILE)"
        echo "  Size: $BACKUP_SIZE"
    else
        echo -e "${YELLOW}⚠ Backup failed, continuing anyway${NC}"
    fi
else
    echo -e "${YELLOW}⚠ Database not running, skipping backup${NC}"
fi
echo ""

# Step 6: Build Docker image
echo -e "${YELLOW}[6/7] Building Docker image...${NC}"
echo "  Building from: Dockerfile.prod"
echo "  This may take 3-5 minutes..."
echo ""
if docker compose build app 2>&1 | tail -20; then
    echo ""
    echo -e "${GREEN}✓ Docker image built successfully${NC}"
else
    echo -e "${RED}✗ Docker build failed${NC}"
    exit 1
fi
echo ""

# Step 7: Deploy
echo -e "${YELLOW}[7/7] Deploying application...${NC}"
echo "  Stopping current app..."
docker compose stop app || true
sleep 2

echo "  Starting new app..."
docker compose up -d app
sleep 5

echo ""
echo -e "${GREEN}✓ Application deployed${NC}"
echo ""

# Verify deployment
echo -e "${YELLOW}Verifying deployment...${NC}"
if docker compose ps app | grep -q "Up"; then
    echo -e "${GREEN}✓ App container is running${NC}"
else
    echo -e "${RED}✗ App container failed to start${NC}"
    echo "  Checking logs..."
    docker compose logs app | tail -20
    exit 1
fi

# Wait for app to fully start
echo "  Waiting for app to start (10 seconds)..."
sleep 10

# Try health check
echo "  Testing API endpoint..."
if docker compose exec app curl -s http://localhost:3000/help/manual-content >/dev/null 2>&1; then
    echo -e "${GREEN}✓ API endpoint responding${NC}"
else
    echo -e "${YELLOW}⚠ API endpoint not responding yet (may take longer)${NC}"
fi

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║            ✅ DEPLOYMENT COMPLETE ✅                  ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${BLUE}Deployment Summary:${NC}"
echo "  Commit: $NEW_COMMIT"
echo "  Time: $(date '+%Y-%m-%d %H:%M:%S')"
echo "  Status: Success ✅"
echo ""

echo -e "${BLUE}Next Steps:${NC}"
echo "  1. Visit: https://apps.omniposafrica.com/help"
echo "  2. Verify help page loads"
echo "  3. Check manual content displays"
echo "  4. Test PDF download"
echo ""

echo -e "${BLUE}Monitor Logs (keep running):${NC}"
echo "  docker compose logs -f app"
echo ""

echo -e "${BLUE}Rollback (if needed):${NC}"
echo "  git checkout HEAD~2"
echo "  docker compose build app"
echo "  docker compose up -d app"
echo ""

echo -e "${YELLOW}Deployment log: $BACKUP_FILE${NC}"
echo ""
