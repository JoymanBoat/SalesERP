#!/bin/bash
# Quick Deploy Script for SalesERP on HostAfrica VPS
# This script automates the deployment process

set -e

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== SalesERP HostAfrica VPS Deployment ===${NC}"
echo ""

# Check prerequisites
echo -e "${YELLOW}[1/7] Checking prerequisites...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker is not installed${NC}"
    exit 1
fi
if ! command -v docker compose &> /dev/null; then
    echo -e "${RED}✗ Docker Compose is not installed${NC}"
    exit 1
fi
if ! command -v git &> /dev/null; then
    echo -e "${RED}✗ Git is not installed${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Docker, Docker Compose, and Git are installed${NC}"
echo ""

# Get repository path
if [ -z "$REPO_PATH" ]; then
    REPO_PATH="$(pwd)"
    echo -e "${YELLOW}Using current directory: $REPO_PATH${NC}"
fi

cd "$REPO_PATH"

# Check if .env exists
if [ ! -f .env ]; then
    echo -e "${RED}✗ .env file not found${NC}"
    echo "Please create .env using .env.example as template"
    exit 1
fi
echo -e "${GREEN}✓ .env configuration found${NC}"
echo ""

# Pull latest code
echo -e "${YELLOW}[2/7] Pulling latest code from GitHub...${NC}"
git fetch origin
git pull origin main
echo -e "${GREEN}✓ Code updated${NC}"
echo ""

# Create backup
echo -e "${YELLOW}[3/7] Creating database backup...${NC}"
mkdir -p ./backups
BACKUP_FILE="./backups/saleserp-pre-deploy-$(date +%Y%m%d_%H%M%S).sql.gz"
if docker compose ps | grep -q "db"; then
    docker compose exec -T db pg_dump -U saleserp_app saleserp | gzip > "$BACKUP_FILE"
    echo -e "${GREEN}✓ Backup created: $BACKUP_FILE${NC}"
else
    echo -e "${YELLOW}⚠ Database not found in Docker Compose, skipping backup${NC}"
fi
echo ""

# Build images
echo -e "${YELLOW}[4/7] Building Docker images...${NC}"
docker compose build app migrate
echo -e "${GREEN}✓ Docker images built${NC}"
echo ""

# Start database
echo -e "${YELLOW}[5/7] Starting database...${NC}"
docker compose up -d db
sleep 5
docker compose ps
echo ""

# Run migrations
echo -e "${YELLOW}[6/7] Running database migrations...${NC}"
docker compose run --rm migrate || {
    echo -e "${RED}✗ Migrations failed!${NC}"
    echo "Database has been backed up to: $BACKUP_FILE"
    echo "Please review migration logs and restore backup if needed"
    exit 1
}
echo -e "${GREEN}✓ Migrations completed${NC}"
echo ""

# Start application
echo -e "${YELLOW}[7/7] Starting application...${NC}"
docker compose up -d --no-deps app
sleep 3

# Verify deployment
echo ""
echo -e "${YELLOW}Verifying deployment...${NC}"
if docker compose exec app curl -f http://localhost:3000/api/health > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Application is healthy${NC}"
else
    echo -e "${YELLOW}⚠ Health check endpoint not responding${NC}"
fi

docker compose ps

echo ""
echo -e "${GREEN}=== Deployment Complete ===${NC}"
echo ""
echo "Next steps:"
echo "1. Verify HTTPS is configured in Nginx/reverse proxy"
echo "2. Test application at https://your-domain.com"
echo "3. Test email verification (forgot password flow)"
echo "4. Configure backups and monitoring"
echo ""
echo "For detailed instructions, see DEPLOYMENT_HOSTAFRICA.md"
