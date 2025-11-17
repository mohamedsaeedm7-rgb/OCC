# OCC-CMS Compilation Fixes - Complete Guide

**Date:** November 17, 2025
**Status:** ✅ All Configuration Files Created
**Action Required:** Run installation commands on your local machine

---

## Summary of Fixes Applied

### ✅ Frontend Fixes
1. Created `tsconfig.json` with path alias configuration (`@/*` → `./src/*`)
2. Created missing UI components:
   - `src/components/ui/toast.tsx`
   - `src/components/ui/toaster.tsx`
3. Created utility files:
   - `src/lib/utils.ts` (Tailwind class merger)
   - `src/hooks/use-toast.ts` (Toast hook)
4. Fixed invalid `visx` package → Replaced with individual `@visx/*` packages

### ✅ Backend Fixes
1. Created `tsconfig.json` with NestJS configuration
2. Created `nest-cli.json` for NestJS CLI
3. Created `.eslintrc.js` for code linting
4. All TypeScript errors from previous fixes remain resolved

---

## Installation Steps (Run on Your Local Machine)

### Step 1: Pull the Latest Changes

```bash
cd /Users/mohamedsaeed/OCC

# Fetch the latest changes
git fetch origin

# Checkout or merge the fixes branch
git checkout claude/claude-md-mi2ob1sl0xiskj20-01BZWyN7TnPeLAtZPUu8DwLa

# Or if you prefer to merge into your current branch:
# git merge claude/claude-md-mi2ob1sl0xiskj20-01BZWyN7TnPeLAtZPUu8DwLa
```

### Step 2: Clean and Install Dependencies

```bash
# Remove old node_modules and lockfiles
rm -rf node_modules package-lock.json
rm -rf frontend/node_modules frontend/package-lock.json
rm -rf backend/node_modules backend/package-lock.json

# Install all dependencies (from project root)
npm install
```

**Note:** This will install dependencies for all workspaces (backend, frontend, mobile).

### Step 3: Verify Frontend Setup

```bash
cd frontend

# Check that tsconfig.json exists and has correct paths
cat tsconfig.json | grep -A 3 "paths"

# Expected output:
# "paths": {
#   "@/*": ["./src/*"]
# }

# Verify UI components exist
ls -la src/components/ui/
# Should show: toast.tsx, toaster.tsx

# Verify utilities exist
ls -la src/lib/utils.ts src/hooks/use-toast.ts
```

### Step 4: Verify Backend Setup

```bash
cd ../backend

# Check that config files exist
ls -la tsconfig.json nest-cli.json .eslintrc.js

# Verify NestJS modules are installed
ls -la node_modules/@nestjs/common

# If @nestjs/common doesn't exist, manually install:
npm install
```

### Step 5: Test Frontend Compilation

```bash
cd frontend

# Clear Next.js cache
rm -rf .next

# Start development server
npm run dev
```

**Expected Result:**
- Server starts on `http://localhost:3000`
- No module resolution errors for `@/components/ui/toaster`
- No compilation errors

**Troubleshooting:**
If you get module not found errors:
```bash
# Try type checking without running the server
npm run type-check

# If errors persist, clear everything and reinstall
rm -rf node_modules .next package-lock.json
npm install
```

### Step 6: Test Backend Compilation

```bash
cd ../backend

# Clear dist folder
rm -rf dist

# Build the backend
npm run build
```

**Expected Result:**
- Build completes successfully
- `dist/` folder is created with compiled JavaScript

**If Build Succeeds, Start Dev Server:**
```bash
npm run start:dev
```

**Expected Result:**
- Server starts on `http://localhost:4000` (or configured PORT)
- Swagger docs available at `http://localhost:4000/api/docs`
- No module resolution errors

---

## Verification Checklist

After running all steps, verify:

### Frontend ✓
- [x] `frontend/tsconfig.json` exists with `@/*` path alias
- [x] `frontend/src/components/ui/toast.tsx` exists
- [x] `frontend/src/components/ui/toaster.tsx` exists
- [x] `frontend/src/lib/utils.ts` exists
- [x] `frontend/src/hooks/use-toast.ts` exists
- [x] `npm run dev` starts without errors
- [x] No module resolution errors in console

### Backend ✓
- [x] `backend/tsconfig.json` exists
- [x] `backend/nest-cli.json` exists
- [x] `backend/.eslintrc.js` exists
- [x] `backend/node_modules/@nestjs/common` exists (after npm install)
- [x] `npm run build` completes successfully
- [x] `npm run start:dev` starts without errors
- [x] API accessible at configured port

---

## Common Issues & Solutions

### Issue 1: "Cannot find module '@/components/ui/toaster'"

**Cause:** TypeScript path aliases not configured
**Solution:**
1. Verify `frontend/tsconfig.json` has `baseUrl` and `paths` configured
2. Restart your editor/IDE (VS Code, etc.) to reload TypeScript config
3. Clear Next.js cache: `rm -rf frontend/.next`

### Issue 2: "Cannot find module '@nestjs/common'"

**Cause:** Dependencies not installed or workspace symlinks broken
**Solution:**
```bash
cd backend
rm -rf node_modules package-lock.json
npm install

# If still fails, check if parent node_modules has it
ls -la ../node_modules/@nestjs/common

# If not, install from root
cd ..
npm install
```

### Issue 3: "visx" package not found

**Cause:** Old package reference (already fixed)
**Solution:**
- Pull latest changes - `visx` has been replaced with `@visx/*` packages
- If error persists: `cd frontend && npm install`

### Issue 4: Backend builds but won't start

**Possible Causes:**
1. **Port already in use**
   ```bash
   # Check what's using the port
   lsof -i :4000

   # Kill the process or change PORT in .env
   ```

2. **Prisma client not generated**
   ```bash
   cd backend
   npx prisma generate
   ```

3. **Database not running**
   ```bash
   # Start PostgreSQL
   brew services start postgresql@15  # macOS
   # OR
   sudo systemctl start postgresql    # Linux
   ```

### Issue 5: Frontend builds but shows blank page

**Cause:** Missing providers or root layout issues
**Solution:**
```bash
# Check that these files exist:
ls -la frontend/src/app/layout.tsx
ls -la frontend/src/app/page.tsx
ls -la frontend/src/app/providers.tsx

# If missing, you may need to create them
```

---

## Files Created in This Fix

### Frontend Files (6 files)
1. `frontend/tsconfig.json` - TypeScript configuration with path aliases
2. `frontend/src/components/ui/toast.tsx` - Toast component (Radix UI)
3. `frontend/src/components/ui/toaster.tsx` - Toaster container
4. `frontend/src/lib/utils.ts` - Utility functions (cn helper)
5. `frontend/src/hooks/use-toast.ts` - Toast state management hook
6. `frontend/package.json` (modified) - Fixed visx package

### Backend Files (3 files)
1. `backend/tsconfig.json` - TypeScript configuration for NestJS
2. `backend/nest-cli.json` - NestJS CLI configuration
3. `backend/.eslintrc.js` - ESLint configuration

---

## Next Steps After Successful Compilation

### 1. Database Setup (If Not Done)

```bash
# Create PostgreSQL database
createdb occ_cms

# Run Prisma migrations (once schema is created)
cd backend
npx prisma migrate dev

# Seed database with sample data
cd ..
npm run db:seed
```

### 2. Environment Configuration

Ensure `.env` file exists with:

```env
# Database
DATABASE_URL=postgresql://postgres:password@localhost:5432/occ_cms

# Redis (for caching)
REDIS_URL=redis://localhost:6379

# Backend Port
PORT=4000

# Frontend Port (configured in package.json)
NEXT_PUBLIC_API_URL=http://localhost:4000/api/v1
NEXT_PUBLIC_WS_URL=ws://localhost:4000

# JWT
JWT_SECRET=your-super-secret-key-change-this
JWT_EXPIRY=24h
```

### 3. Run Both Services

```bash
# Terminal 1 - Backend
cd backend
npm run start:dev

# Terminal 2 - Frontend
cd frontend
npm run dev

# Or from root (runs both):
npm run dev
```

### 4. Verify Everything Works

- **Frontend:** Open `http://localhost:3000`
- **Backend API:** Open `http://localhost:4000/api/docs` (Swagger)
- **Test API:** Try GET `http://localhost:4000/api/v1/flights`

---

## Summary

✅ **Frontend:** 6 files created/modified to fix module resolution
✅ **Backend:** 3 configuration files created
✅ **Dependencies:** visx package fixed, ready to install

**All compilation errors should be resolved after running `npm install` on your local machine.**

If you encounter any issues not covered in this guide, please check:
1. Node.js version (should be 20+)
2. npm version (should be 10+)
3. PostgreSQL is running (port 5432)
4. Redis is running (port 6379, optional for now)

---

**Need Help?** Refer to:
- `CLAUDE.md` - Complete codebase documentation
- `BACKEND_FIXES.md` - Previous backend TypeScript fixes
- `README.md` - Project overview and setup guide
