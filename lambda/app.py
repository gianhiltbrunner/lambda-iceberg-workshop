import json
import logging
import os

import orjson
from pyiceberg.catalog import load_catalog


def lambda_handler(event, context):

    return {
        "statusCode": 200,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*"
        },
        "body": {"message": "Hello from Lambda!"}
    }


# This block allows for local execution and testing of the handler.
if __name__ == "__main__":
    test_event = {}
    test_context = {}
    result = lambda_handler(test_event, test_context)
    print(json.dumps(result, indent=2))
