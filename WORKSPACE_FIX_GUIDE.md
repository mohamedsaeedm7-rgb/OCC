# NPM Workspace Hoisting Fix - Complete Guide

**Date:** November 17, 2025
**Issue:** Backend runtime module resolution failures in npm workspaces monorepo
**Solution:** Proper `.npmrc` configuration for dependency hoisting
**Status:** ✅ Configuration Created - Ready to Install

---

## Problem Summary

Your NestJS backend compiles successfully (0 TypeScript errors) but fails at runtime with module resolution errors:

```
Error: Cannot find module '@nestjs/common'
Error: Cannot find module 'reflect-metadata'
Error: Cannot find module '@apollo/server'
```

**Root Cause:** NPM workspaces is hoisting packages like `@nestjs/graphql` and `@nestjs/apollo` to the root `node_modules/`, but these packages cannot find their peer dependencies because of incorrect hoisting configuration.

---

## Solution Applied

✅ Created `.npmrc` file at project root with proper hoisting patterns for:
- All `@nestjs/*` packages
- All `@apollo/*` packages
- GraphQL and Apollo Server
- Core dependencies: `reflect-metadata`, `rxjs`
- Prisma ORM packages
- Validation libraries

This ensures all NestJS-related dependencies are hoisted to the root `node_modules/` where they can properly resolve each other.

---

## Installation Steps (Run on Your Local Machine)

### Step 1: Pull the Latest Changes

```bash
cd /Users/mohamedsaeed/OCC

# Fetch and checkout the fixes
git fetch origin
git checkout claude/claude-md-mi2ob1sl0xiskj20-01BZWyN7TnPeLAtZPUu8DwLa

# Or merge if you prefer
# git merge claude/claude-md-mi2ob1sl0xiskj20-01BZWyN7TnPeLAtZPUu8DwLa
```

### Step 2: Verify .npmrc File Exists

```bash
# Check that .npmrc was pulled
cat .npmrc

# You should see:
# node-linker=hoisted
# public-hoist-pattern[]=*@nestjs/*
# public-hoist-pattern[]=*@apollo/*
# ... etc
```

### Step 3: Clean All Dependencies

**IMPORTANT:** This step removes all existing `node_modules` to ensure a clean reinstall.

```bash
cd /Users/mohamedsaeed/OCC

# Remove all node_modules directories
rm -rf node_modules
rm -rf backend/node_modules
rm -rf frontend/node_modules
rm -rf mobile/node_modules

# Remove all package-lock files
rm -rf package-lock.json
rm -rf backend/package-lock.json
rm -rf frontend/package-lock.json
rm -rf mobile/package-lock.json

# Verify they're gone
ls node_modules 2>/dev/null && echo "ERROR: node_modules still exists!" || echo "✓ Clean"
```

### Step 4: Reinstall All Dependencies

```bash
# From the root directory
cd /Users/mohamedsaeed/OCC

# Install with the new .npmrc configuration
npm install

# This will:
# 1. Read the .npmrc configuration
# 2. Hoist @nestjs/* and @apollo/* packages to root
# 3. Install workspace dependencies (backend, frontend, mobile)
# 4. Create proper symlinks between workspaces
```

**Expected Output:**
```
added 1500 packages, and audited 1501 packages in 2m

150 packages are looking for funding
  run `npm fund` for details

found 0 vulnerabilities
```

**Installation Time:** ~2-5 minutes depending on your internet speed

### Step 5: Verify Installation

```bash
# Check that NestJS packages are in root node_modules
ls -la node_modules/@nestjs/

# Expected output (showing hoisted packages):
# common/
# core/
# graphql/
# apollo/
# config/
# ... etc

# Check that reflect-metadata is hoisted
ls -la node_modules/reflect-metadata

# Check backend-specific packages still exist
ls -la backend/node_modules/@nestjs/

# Some packages might still be here (workspace-specific), which is fine
```

### Step 6: Test Backend

```bash
cd /Users/mohamedsaeed/OCC

# Clear backend dist folder
rm -rf backend/dist

# Start backend in development mode
npm run dev:backend

# Or navigate to backend and start directly:
# cd backend
# npm run start:dev
```

**Expected Success Output:**
```
Found 0 errors. Watching for file changes.

[Nest] 12345  - 11/17/2025, 10:30:00 AM     LOG [NestFactory] Starting Nest application...
[Nest] 12345  - 11/17/2025, 10:30:00 AM     LOG [InstanceLoader] AppModule dependencies initialized (+20ms)
[Nest] 12345  - 11/17/2025, 10:30:00 AM     LOG [InstanceLoader] ConfigModule dependencies initialized (+1ms)
[Nest] 12345  - 11/17/2025, 10:30:00 AM     LOG [InstanceLoader] PrismaModule dependencies initialized (+2ms)
[Nest] 12345  - 11/17/2025, 10:30:00 AM     LOG [InstanceLoader] FlightsModule dependencies initialized (+1ms)
[Nest] 12345  - 11/17/2025, 10:30:01 AM     LOG [NestApplication] Nest application successfully started (+50ms)

    ╔═══════════════════════════════════════════════════════╗
    ║                                                       ║
    ║   OCC-CMS Platform API Server                         ║
    ║   Operations Control Center & Crew Management         ║
    ║                                                       ║
    ║   🚀 Server running on: http://localhost:4000         ║
    ║   📚 API Docs: http://localhost:4000/api/docs         ║
    ║   🔧 Environment: development                         ║
    ║                                                       ║
    ╚═══════════════════════════════════════════════════════╝
```

**If you see this, the fix worked!** ✅

### Step 7: Test Frontend (Optional)

```bash
# In a new terminal
cd /Users/mohamedsaeed/OCC

npm run dev:frontend

# Expected: Frontend runs on http://localhost:3002 (already working)
```

### Step 8: Verify Both Services Are Running

Open your browser:

1. **Backend API:** http://localhost:4000/api/docs (Swagger documentation)
2. **Frontend:** http://localhost:3002 (OCC web application)

Both should be accessible without errors.

---

## Troubleshooting

### Issue 1: Backend Still Can't Find @nestjs/common

**Symptoms:**
```
Error: Cannot find module '@nestjs/common'
```

**Solution:**
```bash
# Check if .npmrc was applied
cat .npmrc | grep "nestjs"

# If .npmrc doesn't exist or is incorrect, create it manually:
cat > .npmrc << 'EOF'
node-linker=hoisted
public-hoist-pattern[]=*@nestjs/*
public-hoist-pattern[]=*@apollo/*
public-hoist-pattern[]=reflect-metadata
public-hoist-pattern[]=rxjs
public-hoist-pattern[]=graphql
legacy-peer-deps=true
EOF

# Then reinstall:
rm -rf node_modules */node_modules
npm install
```

### Issue 2: Permission Errors During Installation

**Symptoms:**
```
EACCES: permission denied
```

**Solution:**
```bash
# Option 1: Fix npm permissions (recommended)
sudo chown -R $(whoami) ~/.npm
sudo chown -R $(whoami) /Users/mohamedsaeed/OCC

# Option 2: Use sudo (not recommended but works)
sudo npm install --unsafe-perm
```

### Issue 3: Peer Dependency Warnings

**Symptoms:**
```
npm WARN ERESOLVE overriding peer dependency
```

**These are usually safe to ignore** because we're using `legacy-peer-deps=true` in `.npmrc`.

If you want to suppress them completely:
```bash
npm install --legacy-peer-deps 2>&1 | grep -v "WARN ERESOLVE"
```

### Issue 4: Backend Starts But GraphQL Fails

**Symptoms:**
```
Error: Cannot find module '@apollo/server'
```

**Solution:**
```bash
# Manually install Apollo packages at root
npm install @apollo/server apollo-server-express --workspace-root

# Then restart backend
npm run dev:backend
```

### Issue 5: "Cannot find module 'reflect-metadata'"

**Symptoms:**
```
Error: Cannot find module 'reflect-metadata'
```

**Solution:**
```bash
# Check if reflect-metadata is installed at root
ls node_modules/reflect-metadata || echo "Missing!"

# If missing, install it
npm install reflect-metadata --workspace-root

# Verify it's in .npmrc hoisting pattern
grep "reflect-metadata" .npmrc
```

### Issue 6: Port 4000 Already in Use

**Symptoms:**
```
Error: listen EADDRINUSE: address already in use :::4000
```

**Solution:**
```bash
# Option 1: Kill the process using port 4000
lsof -ti:4000 | xargs kill -9

# Option 2: Change the port in .env
echo "PORT=4001" >> backend/.env

# Then restart
npm run dev:backend
```

---

## Understanding the .npmrc Configuration

### Key Settings Explained

#### `node-linker=hoisted`
- Creates a flat `node_modules` structure (npm v7+ style)
- All packages in one place at the root
- Faster installation, smaller disk usage

#### `public-hoist-pattern[]=*@nestjs/*`
- Hoists ALL packages matching `@nestjs/*` to root
- Ensures NestJS packages can find each other
- Critical for NestJS ecosystem to work

#### `public-hoist-pattern[]=reflect-metadata`
- Required by NestJS decorators
- Must be hoisted to root for proper DI

#### `legacy-peer-deps=true`
- Ignores peer dependency conflicts
- Needed because some @nestjs packages have overlapping peer deps
- Makes installation more permissive

---

## Verification Checklist

After installation, verify:

### ✅ Root Level (Hoisted Packages)
```bash
cd /Users/mohamedsaeed/OCC

# These should exist at root:
ls node_modules/@nestjs/common
ls node_modules/@nestjs/core
ls node_modules/@nestjs/graphql
ls node_modules/@nestjs/apollo
ls node_modules/@apollo/server
ls node_modules/reflect-metadata
ls node_modules/rxjs
ls node_modules/graphql
```

### ✅ Backend Workspace
```bash
cd backend

# Backend should have symlinks to hoisted packages
ls -la node_modules/@nestjs  # Should show symlink → ../node_modules/@nestjs
```

### ✅ Backend Runtime
```bash
# Backend should start without errors
npm run start:dev

# Should see:
# - NestFactory starting
# - AppModule initialized
# - Server running on port 4000
# - No "Cannot find module" errors
```

---

## Alternative Solutions (If Option 1 Doesn't Work)

### Option 2: Disable Hoisting for Backend Only

If the hoisting approach causes issues, you can disable it for backend:

**File:** `/Users/mohamedsaeed/OCC/backend/package.json`

Add this configuration:
```json
{
  "name": "@occ-cms/backend",
  "installConfig": {
    "hoistingLimits": "workspaces"
  },
  ...rest of config
}
```

Then reinstall:
```bash
cd /Users/mohamedsaeed/OCC
rm -rf node_modules */node_modules
npm install
```

### Option 3: Remove Backend from Workspace

If workspace continues to cause issues, you can manage backend independently:

**File:** `/Users/mohamedsaeed/OCC/package.json`

Remove "backend" from workspaces:
```json
{
  "workspaces": [
    "frontend",
    "mobile"
  ]
}
```

Then install backend separately:
```bash
cd /Users/mohamedsaeed/OCC/backend
npm install --legacy-peer-deps
npm run start:dev
```

**Pros:** Simpler dependency management
**Cons:** Have to install backend separately, duplicate dependencies

---

## Performance Notes

### Expected Installation Times

- **First install:** ~2-5 minutes (downloading packages)
- **Subsequent installs:** ~30-60 seconds (using cache)
- **CI/CD installs:** ~1-2 minutes (with caching)

### Disk Space

With hoisting:
- Root `node_modules/`: ~800MB
- Backend `node_modules/`: ~50MB (mostly symlinks)
- Frontend `node_modules/`: ~200MB
- **Total:** ~1.05GB

Without hoisting (separate installs):
- Would be ~1.5GB (more duplication)

---

## What Changed

### Files Created/Modified

**Created:**
- `.npmrc` - NPM workspace configuration with hoisting patterns

**No changes to:**
- `package.json` (workspace config was already correct)
- `backend/package.json` (dependencies already correct)
- `frontend/package.json` (already working)

---

## Post-Installation Development Workflow

### Starting Development Servers

```bash
# Option 1: Start both frontend and backend
cd /Users/mohamedsaeed/OCC
npm run dev

# Option 2: Start individually
npm run dev:backend  # Terminal 1
npm run dev:frontend # Terminal 2
```

### Adding New Dependencies

**For backend:**
```bash
cd /Users/mohamedsaeed/OCC

# Add to backend workspace
npm install <package> --workspace=backend

# If it's a @nestjs package, it will be auto-hoisted to root
```

**For frontend:**
```bash
npm install <package> --workspace=frontend
```

### Rebuilding After Changes

```bash
# Backend
cd backend
rm -rf dist
npm run build

# Frontend
cd frontend
rm -rf .next
npm run build
```

---

## Summary

✅ **Issue:** Backend runtime module resolution failures
✅ **Root Cause:** Incorrect npm workspace hoisting configuration
✅ **Solution:** Created `.npmrc` with proper hoisting patterns
✅ **Action Required:** Run `npm install` on local machine after pulling changes

**After following these steps, your backend should:**
- ✅ Start without "Cannot find module" errors
- ✅ Run on port 4000 (configurable)
- ✅ Serve Swagger docs at `/api/docs`
- ✅ Work seamlessly with the frontend on port 3002

**Total Time:** ~5-10 minutes including installation

---

## Need Help?

If you encounter issues not covered here:

1. **Check .npmrc:** Ensure it was pulled correctly
2. **Check Node version:** Should be 20+ (`node --version`)
3. **Check npm version:** Should be 10+ (`npm --version`)
4. **Clean install:** Try the clean install steps again
5. **Check logs:** Look for specific error messages in terminal

**Documentation:**
- `CLAUDE.md` - Complete codebase guide
- `BACKEND_FIXES.md` - Previous TypeScript fixes
- `COMPILATION_FIXES_GUIDE.md` - Frontend/backend compilation fixes
- `WORKSPACE_FIX_GUIDE.md` - This file

---

**Status:** Ready to test on local machine
**Expected Result:** Both frontend and backend running without errors
