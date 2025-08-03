#!/bin/bash

# Deploy AWS infrastructure using CDK
# This script handles only the AWS infrastructure deployment

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🏗️  Deploying AWS infrastructure..."

# Check if CDK is available
if ! command -v cdk &> /dev/null; then
    echo -e "${RED}❌ CDK not found. Installing globally...${NC}"
    npm install -g aws-cdk
    echo -e "${GREEN}✅ CDK installed${NC}"
fi

# Check AWS credentials
if ! aws sts get-caller-identity &> /dev/null; then
    echo -e "${RED}❌ AWS credentials not configured. Please run 'aws configure' first.${NC}"
    exit 1
fi

# Get AWS account and region
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGION=$(aws configure get region || echo "us-east-1")

echo -e "${GREEN}✅ AWS Account: ${ACCOUNT_ID}${NC}"
echo -e "${GREEN}✅ AWS Region: ${REGION}${NC}"

# Bootstrap CDK if needed
echo "🔧 Checking CDK bootstrap..."
if ! aws cloudformation describe-stacks --stack-name CDKToolkit --region $REGION &> /dev/null; then
    echo -e "${YELLOW}⚠️  CDK not bootstrapped. Bootstrapping...${NC}"
    cdk bootstrap aws://$ACCOUNT_ID/$REGION
    echo -e "${GREEN}✅ CDK bootstrapped${NC}"
else
    echo -e "${GREEN}✅ CDK already bootstrapped${NC}"
fi

# Install CDK dependencies
echo "📦 Installing CDK dependencies..."
cd infrastructure/cdk
npm install
echo -e "${GREEN}✅ CDK dependencies installed${NC}"

# Deploy infrastructure
echo "🚀 Deploying infrastructure..."
if cdk deploy --require-approval never; then
    echo -e "${GREEN}✅ Infrastructure deployed successfully${NC}"
else
    echo -e "${RED}❌ Infrastructure deployment failed${NC}"
    exit 1
fi

# Get and display stack outputs
echo "📋 Retrieving stack outputs..."
STACK_OUTPUTS=$(aws cloudformation describe-stacks --stack-name DbtGlueStack --region $REGION --query 'Stacks[0].Outputs')
BUCKET_NAME=$(echo $STACK_OUTPUTS | jq -r '.[] | select(.OutputKey=="DataBucketName") | .OutputValue')
ROLE_ARN=$(echo $STACK_OUTPUTS | jq -r '.[] | select(.OutputKey=="GlueRoleArn") | .OutputValue')
DATABASE_NAME=$(echo $STACK_OUTPUTS | jq -r '.[] | select(.OutputKey=="GlueDatabaseName") | .OutputValue')

echo ""
echo -e "${GREEN}🎉 Infrastructure deployment complete!${NC}"
echo ""
echo "Created resources:"
echo "  S3 Bucket: ${BUCKET_NAME}"
echo "  Glue Role: ${ROLE_ARN}"
echo "  Glue Database: ${DATABASE_NAME}"
echo ""

# Update or create .env file
cd ../..
echo "🔧 Updating environment variables..."
echo "# dbt-glue environment variables" > .env
echo "export GLUE_ROLE_ARN=\"$ROLE_ARN\"" >> .env
echo "export DBT_S3_LOCATION=\"s3://$BUCKET_NAME/\"" >> .env
echo "export AWS_DEFAULT_REGION=\"$REGION\"" >> .env
echo "export GLUE_SESSION_ID=\"dbt-session-$(date +%s)\"" >> .env

echo -e "${GREEN}✅ Environment variables updated in .env${NC}"
echo ""
echo -e "${YELLOW}💡 Next steps:${NC}"
echo "1. Run 'source scripts/activate.sh' to activate your environment"
echo "2. Run 'scripts/test.sh' to validate the setup"