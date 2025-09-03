```bash
cd lambda
docker run --rm -v "$PWD":/var/task --entrypoint /bin/bash public.ecr.aws/lambda/python:3.11-arm64 \
  -c "pip install -r requirements.txt -t build/"
cp app.py build/
```