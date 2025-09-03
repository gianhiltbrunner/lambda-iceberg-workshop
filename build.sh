#!/bin/bash

# Navigate to lambda directory
cd lambda || exit

# Run Docker container to install dependencies
docker run --rm -v "$PWD":/var/task --entrypoint /bin/bash public.ecr.aws/lambda/python:3.11-arm64 \
  -c "pip install -r requirements.txt -t build/"

# Copy application file to build directory
cp app.py build/

# Navigate out of lambda directory
cd ..