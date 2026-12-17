locals {
  build_dir = abspath("${path.module}/_build/c2pa-layer")
  source_dir = "${path.module}/lambdas/c2pa-post-processor"
  src_hash = sha1(join("", concat(
    [filesha1("${local.source_dir}/Makefile")],
    [for f in sort(fileset(local.source_dir, "src/**")) : filesha1("${local.source_dir}/${f}")]
  )))
}

resource "terraform_data" "build" {
  triggers_replace = [local.src_hash, local.build_dir]

  provisioner "local-exec" {
    working_dir = local.source_dir
    command     = "make build C2PA_SECRET='${var.c2pa_secret}' OUTPUT_DIR='${local.build_dir}'"
  }
}

data "archive_file" "build" {
  type        = "zip"
  source_dir  = local.build_dir
  output_path = "${local.build_dir}.zip"

  depends_on = [terraform_data.build]
}

resource "aws_lambda_layer_version" "c2pa_signing_layer" {
  filename         = data.archive_file.build.output_path
  source_code_hash = data.archive_file.build.output_base64sha256
  layer_name       = "${local.project}-c2pa-signer"
  compatible_runtimes = ["nodejs24.x"]
}

resource "aws_iam_policy" "c2pa_secret_access" {
  name        = "${local.project}-c2pa-secret-access"
  description = "Allows access to the C2PA secret"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:DescribeSecret",
          "secretsmanager:GetSecretValue"
        ]
        Resource = "arn:aws:secretsmanager:${data.aws_region.current.region}:${data.aws_caller_identity.current.id}:secret:${var.c2pa_secret}-*"
      }
    ]
  })
}