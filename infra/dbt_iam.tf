locals {
  glue_arn = "arn:aws:glue:af-south-1:${data.aws_caller_identity.current.account_id}"
}

resource "aws_glue_catalog_database" "silver" {
  name = "capetown_airbnb_silver"
}

data "aws_iam_policy_document" "dbt_access" {
  statement {
    sid = "RunQueries"
    actions = [
      "athena:StartQueryExecution", "athena:StopQueryExecution",
      "athena:GetQueryExecution", "athena:GetQueryResults",
      "athena:GetWorkGroup",
    ]
    resources = [aws_athena_workgroup.airbnb.arn]
  }

  statement {
    sid = "ReadCatalog"
    actions = [
      "glue:GetDatabase", "glue:GetDatabases",
      "glue:GetTable", "glue:GetTables", "glue:GetTableVersions",
      "glue:GetPartition", "glue:GetPartitions", "glue:BatchGetPartition",
    ]
    resources = [
      "${local.glue_arn}:catalog",
      "${local.glue_arn}:database/capetown_airbnb_*",
      "${local.glue_arn}:table/capetown_airbnb_*/*",
    ]
  }

  statement {
    sid = "WriteSilverTables"
    actions = [
      "glue:CreateTable", "glue:UpdateTable", "glue:DeleteTable",
      "glue:DeleteTableVersion", "glue:BatchDeleteTableVersion",
      "glue:BatchCreatePartition", "glue:BatchDeletePartition",
    ]
    resources = [
      "${local.glue_arn}:catalog",
      "${local.glue_arn}:database/capetown_airbnb_silver",
      "${local.glue_arn}:table/capetown_airbnb_silver/*",
    ]
  }

  statement {
    sid       = "ListResultsBucket"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = [aws_s3_bucket.athena_results.arn]
  }

  statement {
    sid       = "ReadWriteResults"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.athena_results.arn}/*"]
  }
}

resource "aws_iam_policy" "dbt_access" {
  name   = "capetown-airbnb-dbt-access"
  policy = data.aws_iam_policy_document.dbt_access.json
}

resource "aws_iam_role_policy_attachment" "pipeline_dbt" {
  role       = aws_iam_role.pipeline.name
  policy_arn = aws_iam_policy.dbt_access.arn
}