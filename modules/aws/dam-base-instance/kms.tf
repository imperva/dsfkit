locals {
  kms_key_arn = var.kms_key_arn == null ? aws_kms_key.password_kms[0].arn : var.kms_key_arn
  # the ID, not the ARN, for a created key: changing it replaces the ciphertexts, and so the user data, of existing deployments
  kms_key_id = var.kms_key_arn == null ? aws_kms_key.password_kms[0].key_id : var.kms_key_arn
}

resource "aws_kms_key" "password_kms" {
  count                   = var.kms_key_arn == null ? 1 : 0
  description             = "${var.name} - DAM kms"
  deletion_window_in_days = 10
  tags                    = var.tags
}

resource "aws_kms_ciphertext" "encrypted_mx_password" {
  key_id    = local.kms_key_id
  plaintext = local.mx_password
}

resource "aws_kms_ciphertext" "encrypted_secure_password" {
  key_id    = local.kms_key_id
  plaintext = local.secure_password
}