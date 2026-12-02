#!/bin/bash
# Update Script for existing SalesERP deployment on HostAfrica
# This pulls the latest code and redeploys with new features

set -e

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  SalesERP Update Script                ║${NC}"
echo -e "${BLUE}║  Updating: https://apps.omniposafrica.com ${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

# Get repository path from argument or use default
REPO_PATH="${1:-.}"
cd "$REPO_PATH"

echo -e "${YELLOW}[1/7] Verifying setup...${NC}"
if [ ! -f .env ]; then
    echo -e "${RED}✗ .env file not found in $REPO_PATH${NC}"
    exit 1
fi

if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker is not installed${NC}"
    exit 1
fi

if ! docker compose ps &> /dev/null; then
    echo -e "${RED}✗ Docker Compose services not running${NC}"
    echo "Start services with: docker compose up -d"
    exit 1
fi

echo -e "${GREEN}✓ Docker and services verified${NC}"
echo ""

# Show current deployment
echo -e "${YELLOW}[2/7] Current deployment status...${NC}"
echo "Repository path: $REPO_PATH"
echo "Current branch and commit:"
git branch -v
echo ""
docker compose ps
echo ""

# Create backup
echo -e "${YELLOW}[3/7] Creating database backup...${NC}"
mkdir -p ./backups
BACKUP_FILE="./backups/omniposafrica-update-$(date +%Y%m%d_%H%M%S).sql.gz"

if docker compose ps db | grep -q "Up"; then
    echo "Backing up database to: $BACKUP_FILE"
    docker compose exec -T db pg_dump -U saleserp_app saleserp | gzip > "$BACKUP_FILE"
    echo -e "${GREEN}✓ Backup created: $BACKUP_FILE${NC}"
    # Show backup file size
    du -h "$BACKUP_FILE"
else
    echo -e "${YELLOW}⚠ Database container not running, skipping backup${NC}"
fi
echo ""

# Pull latest code
echo -e "${YELLOW}[4/7] Pulling latest code from GitHub...${NC}"
echo "Fetching from origin/main..."
git fetch origin main
echo ""
echo "Current HEAD: $(git rev-parse --short HEAD)"
echo "Origin HEAD: $(git rev-parse --short origin/main)"
echo ""

# Show what's new
CHANGES=$(git log --oneline HEAD..origin/main)
if [ -z "$CHANGES" ]; then
    echo -e "${YELLOW}⚠ Already up to date with main branch${NC}"
else
    echo -e "${BLUE}New commits available:${NC}"
    git log --oneline HEAD..origin/main
    echo ""
    echo -e "${YELLOW}Pulling changes...${NC}"
    git pull origin main
fi
echo -e "${GREEN}✓ Code updated${NC}"
echo ""

# Check for migrations
echo -e "${YELLOW}[5/7] Checking for database migrations...${NC}"
MIGRATION_COUNT=$(git log $BACKUP_FILE..HEAD -- 'prisma/migrations' 2>/dev/null | grep "^commit" | wc -l || echo 0)
if [ "$MIGRATION_COUNT" -gt 0 ]; then
    echo -e "${BLUE}Found $MIGRATION_COUNT new migration(s)${NC}"
else
    echo -e "${YELLOW}No new migrations to apply${NC}"
fi
echo ""

# Build updated images
echo -e "${YELLOW}[6/7] Building Docker images...${NC}"
echo "Building app and migrate images..."
docker compose build app migrate
echo -e "${GREEN}✓ Docker images built${NC}"
echo ""

# Apply migrations if needed
if [ "$MIGRATION_COUNT" -gt 0 ] || [ ! -z "$CHANGES" ]; then
    echo -e "${YELLOW}[7/7] Applying database migrations...${NC}"
    
    # Ensure database is running
    docker compose up -d db
    sleep 3
    
    echo "Running migrations..."
    docker compose run --rm migrate
    
    if [ $? -ne 0 ]; then
        echo -e "${RED}✗ Migrations failed!${NC}"
        echo "Database backup available at: $BACKUP_FILE"
        echo "Restore if needed: gunzip < $BACKUP_FILE | psql -d saleserp"
        exit 1
    fi
    echo -e "${GREEN}✓ Migrations completed successfully${NC}"
else
    echo -e "${YELLOW}[7/7] Skipping migrations (no database changes)${NC}"
fi
echo ""

# Restart application with new code
echo -e "${YELLOW}Restarting application with new code...${NC}"
docker compose up -d --no-deps app
sleep 3
echo -e "${GREEN}✓ Application restarted${NC}"
echo ""

# Verify deployment
echo -e "${YELLOW}Final verification...${NC}"
echo ""
echo -e "${BLUE}Service Status:${NC}"
docker compose ps
echo ""

# Health check
echo -e "${BLUE}Health Check:${NC}"
if docker compose exec app curl -s http://localhost:3000/api/health > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Application health check passed${NC}"
else
    echo -e "${YELLOW}⚠ Health check endpoint not responding${NC}"
    echo "Check logs with: docker compose logs -f app"
fi
echo ""

# Show updated commit
echo -e "${BLUE}Deployment Complete!${NC}"
echo ""
echo "Updated to commit:"
git log --oneline -1
echo ""
echo -e "${GREEN}✅ Update successful!${NC}"
echo ""
echo "New features deployed:"
echo "  • Expenses management module"
echo "  • Warehouse receiving and approvals"
echo "  • POS transaction approvals"
echo "  • Custom tax configuration"
echo "  • Company profile settings"
echo "  • Expense categories"
echo "  • Enhanced inventory workflows"
echo ""
echo "Next steps:"
echo "  1. Test the application: https://apps.omniposafrica.com"
echo "  2. Check logs: docker compose logs -f app"
echo "  3. Verify new features in settings/inventory"
echo ""
echo "Backup file: $BACKUP_FILE"
echo "To rollback: docker compose logs migrate (review errors first)"
