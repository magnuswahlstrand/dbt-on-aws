#!/bin/bash

# dbt-on-aws Phase 1 Complete Setup Script
# This script orchestrates the full setup by calling modular components

set -e

echo "🚀 Starting dbt-on-aws Phase 1 Complete Setup..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check prerequisites
echo "📋 Checking prerequisites..."

# Check if AWS CLI is installed and configured
if ! command -v aws &> /dev/null; then
    echo -e "${RED}❌ AWS CLI is not installed. Please install and configure it first.${NC}"
    exit 1
fi

if ! aws sts get-caller-identity &> /dev/null; then
    echo -e "${RED}❌ AWS credentials not configured. Please run 'aws configure' first.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ AWS CLI is configured${NC}"

# Check if Node.js is installed (for CDK)
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Node.js is not installed. Please install Node.js 18+ first.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Node.js $(node --version) is installed${NC}"

# Check if Python is installed (for dbt)
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}❌ Python 3 is not installed. Please install Python 3.9+ first.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Python $(python3 --version) is installed${NC}"

echo ""
echo "🏗️  Step 1: Setting up Python environment..."
./scripts/setup-python.sh

echo ""
echo "🏗️  Step 2: Deploying AWS infrastructure..."
./scripts/deploy.sh

echo ""
echo "🏗️  Step 3: Testing the complete setup..."
source scripts/activate.sh
./scripts/test.sh

echo ""
echo -e "${GREEN}🎉 Phase 1 Complete Setup Finished!${NC}"
echo ""
echo -e "${GREEN}✨ Everything is working correctly!${NC}"
echo ""
echo "Your dbt-on-aws environment is ready. For daily development:"
echo "1. Run: source scripts/activate.sh"
echo "2. Go to dbt directory: cd dbt"
echo "3. Use dbt: dbt run, dbt test, etc."
echo ""
echo -e "${GREEN}Ready for Phase 2!${NC}"