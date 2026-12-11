resource "aws_s3_bucket" "incoming" {
  bucket_prefix = "lab05-inbox-"
  force_destroy = true
}
resource "aws_s3_bucket_public_access_block" "incoming" {
  bucket                  = aws_s3_bucket.incoming.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}
resource "aws_iam_role" "lambda" {
  name_prefix = "lab05-"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}
resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${aws_iam_role.lambda.name}"
  retention_in_days = 3
}
resource "aws_iam_role_policy" "logs" {
  role = aws_iam_role.lambda.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
      Resource = "${aws_cloudwatch_log_group.lambda.arn}:*"
    }]
  })
}
data "archive_file" "lambda" {
  type        = "zip"
  source_file = "${path.module}/handler.py"
  output_path = "${path.module}/.terraform/handler.zip"
}
resource "aws_lambda_function" "lab" {
  function_name    = aws_iam_role.lambda.name
  role             = aws_iam_role.lambda.arn
  runtime          = "python3.13"
  handler          = "handler.handler"
  filename         = data.archive_file.lambda.output_path
  source_code_hash = data.archive_file.lambda.output_base64sha256
  depends_on       = [aws_iam_role_policy.logs]
}

data "aws_caller_identity" "current" {}
resource "aws_lambda_permission" "bucket" {
  statement_id   = "AllowIncomingBucket"
  action         = "lambda:InvokeFunction"
  function_name  = aws_lambda_function.lab.function_name
  principal      = "s3.amazonaws.com"
  source_arn     = aws_s3_bucket.incoming.arn
  source_account = data.aws_caller_identity.current.account_id
}
resource "aws_s3_bucket_notification" "incoming" {
  bucket = aws_s3_bucket.incoming.id
  lambda_function {
    lambda_function_arn = aws_lambda_function.lab.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "uploads/"
  }
  depends_on = [aws_lambda_permission.bucket, aws_s3_bucket_public_access_block.incoming]
}
output "bucket" {
  value = aws_s3_bucket.incoming.id
}
output "log_group" {
  value = aws_cloudwatch_log_group.lambda.name
}
