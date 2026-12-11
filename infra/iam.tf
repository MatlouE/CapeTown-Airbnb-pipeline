data "aws_caller_identity" "current" {}

# What the role is allowed to do
data "aws_iam_policy_document" "raw_bucket_access" {
  statement {
    sid       = "ListRawBucket"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = [aws_s3_bucket.raw.arn]
  }

  statement {
    sid       = "ReadWriteRawObjects"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.raw.arn}/*"]
  }
}

resource "aws_iam_policy" "raw_bucket_access" {
  name   = "capetown-airbnb-raw-bucket-access"
  policy = data.aws_iam_policy_document.raw_bucket_access.json
}

# Who is allowed to use the role (your current user)
data "aws_iam_policy_document" "assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = [data.aws_caller_identity.current.arn]
    }
  }
}

resource "aws_iam_role" "pipeline" {
  name               = "capetown-airbnb-pipeline"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_role_policy_attachment" "pipeline_raw" {
  role       = aws_iam_role.pipeline.name
  policy_arn = aws_iam_policy.raw_bucket_access.arn
}

output "pipeline_role_arn" {
  value = aws_iam_role.pipeline.arn
}