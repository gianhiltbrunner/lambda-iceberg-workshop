# Create an IAM role for the Lambda function
resource "aws_iam_role" "iceberg_rest_lambda_role" {
  name = "IcebergRestLambdaRole-${var.workshop_participant}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "iceberg_rest_lambda_basic_execution" {
  role       = aws_iam_role.iceberg_rest_lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "iceberg_rest_lambda_s3_tables_full_access" {
  role       = aws_iam_role.iceberg_rest_lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3TablesFullAccess"
}


# Create an S3 bucket to store the Lambda deployment package
resource "aws_s3_bucket" "lamda_bundle" {
  bucket = "iceberg-rest-lambda-bucket-workshop-${var.workshop_participant}"
}

# Create a ZIP file for the Lambda function code
data "archive_file" "iceberg_rest_lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/lambda/build"
  output_path = "iceberg_rest_lambda.zip"
}
# Upload the Lambda deployment package to the S3 bucket
resource "aws_s3_object" "iceberg_rest_lambda_zip" {
  bucket = aws_s3_bucket.lamda_bundle.bucket
  key    = "iceberg_rest_lambda.zip"
  source = data.archive_file.iceberg_rest_lambda_zip.output_path
  etag   = data.archive_file.iceberg_rest_lambda_zip.output_md5
}

resource "aws_lambda_function" "iceberg_rest_lambda" {
  function_name    = "IcebergRestLambda-${var.workshop_participant}"
  handler          = "app.lambda_handler"
  role             = aws_iam_role.iceberg_rest_lambda_role.arn
  runtime          = "python3.11"
  memory_size      = 2048
  timeout          = 60
  architectures = ["arm64"]
  s3_bucket        = aws_s3_bucket.lamda_bundle.bucket
  s3_key           = aws_s3_object.iceberg_rest_lambda_zip.key
  source_code_hash = data.archive_file.iceberg_rest_lambda_zip.output_base64sha256

  environment {
    variables = {
      CATALOG_NAME   = "default"
      REST_URI       = "https://s3tables.eu-central-1.amazonaws.com/iceberg"
      SIGNING_REGION = "eu-central-1"
      ACCOUNT_ID     = var.account_id
      TABLE_BUCKET   = aws_s3tables_table_bucket.iceberg_table_bucket.name
      TABLE_NAME     = "daily_sales"
    }
  }
}
