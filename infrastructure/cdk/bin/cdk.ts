#!/opt/homebrew/opt/node/bin/node
import * as cdk from 'aws-cdk-lib';
import { DbtGlueStack } from '../lib/cdk-stack';

const app = new cdk.App();
new DbtGlueStack(app, 'DbtGlueStack', {
  /* Uncomment the next line to specialize this stack for the AWS Account
   * and Region that are implied by the current CLI configuration. */
  env: { account: process.env.CDK_DEFAULT_ACCOUNT, region: process.env.CDK_DEFAULT_REGION },

  /* For more information, see https://docs.aws.amazon.com/cdk/latest/guide/environments.html */
});