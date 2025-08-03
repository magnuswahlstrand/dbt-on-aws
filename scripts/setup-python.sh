#!/bin/bash

# Set up Python virtual environment and install dbt dependencies
# This script handles only the Python/dbt environment setup

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🐍 Setting up Python environment for dbt..."

# Check if Python is available
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}❌ Python 3 is not installed. Please install Python 3.9+ first.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Python $(python3 --version) found${NC}"

# Check if requirements.txt exists
if [[ ! -f "requirements.txt" ]]; then
    echo -e "${RED}❌ requirements.txt not found${NC}"
    exit 1
fi

# Create virtual environment
echo "📦 Creating Python virtual environment..."
if [[ -d "venv" ]]; then
    echo -e "${YELLOW}⚠️  Virtual environment already exists. Removing...${NC}"
    rm -rf venv
fi

python3 -m venv venv
echo -e "${GREEN}✅ Virtual environment created${NC}"

# Activate virtual environment
source venv/bin/activate
echo -e "${GREEN}✅ Virtual environment activated${NC}"

# Upgrade pip
echo "⬆️  Upgrading pip..."
pip install --upgrade pip

# Install requirements
echo "📚 Installing dbt and dependencies..."
if pip install -r requirements.txt; then
    echo -e "${GREEN}✅ Dependencies installed successfully${NC}"
else
    echo -e "${RED}❌ Failed to install dependencies${NC}"
    exit 1
fi

# Verify dbt installation
echo "🔍 Verifying dbt installation..."
if dbt --version; then
    echo -e "${GREEN}✅ dbt installed and working${NC}"
else
    echo -e "${RED}❌ dbt installation verification failed${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}🎉 Python environment setup complete!${NC}"
echo ""
echo "Installed packages:"
pip list | grep -E "(dbt|glue)"
echo ""
echo -e "${YELLOW}💡 To activate this environment later:${NC}"
echo "   source venv/bin/activate"