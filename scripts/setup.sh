#!/bin/bash

# =================================================================
# OCC-CMS Platform - Initial Setup Script
# =================================================================

set -e  # Exit on error

echo "╔═══════════════════════════════════════════════════════╗"
echo "║                                                       ║"
echo "║   OCC-CMS Platform Setup                              ║"
echo "║   Operations Control Center & Crew Management        ║"
echo "║                                                       ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo ""

# Check prerequisites
echo "→ Checking prerequisites..."

command -v node >/dev/null 2>&1 || { echo "❌ Node.js is required but not installed. Aborting." >&2; exit 1; }
command -v npm >/dev/null 2>&1 || { echo "❌ npm is required but not installed. Aborting." >&2; exit 1; }
command -v psql >/dev/null 2>&1 || { echo "❌ PostgreSQL is required but not installed. Aborting." >&2; exit 1; }

echo "✓ Node.js: $(node --version)"
echo "✓ npm: $(npm --version)"
echo "✓ PostgreSQL: $(psql --version | head -n 1)"
echo ""

# Create .env file if not exists
if [ ! -f .env ]; then
    echo "→ Creating .env file from template..."
    cp .env.example .env
    echo "✓ .env file created"
    echo "⚠️  IMPORTANT: Update .env with your actual configuration!"
    echo ""
else
    echo "✓ .env file already exists"
    echo ""
fi

# Install dependencies
echo "→ Installing dependencies..."

echo "  [1/3] Backend..."
cd backend && npm install --silent && cd ..

echo "  [2/3] Frontend..."
cd frontend && npm install --silent && cd ..

echo "  [3/3] Mobile..."
cd mobile && npm install --silent && cd ..

echo "✓ Dependencies installed"
echo ""

# Database setup
echo "→ Setting up database..."

# Check if database exists
if psql -lqt | cut -d \| -f 1 | grep -qw occ_cms; then
    echo "  Database 'occ_cms' already exists"
    read -p "  Do you want to reset it? (y/N): " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "  Dropping and recreating database..."
        dropdb occ_cms || true
        createdb occ_cms
        echo "  ✓ Database reset"
    fi
else
    echo "  Creating database 'occ_cms'..."
    createdb occ_cms
    echo "  ✓ Database created"
fi

# Run schema
echo "  Loading schema..."
psql occ_cms < database/schema.sql > /dev/null

# Seed data
read -p "  Do you want to seed sample data? (Y/n): " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Nn]$ ]]; then
    echo "  Seeding base data..."
    psql occ_cms < database/seeds/01_seed_base_data.sql > /dev/null

    echo "  Seeding crew data..."
    psql occ_cms < database/seeds/02_seed_crew.sql > /dev/null

    echo "  Seeding flights and rules..."
    psql occ_cms < database/seeds/03_seed_flights_and_rules.sql > /dev/null

    echo "  ✓ Database seeded"
fi

echo "✓ Database setup complete"
echo ""

# Generate Prisma client
echo "→ Generating Prisma client..."
cd backend && npx prisma generate > /dev/null && cd ..
echo "✓ Prisma client generated"
echo ""

# Build check (optional)
read -p "→ Do you want to run a test build? (y/N): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "  Building backend..."
    cd backend && npm run build > /dev/null && cd ..
    echo "  ✓ Backend builds successfully"

    echo "  Building frontend..."
    cd frontend && npm run build > /dev/null && cd ..
    echo "  ✓ Frontend builds successfully"

    echo "  Building mobile..."
    cd mobile && npm run build > /dev/null && cd ..
    echo "  ✓ Mobile builds successfully"

    echo "✓ All builds successful"
    echo ""
fi

# Summary
echo "╔═══════════════════════════════════════════════════════╗"
echo "║                                                       ║"
echo "║   ✓ Setup Complete!                                   ║"
echo "║                                                       ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo ""
echo "Next steps:"
echo ""
echo "1. Update .env file with your configuration"
echo ""
echo "2. Start development servers:"
echo "   npm run dev"
echo ""
echo "   Or start individual services:"
echo "   cd backend && npm run start:dev"
echo "   cd frontend && npm run dev"
echo "   cd mobile && npm run dev"
echo ""
echo "3. Access the application:"
echo "   • Backend API:  http://localhost:3001"
echo "   • API Docs:     http://localhost:3001/api/docs"
echo "   • OCC Frontend: http://localhost:3000"
echo "   • Mobile PWA:   http://localhost:3002"
echo ""
echo "4. Test Accounts:"
echo "   • Email: test.controller@airline.com"
echo "   • Password: Test123!"
echo "   (See docs/QA_CHECKLIST.md for full list)"
echo ""
echo "For deployment instructions, see README.md"
echo ""
