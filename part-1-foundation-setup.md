# Building a Data Pipeline with dbt and AWS Glue (Without Losing Your Sanity)

*Or: How I learned to stop worrying and love serverless data transformations*

---

## Why This Exists

So you want to build a modern data pipeline? Great! You've probably heard about dbt (it's fantastic) and AWS Glue (it's... complicated), and someone told you they work together beautifully. That someone wasn't lying, but they probably didn't mention the part where you'll spend three hours debugging why your database is called a schema, or why your perfectly good table refuses to materialize.

This is the story of building a working dbt-on-AWS setup from scratch, including all the parts where things went sideways. Because let's be honest - data engineering tutorials that work on the first try are about as common as unicorns.

## What We're Actually Building

Here's what we ended up with after all the trial and error:
- A dbt project that talks to AWS Glue (eventually)
- S3 storage that doesn't cost a fortune
- Scripts that work on Monday morning when you've forgotten how to run everything
- Infrastructure that deploys without requiring a PhD in CloudFormation

The goal isn't to build something fancy - it's to build something that works and doesn't break when you look at it wrong.

## AWS Glue: The Good, The Bad, and The Expensive

AWS Glue is Amazon's answer to "what if ETL, but serverless?" It's actually pretty clever - you get Apache Spark without having to manage clusters, and the metadata catalog is genuinely useful. Plus, Glue Interactive Sessions mean you can start a Spark session in about 30 seconds instead of 10 minutes.

The catch? Well, there are several:

1. **The documentation assumes you know things.** Like what a "Data Catalog" actually does beyond storing metadata. (Spoiler: it's basically a fancy database schema registry that integrates with everything.)

2. **Error messages are... creative.** My personal favorite was when Glue told me my S3 bucket "doesn't exist" when what it really meant was "your IAM role can't access it, genius."

3. **It's not cheap if you leave sessions running.** Those G.1X workers cost about $0.44/hour each, and they'll happily sit there doing nothing while your AWS bill grows.

But here's the thing - when it works, it really works. You write SQL, dbt compiles it, Glue runs it on however much Spark you need, and everything gets stored in a sensible place. It's almost magical, once you get past the setup.

## dbt: The Part That Actually Makes Sense

If you haven't used dbt before, you're in for a treat. It's what ETL tools should have been all along - just write SQL, and dbt handles the dependency management, testing, and documentation. 

The `{{ ref() }}` function alone is worth the price of admission (which is free, by the way). Instead of hardcoding table names and hoping your transformations run in the right order, you just reference other models and dbt figures out the rest.

```sql
-- This just works, and dbt makes sure customer_orders runs first
SELECT customer_id, sum(total) as lifetime_value
FROM {{ ref('customer_orders') }}
GROUP BY customer_id
```

The best part? When something breaks, dbt tells you exactly what went wrong and usually why. Compare that to debugging a 500-line shell script that fails silently.

## The Setup Journey (Or: How Many Ways Can This Go Wrong?)

### Round 1: The Database That Wasn't

Started with what seemed like a reasonable dbt profile:

```yaml
dbt_glue_demo:
  outputs:
    dev:
      type: glue
      database: dbt_demo  # This seems logical, right?
      # ... other config
```

Ran `dbt debug` and got an error message that was about as helpful as a chocolate teapot. After some quality time with the dbt-glue documentation (and a few choice words), discovered that Glue treats "database" and "schema" as the same thing, but dbt-glue wants you to use `schema`.

```yaml
# The fix that actually works
schema: dbt_demo  # Not database, schema. Because reasons.
```

This took longer to figure out than I care to admit.

### Round 2: The Table That Refused to Table

Next challenge: our simple test model wouldn't create a table. It would run successfully, show up in the Glue catalog, but then disappear if you tried to run it again. The error logs were... unhelpful.

Turns out, when you materialize as a table in dbt-glue, it creates actual Parquet files in S3. If you don't clean up the S3 directory between runs, Glue gets confused and throws a tantrum. Since our test model was literally `SELECT 1 as test_column`, we didn't need the performance benefits of a physical table anyway.

Solution: materialize as a view instead.

```sql
-- hello_world.sql
{{ config(materialized='view') }}
SELECT 1 as test_column
```

Views in Glue just store the query definition, not the data. No S3 cleanup needed, and honestly, for a lot of use cases, views are better anyway.

### Round 3: The Great Account Migration

Just when everything was working, we needed to switch AWS accounts. Because of course we did.

This should have been simple - change the AWS profile, redeploy, done. But AWS has strong opinions about resource naming, and our CDK stack decided that `dbt-glue-data-bucket` wasn't specific enough. Fair point, since S3 bucket names are globally unique and about as permanent as tattoos.

The fix was making bucket names more specific:
```typescript
bucketName: `dbt-glue-data-${accountId}-${region}`
```

Now we can deploy to any account without naming conflicts. Revolutionary stuff.

## The Scripts That Save Your Sanity

One thing I learned: if you can't run your entire setup with a single command, you will forget how to run it. Guaranteed. So we built a collection of scripts that actually work:

**setup.sh** - The "make everything work" button. Runs the whole setup from scratch and tests that it actually works.

**activate.sh** - The "I just opened a new terminal" script. Activates the Python environment, loads all the environment variables, and reminds you what commands exist.

**test.sh** - The "is this still working?" script. Runs `dbt debug`, tries to execute the model, and checks that you can query the results.

The key insight: make the scripts handle their own dependencies. `setup.sh` calls `setup-python.sh` which handles the Python environment. `deploy.sh` handles the AWS infrastructure. Each script does one thing well and tells you what went wrong if it fails.

## What Actually Works Now

After all the debugging and refactoring, here's what we have:

1. **A dbt project that connects to Glue** - `dbt debug` passes consistently
2. **Infrastructure as code** - CDK defines everything, no clicking around the AWS console
3. **Proper environment management** - Python venv keeps dependencies clean
4. **Scripts that work on Monday morning** - Including the person who wrote them
5. **A test model that actually runs** - `SELECT 1` never looked so good

The total cost for development? About $10/month if you're reasonable about shutting down Glue sessions. The total time to get it working? Let's just say I've learned a lot about AWS IAM permissions.

## The Real Lessons

**Configuration is half the battle.** Getting dbt to talk to Glue properly took longer than writing the actual transformations. The error messages aren't great, and the documentation assumes you already know how everything fits together.

**Start simple.** Our first model is literally `SELECT 1`. That's not embarrassing - that's smart. Once you know the plumbing works, you can build more complex transformations with confidence.

**Script everything.** Future you will thank past you for making setup reproducible. And current you will thank past you when something breaks and you need to rebuild quickly.

**AWS costs add up.** Those Glue sessions aren't expensive per hour, but they're expensive per "forgot to shut it down." Build timeouts into everything.

## What's Next

Phase 1 was about proving that dbt and Glue can work together without anyone getting hurt. Phase 2 is about building something actually useful - processing real data, implementing proper data quality tests, and maybe even some monitoring.

We'll tackle the NYC Taxi dataset (because it's large, messy, and available), implement the bronze-silver-gold pattern (because it sounds professional), and figure out how to make everything run automatically (because manual data pipelines are just expensive cron jobs).

The foundation is solid now. Everything deploys cleanly, the tests pass, and most importantly, we can reproduce the entire setup from scratch. That's more than half the battle in data engineering.

Time to build something that actually processes data instead of just saying hello to the world.

---

*Next up: "Processing Real Data (And Why Everything is Harder Than It Looks)" - where we discover that NYC taxi data has opinions about data types, and Parquet files are pickier than we expected.*