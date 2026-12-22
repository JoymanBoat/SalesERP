#!/bin/bash
# Deployment script for Help Page Production Fix to HostAfrica VPS
# This script safely deploys the help page fix to apps.omniposafrica.com

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Help Page Production Fix Deployment                  ║${NC}"
echo -e "${BLUE}║   Target: apps.omniposafrica.com                       ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════╝${NC}"
echo ""

# Determine repository path
if [ -z "$REPO_PATH" ]; then
    REPO_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

echo -e "${YELLOW}Repository path: $REPO_PATH${NC}"
cd "$REPO_PATH"

# Verify git status
echo -e "${YELLOW}[1/8] Verifying changes...${NC}"
if ! git diff-index --quiet HEAD --; then
    echo -e "${GREEN}✓ Changes detected and ready to commit${NC}"
else
    echo -e "${YELLOW}⚠ No changes detected${NC}"
fi

CHANGED_FILES=$(git status --porcelain | grep -E "^\s*M|^\s*\?" | wc -l)
echo -e "${GREEN}✓ Files changed: $CHANGED_FILES${NC}"
git status --short
echo ""

# Stage changes
echo -e "${YELLOW}[2/8] Staging changes...${NC}"
git add -A
echo -e "${GREEN}✓ Changes staged${NC}"
echo ""

# Commit changes
echo -e "${YELLOW}[3/8] Committing changes...${NC}"
git commit -m "fix: resolve help page loading issue on production server

- Create API endpoint for manual content (/help/manual-content)
- Update help page to fetch content via HTTP instead of direct file access
- Add static USER_MANUAL.md to public folder for production
- Implement error handling and graceful fallback messaging
- Ensure help page works on all hosting environments including hostafrica

This fix addresses the issue where the help page failed to load on
apps.omniposafrica.com due to unreliable filesystem access in the
production environment. The API-based approach is more robust and
production-ready.

Files changed:
- src/app/help/page.tsx: Updated to fetch from API
- src/app/help/manual-content/route.ts: NEW API endpoint
- public/USER_MANUAL.md: Added static file for builds
- Documentation: Added architecture and deployment guides

Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>" || {
    echo -e "${YELLOW}✓ All changes already committed${NC}"
}
echo ""

# Get latest commit info
COMMIT_HASH=$(git rev-parse --short HEAD)
COMMIT_MSG=$(git log -1 --pretty=%B)
echo -e "${GREEN}✓ Commit: $COMMIT_HASH${NC}"
echo ""

# Push to GitHub
echo -e "${YELLOW}[4/8] Pushing to GitHub...${NC}"
git push origin main
echo -e "${GREEN}✓ Changes pushed to GitHub${NC}"
echo ""

# Build Docker image
echo -e "${YELLOW}[5/8] Building Docker image (Dockerfile.prod)...${NC}"
echo "This may take 2-5 minutes..."
docker build -f Dockerfile.prod -t saleserp:latest -t saleserp:prod .
BUILD_EXIT=$?
if [ $BUILD_EXIT -eq 0 ]; then
    echo -e "${GREEN}✓ Docker image built successfully${NC}"
else
    echo -e "${RED}✗ Docker build failed with exit code $BUILD_EXIT${NC}"
    exit 1
fi
echo ""

# Show image info
echo -e "${YELLOW}[6/8] Docker image information:${NC}"
docker images | grep saleserp | head -1
echo ""

# Save docker image for transfer
echo -e "${YELLOW}[7/8] Preparing for deployment...${NC}"
echo "Image: saleserp:latest"
echo "Size: $(docker images saleserp:latest --format '{{.Size}}')"
echo ""
echo -e "${GREEN}✓ Docker image ready for deployment${NC}"
echo ""

# Deployment instructions
echo -e "${YELLOW}[8/8] Deployment Instructions:${NC}"
echo ""
echo -e "${BLUE}Option A: Using Docker Hub (Recommended)${NC}"
echo "  1. Tag image for registry:"
echo "     docker tag saleserp:latest your-registry/saleserp:latest"
echo "  2. Push to registry:"
echo "     docker push your-registry/saleserp:latest"
echo "  3. SSH into VPS and pull/restart:"
echo "     ssh root@169.255.56.204"
echo "     cd /path/to/SalesERP"
echo "     docker compose pull app"
echo "     docker compose up -d app"
echo ""
echo -e "${BLUE}Option B: Direct VPS Deployment${NC}"
echo "  1. SSH into VPS:"
echo "     ssh root@169.255.56.204"
echo "  2. Pull latest code:"
echo "     cd /path/to/SalesERP"
echo "     git pull origin main"
echo "  3. Build on VPS:"
echo "     docker compose build app"
echo "  4. Restart application:"
echo "     docker compose up -d app"
echo ""
echo -e "${BLUE}Option C: Using scp (For Direct Image Transfer)${NC}"
echo "  1. Save image:"
echo "     docker save saleserp:latest | gzip > saleserp-latest.tar.gz"
echo "  2. Transfer to VPS:"
echo "     scp saleserp-latest.tar.gz root@169.255.56.204:/tmp/"
echo "  3. Load on VPS:"
echo "     ssh root@169.255.56.204 'docker load < /tmp/saleserp-latest.tar.gz'"
echo "  4. Restart app:"
echo "     ssh root@169.255.56.204 'cd /path/to/SalesERP && docker compose up -d app'"
echo ""
echo -e "${GREEN}=== Pre-deployment Complete ===${NC}"
echo ""
echo "Next: Choose deployment method above and execute on production VPS"
echo ""
echo -e "${YELLOW}Post-Deployment Verification:${NC}"
echo "  1. Help page loads: https://apps.omniposafrica.com/help"
echo "  2. API endpoint works: curl https://apps.omniposafrica.com/help/manual-content"
echo "  3. PDF download works"
echo "  4. No errors in server logs: docker logs $(docker ps -q -f name=app)"
echo ""
