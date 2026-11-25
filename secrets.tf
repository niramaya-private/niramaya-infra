# Passwords are generated here and read by the host at boot. They live in
# Terraform state, so keep state local and out of git.
resource "random_password" "generated" {
  for_each = toset(["postgres_password", "neo4j_password", "jwt_secret", "field_key"])
  length   = 40
  special  = false
}

resource "aws_ssm_parameter" "generated" {
  for_each = random_password.generated
  name     = "${local.param_path}/${upper(each.key)}"
  type     = "SecureString"
  value    = each.value.result
}

# Set the real values by hand: aws ssm put-parameter --overwrite ...
resource "aws_ssm_parameter" "manual" {
  for_each = toset(["GEMINI_API_KEY", "SARVAM_API_KEY", "TELEGRAM_BOT_TOKEN"])
  name     = "${local.param_path}/${each.key}"
  type     = "SecureString"
  value    = "unset"
  lifecycle {
    ignore_changes = [value]
  }
}
