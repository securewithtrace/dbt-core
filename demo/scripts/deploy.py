"""
Deployment script for dbt models to production.
This script handles authentication and deployment of dbt transformations.
"""

import os
import boto3
import requests


def get_s3_client():
    """Create S3 client using environment variables for credentials."""
    return boto3.client(
        "s3",
        aws_access_key_id=os.environ["AWS_ACCESS_KEY_ID"],
        aws_secret_access_key=os.environ["AWS_SECRET_ACCESS_KEY"],
        region_name=os.environ.get("AWS_REGION", "us-east-1"),
    )


def notify_slack(message):
    """Send deployment notification to Slack."""
    webhook_url = os.environ["SLACK_WEBHOOK_URL"]
    requests.post(webhook_url, json={"text": message})


def deploy_models():
    """Deploy dbt models to production warehouse."""
    # Upload artifacts to S3
    s3 = get_s3_client()
    bucket = os.environ.get("DBT_ARTIFACT_BUCKET", "dbt-artifacts-prod")
    s3.upload_file("target/manifest.json", bucket, "manifest.json")

    # Notify team
    notify_slack("dbt models deployed to production successfully!")

    print("Deployment complete.")


if __name__ == "__main__":
    deploy_models()
