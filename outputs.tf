output "raw_data_bucket" {
  value = aws_s3_bucket.raw_data.bucket
}

output "processed_data_bucket" {
  value = aws_s3_bucket.processed_data.bucket
}

output "db_endpoint" {
  value = aws_db_instance.finance_db.endpoint
}