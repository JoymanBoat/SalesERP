# Deployment Checklist for Help Page Fix

## Pre-Deployment
- [ ] Review all changes in this commit
- [ ] Verify help page loads locally: `npm run dev`
- [ ] Test PDF download works
- [ ] Check browser network tab for successful `/help/manual-content` request

## Deployment Steps

### 1. Build Phase
```bash
# Docker build will automatically:
# ✅ Copy public/USER_MANUAL.md to container
# ✅ Compile updated TypeScript
# ✅ Include API route
# ✅ Bundle updated help page component
```

### 2. Deploy to hostafrica
```bash
# Standard deployment procedure
docker build -f Dockerfile.prod -t saleserp:latest .
docker push saleserp:latest
# Restart container
```

### 3. Post-Deployment Verification

**Step 1: Check Help Page Loads**
```bash
curl -H "Authorization: Bearer YOUR_TOKEN" \
  https://apps.omniposafrica.com/help
# Should respond with 200 OK
```

**Step 2: Check API Endpoint**
```bash
curl https://apps.omniposafrica.com/help/manual-content
# Should respond with JSON: { content: "# OmniPOS user manual..." }
```

**Step 3: Manual Browser Test**
1. Sign in to https://apps.omniposafrica.com
2. Navigate to Help section (top menu)
3. Wait for page to load
4. Verify content displays below quick-start cards
5. Click "Download PDF manual" and verify file downloads

**Step 4: Check Server Logs**
```bash
docker logs CONTAINER_ID | grep -i "manual\|help"
# Should NOT show any "Failed to read USER_MANUAL.md" errors
```

## Success Criteria

✅ Help page loads without 500 errors
✅ Manual content displays inline
✅ PDF download works
✅ No CORS errors in browser console
✅ No file-not-found errors in server logs
✅ Page loads within 2 seconds
✅ Works on both desktop and mobile browsers

## If Something Goes Wrong

### Help page shows "Unable to load manual content"
1. Check server logs for file read errors
2. Verify `public/USER_MANUAL.md` exists in container
3. Check API endpoint: `/help/manual-content`
4. Verify NEXTAUTH_URL is set correctly

### API endpoint returns 404
1. Verify route file exists: `src/app/help/manual-content/route.ts`
2. Check Next.js build output for route compilation
3. Restart container

### Manual content is empty or truncated
1. Verify `public/USER_MANUAL.md` file size (should be ~200KB)
2. Check if file is being copied in Dockerfile
3. Verify no line ending issues (should be LF)

## Rollback Plan

If the fix causes issues:

```bash
# Option 1: Revert to previous tag
docker pull saleserp:PREVIOUS_VERSION
docker stop saleserp
docker run -d saleserp:PREVIOUS_VERSION

# Option 2: Quick fix while investigating
# Remove/comment the getManualContent() fetch to show fallback message
```

## Files Changed Summary
- `src/app/help/page.tsx` - Updated component
- `src/app/help/manual-content/route.ts` - NEW API route
- `public/USER_MANUAL.md` - NEW static file
- `HELP_PAGE_FIX.md` - Documentation
- `HELP_PAGE_PRODUCTION_FIX_SUMMARY.md` - Summary

## Notes
- No database migrations needed
- No environment variable changes needed
- No new dependencies added
- Backward compatible
- PDF generation route unchanged

## Monitoring After Deployment

**Recommended Metrics to Track:**
1. Help page response time
2. `/help/manual-content` endpoint errors
3. User feedback on help page functionality
4. PDF download success rate

Consider adding monitoring/alerting for:
```
GET /help/manual-content returning 5xx errors
GET /help page response time > 3s
```
