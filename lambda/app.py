import json
import logging
import os

import orjson
from pyiceberg.catalog import load_catalog

# Configure logging for better debugging in CloudWatch
logger = logging.getLogger()
logger.setLevel(logging.INFO)

CATALOG_NAME = os.environ.get("CATALOG_NAME", "default")
REST_URI = os.environ.get("REST_URI", "https://s3tables.eu-central-1.amazonaws.com/iceberg")
SIGNING_REGION = os.environ.get("SIGNING_REGION", "eu-central-1")
ACCOUNT_ID = os.environ.get("ACCOUNT_ID", "423623861675")
TABLE_BUCKET = os.environ.get("TABLE_BUCKET", "tablebucket-ghi-test-glue")
TABLE_NAME = os.environ.get("TABLE_NAME", "wiski_10_minute_mean_incremental")


def lambda_handler(event, context):
    logger.info(f"Received event: {event}")

    # Load catalog and table
    catalog_config = {
        "type": "rest",
        "warehouse": f"arn:aws:s3tables:{SIGNING_REGION}:{ACCOUNT_ID}:bucket/{TABLE_BUCKET}",
        "uri": REST_URI,
        "rest.sigv4-enabled": "true",
        "rest.signing-name": "s3tables",
        "rest.signing-region": SIGNING_REGION,
        "rest.catalog-name": CATALOG_NAME,
    }
    rest_catalog = load_catalog(CATALOG_NAME, **catalog_config)
    table = rest_catalog.load_table(f"default.{TABLE_NAME}")

    # Execute scan with filters and selected fields
    scan = table.scan()
    records = scan.to_arrow().to_pylist()

    response_body = {"records": records}
    json_response = orjson.dumps(response_body, option=orjson.OPT_NAIVE_UTC)

    return {
        "statusCode": 200,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*"
        },
        "body": json_response.decode('utf-8')
    }


# This block allows for local execution and testing of the handler.
if __name__ == "__main__":
    test_event = {}
    test_context = {}
    result = lambda_handler(test_event, test_context)
    print(json.dumps(result, indent=2))
