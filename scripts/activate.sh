#!/bin/bash

# Activate dbt-on-aws development environment
# Run this script to quickly get into development mode

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🚀 Activating dbt-on-aws development environment..."

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    echo -e "${YELLOW}⚠️  Virtual environment not found. Please run ./scripts/setup.sh first${NC}"
    exit 1
fi

# Check if .env exists
if [ ! -f ".env" ]; then
    echo -e "${YELLOW}⚠️  .env file not found. Please run ./scripts/setup.sh first${NC}"
    exit 1
fi

# Activate virtual environment
source venv/bin/activate
echo -e "${GREEN}✅ Virtual environment activated${NC}"

# Load environment variables
source .env
echo -e "${GREEN}✅ Environment variables loaded${NC}"

echo ""
echo -e "${GREEN}🎉 Development environment ready!${NC}"
echo ""
echo "You can now run:"
echo "  cd dbt"
echo "  dbt debug"
echo "  dbt run"
echo ""
echo "To deactivate later, just run: deactivate"