# dbt-on-aws

A modern, incremental data pipeline using AWS Glue and dbt Core that starts simple and evolves into a production-ready system.

## Architecture

- **Data Transformation:** dbt Core with dbt-glue adapter
- **Compute:** AWS Glue Interactive Sessions (serverless Spark)
- **Storage:** Amazon S3 (data lake)
- **Metadata:** AWS Glue Data Catalog
- **Infrastructure:** AWS CDK (TypeScript)

## Phase 1: Basic Setup ✅

This phase establishes the basic dbt-glue connection and verifies it works.

### Prerequisites

- AWS account with administrative access
- AWS CLI configured (`aws configure`)
- Node.js 18+ (for CDK)
- Python 3.9+ (for dbt)

### Quick Start

**First-time setup:**
```bash
# Clone and setup (run once)
git clone <this-repo>
cd dbt-on-aws

# Run the automated setup (only needed once)
./scripts/setup.sh
```

**Daily development workflow:**
```bash
# Quick activation for development (run this each time)
source scripts/activate.sh

# Or manually:
source venv/bin/activate
source .env

# Then work with dbt
cd dbt
dbt debug
dbt run
```

### What Gets Created

- **S3 Bucket:** `dbt-glue-data-{account-id}-{region}` for storing data
- **IAM Role:** `GlueInteractiveSessionRole` with necessary permissions
- **Glue Database:** `dbt_demo` in the AWS Glue Data Catalog
- **dbt Model:** `hello_world` that creates a simple table

### Development Workflows

### One-time Setup (Complete)
Run this once when you first clone the repository:
```bash
./scripts/setup.sh
```
This orchestrates the complete setup by running all components.

### One-time Setup (Modular)
If you prefer to run setup steps individually:
```bash
# 1. Set up Python environment
./scripts/setup-python.sh

# 2. Deploy AWS infrastructure  
./scripts/deploy.sh

# 3. Test everything works
source scripts/activate.sh
./scripts/test.sh
```

### Daily Development
For continuous development work:
```bash
# Quick activation
source scripts/activate.sh
cd dbt
dbt run

# When done
deactivate
```

### Available Scripts
- **`setup.sh`** - Complete one-time setup (calls all other scripts)
- **`setup-python.sh`** - Only set up Python virtual environment and dbt
- **`deploy.sh`** - Only deploy AWS infrastructure via CDK
- **`activate.sh`** - Quick environment activation for daily development
- **`test.sh`** - Test dbt connection and run validation

### Common dbt Commands
Once your environment is activated:
```bash
cd dbt

# Test connection
dbt debug

# Run all models
dbt run

# Run specific model
dbt run --select hello_world

# Run tests
dbt test

# Generate documentation
dbt docs generate && dbt docs serve
```

### Infrastructure Management
```bash
cd infrastructure/cdk

# Deploy changes
cdk deploy

# See what would change
cdk diff

# Destroy everything (careful!)
cdk destroy
```

## Validation

After running the setup script, you should see:
- ✅ Infrastructure deployed successfully
- ✅ dbt connection test passes
- ✅ hello_world model runs without errors
- ✅ Table appears in S3 bucket and Glue catalog

### Manual Setup (Alternative)

If you prefer to run steps manually:

```bash
# 1. Deploy infrastructure
cd infrastructure/cdk
npm install
cdk bootstrap  # if not already bootstrapped
cdk deploy

# 2. Create virtual environment and install dbt
cd ../..
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# 3. Set environment variables (get from CDK outputs)
export GLUE_ROLE_ARN="arn:aws:iam::YOUR_ACCOUNT:role/GlueInteractiveSessionRole"
export DBT_S3_LOCATION="s3://dbt-glue-data-YOUR_ACCOUNT-YOUR_REGION/"
export AWS_DEFAULT_REGION="your-region"

# 4. Test dbt
cd dbt
dbt debug
dbt run
```

### Troubleshooting

**dbt debug fails:**
- Check AWS credentials: `aws sts get-caller-identity`
- Verify environment variables are set
- Ensure IAM role has correct permissions

**CDK deploy fails:**
- Run `cdk bootstrap` first
- Check AWS CLI configuration
- Verify you have admin permissions

**dbt run fails:**
- Check Glue service quotas in your region
- Verify S3 bucket permissions
- Check CloudWatch logs for Glue session details

### Project Structure

```
dbt-on-aws/
├── infrastructure/
│   └── cdk/                    # AWS CDK infrastructure code
│       ├── lib/
│       │   └── cdk-stack.ts   # Main infrastructure stack
│       ├── bin/
│       │   └── cdk.ts         # CDK app entry point
│       └── package.json
├── dbt/
│   ├── models/
│   │   └── hello_world.sql    # Simple test model
│   ├── profiles.yml           # dbt connection configuration
│   └── dbt_project.yml        # dbt project configuration
├── scripts/
│   ├── setup.sh              # Complete one-time setup (orchestrator)
│   ├── setup-python.sh       # Python environment setup only
│   ├── deploy.sh             # AWS infrastructure deployment only
│   ├── activate.sh           # Quick development environment activation
│   └── test.sh               # Connection and functionality testing
├── venv/                      # Python virtual environment (created by setup)
├── .env                       # Environment variables (created by setup)
├── requirements.txt           # Python dependencies
├── PROJECT_PLAN.md           # Detailed implementation plan
└── README.md                 # This file
```

## What's Next?

This is Phase 1 of a 4-phase implementation. Once you have Phase 1 working:

- **Phase 2:** Real data pipeline with NYC Taxi dataset
- **Phase 3:** Enhanced features with Lake Formation and Athena
- **Phase 4:** Production-ready with CI/CD and monitoring

See [PROJECT_PLAN.md](PROJECT_PLAN.md) for the complete roadmap.

## Cost Considerations

Phase 1 costs are minimal:
- S3 storage: ~$0.023/GB/month
- Glue Interactive Sessions: ~$0.44/hour (only when running)
- Expected monthly cost: <$10 for testing

The setup script includes automatic cleanup options to avoid ongoing charges.

## Support

If you encounter issues:
1. Check the troubleshooting section above
2. Review AWS CloudWatch logs for Glue sessions
3. Verify all prerequisites are met
4. Check AWS service limits in your region