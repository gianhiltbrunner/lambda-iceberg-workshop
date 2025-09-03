resource "aws_s3tables_table_bucket" "iceberg_table_bucket" {
  name = "iceberg-table-bucket-workshop-${var.workshop_participant}"
}

resource "aws_s3tables_namespace" "default_namespace" {
  namespace        = "default"
  table_bucket_arn = aws_s3tables_table_bucket.iceberg_table_bucket.arn
}