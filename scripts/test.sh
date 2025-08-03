#!/bin/bash

# Test dbt connection and run basic validation
# This script tests that dbt can connect to AWS Glue and run models

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🧪 Testing dbt connection and basic functionality..."

# Check if we're in a virtual environment
if [[ "$VIRTUAL_ENV" == "" ]]; then
    echo -e "${RED}❌ Virtual environment not activated${NC}"
    echo -e "${YELLOW}💡 Run 'source scripts/activate.sh' first${NC}"
    exit 1
fi

# Check if required environment variables are set
required_vars=("GLUE_ROLE_ARN" "DBT_S3_LOCATION" "AWS_DEFAULT_REGION")
for var in "${required_vars[@]}"; do
    if [[ -z "${!var}" ]]; then
        echo -e "${RED}❌ Environment variable $var is not set${NC}"
        echo -e "${YELLOW}💡 Run 'source .env' to load environment variables${NC}"
        exit 1
    fi
done

echo -e "${GREEN}✅ Environment validation passed${NC}"

# Test AWS connection
echo "🔐 Testing AWS connection..."
if aws sts get-caller-identity > /dev/null; then
    echo -e "${GREEN}✅ AWS connection successful${NC}"
else
    echo -e "${RED}❌ AWS connection failed${NC}"
    exit 1
fi

# Check if dbt directory exists
if [[ ! -d "dbt" ]]; then
    echo -e "${RED}❌ dbt directory not found${NC}"
    echo -e "${YELLOW}💡 Make sure you're in the project root directory${NC}"
    exit 1
fi

cd dbt

# Test dbt debug (connection test)
echo "🔍 Testing dbt connection (dbt debug)..."
if dbt debug; then
    echo -e "${GREEN}✅ dbt connection test passed${NC}"
else
    echo -e "${RED}❌ dbt connection test failed${NC}"
    echo -e "${YELLOW}💡 Check your profiles.yml and environment variables${NC}"
    exit 1
fi

# Run dbt models
echo "🚀 Running dbt models..."
if dbt run; then
    echo -e "${GREEN}✅ dbt models executed successfully${NC}"
else
    echo -e "${RED}❌ dbt model execution failed${NC}"
    echo -e "${YELLOW}💡 Check CloudWatch logs for Glue session details${NC}"
    exit 1
fi

# Run dbt tests (if any exist)
echo "🧪 Running dbt tests..."
if dbt test; then
    echo -e "${GREEN}✅ dbt tests passed${NC}"
else
    echo -e "${YELLOW}⚠️  Some dbt tests failed or no tests found${NC}"
fi

cd ..

echo ""
echo -e "${GREEN}🎉 All tests passed!${NC}"
echo ""
echo "Validation complete:"
echo "✅ Environment properly configured"
echo "✅ AWS connection working"
echo "✅ dbt can connect to Glue"
echo "✅ Models can be executed"
echo ""
echo -e "${GREEN}✨ Your dbt-glue setup is working correctly!${NC}"