# dbt + AWS Glue: Production Setup Guide

Building a working dbt-on-Glue pipeline with proper infrastructure, testing, and cost controls.

## Problem Statement

Traditional ETL tools require cluster management. dbt + AWS Glue Interactive Sessions provides serverless SQL transformations, but the integration has configuration gotchas and cost traps.

## Architecture Overview

```
S3 Data Lake ← → Glue Data Catalog ← → Glue Interactive Sessions ← → dbt
     ↓                    ↓                        ↓                    ↓
Raw/Processed Data   Table Schemas        Spark Execution         SQL Models
```

**Components:**
- **S3**: Data storage (raw/processed) + query results
- **Glue Data Catalog**: Metadata store (schemas, partitions)  
- **Glue Interactive Sessions**: Serverless Spark runtime
- **dbt-glue**: SQL transformation layer with dependency management

**Cost Structure:**
- Glue Sessions: ~$0.44/hour per G.1X worker (minimum 1 minute billing)
- S3 Standard: ~$0.023/GB/month
- Development usage: <$10/month with proper session management

## Implementation

### Infrastructure (CDK)

```typescript
// infrastructure/cdk/lib/dbt-glue-stack.ts
const bucket = new s3.Bucket(this, 'DataBucket', {
  bucketName: `dbt-glue-data-${this.account}-${this.region}`,
  versioned: false,
  removalPolicy: cdk.RemovalPolicy.DESTROY,
  autoDeleteObjects: true,
});

const glueRole = new iam.Role(this, 'GlueRole', {
  assumedBy: new iam.ServicePrincipal('glue.amazonaws.com'),
  managedPolicies: [
    iam.ManagedPolicy.fromAwsManagedPolicyName('service-role/AWSGlueServiceRole'),
  ],
});

bucket.grantReadWrite(glueRole);

const database = new glue.CfnDatabase(this, 'Database', {
  catalogId: this.account,
  databaseInput: { name: 'dbt_demo' },
});
```

### dbt Configuration

**Critical: Use `schema`, not `database`**

```yaml
# dbt/profiles.yml
dbt_glue_demo:
  target: dev
  outputs:
    dev:
      type: glue
      role_arn: "{{ env_var('GLUE_ROLE_ARN') }}"
      schema: dbt_demo  # NOT database - Spark treats them as same entity
      location: "{{ env_var('DBT_S3_LOCATION') }}"
      region: "{{ env_var('AWS_DEFAULT_REGION') }}"
      workers: 2
      worker_type: G.1X
      glue_version: "4.0"
      session_provisioning_timeout_in_minutes: 10
      idle_timeout: 10
```

**Model Example:**
```sql
-- dbt/models/hello_world.sql
{{ config(materialized='view') }}
SELECT 1 as test_column
```

**Why views over tables for development:**
- Tables create Parquet files in S3, require cleanup between runs
- Views store query definition only, no S3 directory conflicts
- Sufficient for most development/testing scenarios

### Development Scripts

**Complete Setup:**
```bash
#!/bin/bash
# scripts/setup.sh
set -e

echo "Setting up dbt-glue environment..."
./scripts/setup-python.sh
./scripts/deploy.sh
./scripts/test.sh
echo "Setup complete"
```

**Environment Activation:**
```bash
#!/bin/bash  
# scripts/activate.sh
source venv/bin/activate
source .env
echo "Environment ready. Run: dbt debug"
```

**Testing Pipeline:**
```bash
#!/bin/bash
# scripts/test.sh
source venv/bin/activate
source .env

dbt debug
dbt run --select hello_world
aws athena start-query-execution \
  --query-string "SELECT * FROM dbt_demo.hello_world" \
  --result-configuration OutputLocation="$DBT_S3_LOCATION/results/"
```

## Common Issues & Solutions

### Configuration Errors

**Problem:** `database: dbt_demo` in profiles.yml causes runtime errors
**Solution:** Use `schema: dbt_demo` - Glue treats database/schema as same concept

**Problem:** Table materialization fails with S3 directory conflicts  
**Solution:** Use views for development, or implement proper S3 cleanup

### Session Management

**Problem:** Glue sessions timeout during development
**Solution:** Set appropriate idle timeout (10 minutes) and session provisioning timeout

**Problem:** Forgot sessions running, high AWS costs
**Solution:** Implement automatic session termination in scripts

### IAM Permissions

**Problem:** Cryptic S3 access errors
**Solution:** Ensure Glue role has explicit S3 bucket read/write permissions

```typescript
bucket.grantReadWrite(glueRole);
// More explicit than broad S3 policies
```

## Verification Steps

1. **Environment Check:**
```bash
dbt debug  # Should show all green checkmarks
```

2. **Model Execution:**
```bash
dbt run --select hello_world
# Output: "1 of 1 OK created view model dbt_demo.hello_world"
```

3. **Query Validation:**
```sql
-- Via Athena console
SELECT * FROM dbt_demo.hello_world;
-- Returns: test_column = 1
```

## Production Considerations

### Performance Tuning
- Start with G.1X workers (4 vCPU, 16GB RAM) for development
- Scale to G.2X (8 vCPU, 32GB RAM) for production workloads
- Implement table materialization with proper partitioning for large datasets

### Cost Optimization
- Use lifecycle policies on S3 for query results
- Implement automatic session termination
- Monitor Glue usage with CloudWatch metrics

### Security
- Use least-privilege IAM roles
- Enable S3 bucket encryption
- Implement VPC endpoints for private communication

## Next Phase: Real Data Processing

Phase 2 will implement:
- NYC Taxi dataset processing (bronze-silver-gold architecture)
- Incremental materialization strategies  
- Data quality testing with dbt tests
- Performance optimization with partitioning
- Monitoring and alerting setup

The foundation is proven: dbt connects to Glue, models execute successfully, and results are queryable via Athena. Ready for production data volumes.