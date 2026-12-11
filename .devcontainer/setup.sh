#!/usr/bin/env bash
# Recreates the AWS profile for the pipeline role. Runs on every start.
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text 2>/dev/null)

if [ -z "$ACCOUNT_ID" ]; then
  echo "AWS credentials not available (check Codespaces secrets); skipping profile setup."
  exit 0
fi

mkdir -p ~/.aws
cat > ~/.aws/config <<EOF
[profile pipeline]
role_arn = arn:aws:iam::${ACCOUNT_ID}:role/capetown-airbnb-pipeline
credential_source = Environment
region = af-south-1
EOF
echo "AWS profile 'pipeline' configured for account ${ACCOUNT_ID}."